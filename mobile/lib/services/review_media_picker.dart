import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

import '../core/formatters.dart';
import '../models/review_media.dart';
import 'local_media.dart';

enum MediaSource { photos, video, takePhoto, recordVideo }

/// A file that can't be attached; [message] is written for people.
class MediaRejected implements Exception {
  const MediaRejected(this.message);

  final String message;

  @override
  String toString() => message;
}

/// What a picked file turned out to be, after [ReviewMediaPicker.check].
typedef CheckedFile = ({XFile file, ReviewMediaType type, int size, Duration? duration});

/// Picks photos and videos for a review and checks them against the limits before uploading.
/// Files are never re-encoded here: the server does the size reduction at a controlled quality.
class ReviewMediaPicker {
  ReviewMediaPicker() {
    // The system photo picker needs no storage permission. It is opt-in below Android 16.
    final platform = ImagePickerPlatform.instance;
    if (platform is ImagePickerAndroid) platform.useAndroidPhotoPicker = true;
  }

  final _picker = ImagePicker();

  bool get hasCamera => _picker.supportsImageSource(ImageSource.camera);

  /// Empty when the picker is dismissed. [limit] is the number of photos still allowed.
  Future<List<XFile>> pick(MediaSource source, {required int limit, required int maxVideoSeconds}) async {
    try {
      switch (source) {
        case MediaSource.photos:
          // Without full metadata iOS needs no photo-library permission (the server strips it anyway).
          return await _picker.pickMultiImage(limit: limit, requestFullMetadata: false);
        case MediaSource.takePhoto:
          return _one(await _picker.pickImage(source: ImageSource.camera, requestFullMetadata: false));
        case MediaSource.video:
          return _one(await _picker.pickVideo(source: ImageSource.gallery));
        case MediaSource.recordVideo:
          return _one(await _picker.pickVideo(source: ImageSource.camera, maxDuration: Duration(seconds: maxVideoSeconds)));
      }
    } on PlatformException catch (e) {
      final camera = source == MediaSource.takePhoto || source == MediaSource.recordVideo;
      throw MediaRejected(switch (e.code) {
        'camera_access_denied' => 'Allow camera access for Street Zaika in your phone\'s settings to use the camera.',
        'photo_access_denied' => 'Allow photo access for Street Zaika in your phone\'s settings to choose files.',
        'no_available_camera' => 'No camera is available on this device.',
        _ => camera ? 'The camera couldn\'t be opened. Please try again.' : 'Your photos couldn\'t be opened. Please try again.',
      });
    }
  }

  static List<XFile> _one(XFile? file) => [if (file != null) file];

  /// Android may close the app while the camera or picker is open. The picked files are handed
  /// back once, on the next launch.
  Future<List<XFile>> takeLostFiles() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return const [];
    try {
      final lost = await _picker.retrieveLostData();
      return lost.files ?? const [];
    } catch (_) {
      return const [];
    }
  }

  /// Early, friendly refusals; the server checks everything again. Throws [MediaRejected].
  Future<CheckedFile> check(XFile file, ReviewMediaConfig limits) async {
    final int size;
    final Uint8List head;
    try {
      size = await file.length();
      final bytes = BytesBuilder();
      await for (final chunk in file.openRead(0, size < 512 ? size : 512)) {
        bytes.add(chunk);
      }
      head = bytes.takeBytes();
    } catch (_) {
      throw const MediaRejected('That file couldn\'t be read. Please choose another one.');
    }

    final type = detectMediaType(head);
    if (type == null) {
      throw MediaRejected('${_name(file)} isn\'t a supported type. Choose a JPG, PNG, WebP or HEIC photo, or an MP4, MOV or WebM video.');
    }
    final isVideo = type == ReviewMediaType.video;
    final maxBytes = isVideo ? limits.maxVideoBytes : limits.maxPhotoBytes;
    if (size > maxBytes) {
      throw MediaRejected('${_name(file)} is ${Fmt.megabytes(size)}. '
          '${isVideo ? 'Videos' : 'Photos'} can be up to ${Fmt.megabytes(maxBytes)}.');
    }
    final duration = isVideo ? await _duration(file) : null;
    // A second of slack: a "60 second" recording is often 60.4 s long.
    if (duration != null && duration > Duration(seconds: limits.maxVideoSeconds + 1)) {
      throw MediaRejected('${_name(file)} is ${duration.inSeconds} seconds long. '
          'Videos can be up to ${limits.maxVideoSeconds} seconds.');
    }
    return (file: file, type: type, size: size, duration: duration);
  }

  static String _name(XFile file) {
    final name = file.name;
    if (name.isEmpty) return 'This file';
    return name.length <= 28 ? name : '${name.substring(0, 14)}…${name.substring(name.length - 10)}';
  }

  /// Null when this device can't tell (e.g. a format it doesn't play); the server decides then.
  static Future<Duration?> _duration(XFile file) async {
    final controller = localVideo(file);
    try {
      await controller.initialize().timeout(const Duration(seconds: 15));
      final duration = controller.value.duration;
      return duration > Duration.zero ? duration : null;
    } catch (_) {
      return null;
    } finally {
      unawaited(controller.dispose().catchError((_) {}));
    }
  }
}

/// Photo or video, from the file's own first bytes (the same formats as the server); null when
/// it isn't accepted.
@visibleForTesting
ReviewMediaType? detectMediaType(List<int> head) {
  String ascii(int start, int end) =>
      head.length < end ? '' : String.fromCharCodes(head.sublist(start, end));
  bool starts(List<int> magic) => head.length >= magic.length && listEquals(head.sublist(0, magic.length), magic);

  if (starts(const [0xFF, 0xD8, 0xFF])) return ReviewMediaType.image;
  if (starts(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) return ReviewMediaType.image;
  if (ascii(0, 4) == 'RIFF' && ascii(8, 12) == 'WEBP') return ReviewMediaType.image;
  if (starts(const [0x1A, 0x45, 0xDF, 0xA3])) return ReviewMediaType.video; // WebM (or MKV: the server tells)
  if (ascii(4, 8) != 'ftyp') return null;
  return switch (ascii(8, 12)) {
    'heic' || 'heix' || 'heim' || 'heis' || 'hevc' || 'hevx' || 'hevm' || 'hevs' || 'mif1' || 'msf1' => ReviewMediaType.image,
    'avif' || 'avis' || 'crx ' || 'M4A ' || 'M4B ' || 'M4P ' || 'F4A ' || 'F4B ' => null,
    _ => ReviewMediaType.video,
  };
}
