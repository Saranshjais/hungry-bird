// Stand-ins for the platform side of image_picker and video_player.
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// Answers every picker call with the files queued in [results].
class FakeImagePicker extends ImagePickerPlatform {
  final List<List<XFile>> results = [];
  final List<String> calls = [];
  LostDataResponse lost = LostDataResponse.empty();

  /// Thrown instead of returning files (e.g. a denied permission).
  Object? error;

  List<XFile> _next(String call) {
    calls.add(call);
    final e = error;
    if (e != null) throw e;
    return results.isEmpty ? const [] : results.removeAt(0);
  }

  @override
  Future<XFile?> getImageFromSource({required ImageSource source, ImagePickerOptions options = const ImagePickerOptions()}) async =>
      _next('image ${source.name} quality=${options.imageQuality} width=${options.maxWidth}').firstOrNull;

  @override
  Future<List<XFile>> getMultiImageWithOptions({MultiImagePickerOptions options = const MultiImagePickerOptions()}) async =>
      _next('images limit=${options.limit} quality=${options.imageOptions.imageQuality} width=${options.imageOptions.maxWidth}');

  @override
  Future<XFile?> getVideo({
    required ImageSource source,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    Duration? maxDuration,
  }) async =>
      _next('video ${source.name} max=${maxDuration?.inSeconds}').firstOrNull;

  @override
  Future<LostDataResponse> getLostData() async {
    calls.add('lost');
    return lost;
  }
}

/// Every video is [duration] long and initializes at once.
class FakeVideoPlayer extends VideoPlayerPlatform {
  Duration duration = const Duration(seconds: 12);
  Size size = const Size(1280, 720);
  final List<String> calls = [];
  final Set<int> open = {};
  final Set<int> playing = {};
  final Map<int, Duration> _positions = {};
  int _nextId = 1;

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    final id = _nextId++;
    open.add(id);
    calls.add('create ${options.dataSource.uri}');
    return id;
  }

  /// Stays open like the real one. The async onCancel matters: without it cancel() answers with a
  /// future of the root zone, which a widget test's fake clock never runs, and
  /// VideoPlayerController.dispose() waits for it before it closes the player.
  @override
  Stream<VideoEvent> videoEventsFor(int playerId) {
    final events = StreamController<VideoEvent>(onCancel: () async {});
    events.add(VideoEvent(eventType: VideoEventType.initialized, duration: duration, size: size));
    return events.stream;
  }

  @override
  Future<void> dispose(int playerId) async {
    open.remove(playerId);
    playing.remove(playerId);
  }

  @override
  Future<void> play(int playerId) async {
    playing.add(playerId);
    calls.add('play');
  }

  @override
  Future<void> pause(int playerId) async {
    if (playing.remove(playerId)) calls.add('pause');
  }

  @override
  Future<void> seekTo(int playerId, Duration position) async {
    _positions[playerId] = position;
    calls.add('seek');
  }

  @override
  Future<Duration> getPosition(int playerId) async => _positions[playerId] ?? Duration.zero;

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}

  @override
  Widget buildViewWithOptions(VideoViewOptions options) => const ColoredBox(color: Color(0xFF333333));
}

const jpegHead = [0xFF, 0xD8, 0xFF, 0xE0];

List<int> ftyp(String brand) => [0, 0, 0, 0x18, ...'ftyp$brand'.codeUnits];

/// An in-memory picked file of [size] bytes starting with [head].
XFile pickedFile(String name, {List<int> head = jpegHead, int size = 2000}) =>
    XFile.fromData(Uint8List(size)..setAll(0, head), path: name);

XFile pickedVideo(String name, {int size = 4000}) => pickedFile(name, head: ftyp('mp42'), size: size);
