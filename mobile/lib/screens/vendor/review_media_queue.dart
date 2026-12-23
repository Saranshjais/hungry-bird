import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api_client.dart';
import '../../models/review_media.dart';
import '../../services/review_media_picker.dart';
import '../../services/street_zaika_api.dart';

enum PendingState { waiting, uploading, failed }

/// A picked file that isn't on the server yet.
class PendingMedia {
  PendingMedia(CheckedFile checked)
      : file = checked.file,
        type = checked.type,
        size = checked.size,
        duration = checked.duration;

  final XFile file;
  final ReviewMediaType type;
  final int size;
  final Duration? duration;

  PendingState state = PendingState.waiting;

  /// 0–1 of the bytes sent; 1 while the server is still working on the file.
  double progress = 0;
  String? error;

  /// False when the server refused the file itself, so sending it again can't help.
  bool canRetry = true;

  /// No answer from the server itself, so it may have kept the file after all.
  bool _unconfirmed = false;

  bool get isVideo => type == ReviewMediaType.video;
}

/// The files of one review form: those already on the review, those picked, and their upload,
/// one at a time once the review itself is saved.
class ReviewMediaQueue extends ChangeNotifier {
  ReviewMediaQueue(this._api, this._picker, {List<ReviewMedia> existing = const []}) : _existing = List.of(existing);

  final StreetZaikaApi _api;
  final ReviewMediaPicker _picker;
  ReviewMediaConfig limits = const ReviewMediaConfig();

  List<ReviewMedia> _existing;
  final List<PendingMedia> _pending = [];
  Completer<void>? _cancel;
  bool _disposed = false;

  /// Position in the running upload ("2 of 5").
  int current = 0;
  int total = 0;

  /// Why the last picked files weren't added.
  List<String> problems = const [];

  List<ReviewMedia> get existing => List.unmodifiable(_existing);
  List<PendingMedia> get pending => List.unmodifiable(_pending);
  bool get isUploading => _cancel != null;
  bool get canUpload => _pending.any((p) => p.canRetry);

  // The server doesn't count failed videos either: a new one replaces them.
  int _count(ReviewMediaType type) =>
      _existing.where((m) => m.type == type && !m.isFailed).length + _pending.where((p) => p.type == type).length;

  int get photoCount => _count(ReviewMediaType.image);
  int get videoCount => _count(ReviewMediaType.video);
  int get photosLeft => math.max(0, limits.maxPhotos - photoCount);
  int get videosLeft => math.max(0, limits.maxVideos - videoCount);

  /// Replaces the files known to be on the review (e.g. from the saved review).
  void setExisting(List<ReviewMedia> media) {
    _existing = List.of(media);
    _notify();
  }

  void setProblems(List<String> value) {
    problems = value;
    _notify();
  }

  Future<void> add(List<XFile> files) async {
    final refused = <String>[];
    var extraPhotos = 0;
    var extraVideos = 0;
    for (final file in files) {
      try {
        final checked = await _picker.check(file, limits);
        if (_disposed) return;
        final video = checked.type == ReviewMediaType.video;
        if ((video ? videosLeft : photosLeft) == 0) {
          video ? extraVideos++ : extraPhotos++;
          continue;
        }
        _pending.add(PendingMedia(checked));
        _notify();
      } on MediaRejected catch (e) {
        refused.add(e.message);
      }
    }
    if (extraPhotos > 0) {
      refused.add('A review can have up to ${limits.maxPhotos} photos, so $extraPhotos ${extraPhotos == 1 ? 'was' : 'were'} not added.');
    }
    if (extraVideos > 0) {
      refused.add('A review can have up to ${limits.maxVideos} ${limits.maxVideos == 1 ? 'video' : 'videos'}.');
    }
    setProblems(refused);
  }

  void remove(PendingMedia item) {
    if (item.state == PendingState.uploading) return;
    _pending.remove(item);
    problems = const [];
    _notify();
  }

  /// Removes a file that is already on the review. Throws [ApiException].
  Future<void> removeExisting(int reviewId, ReviewMedia media) async {
    try {
      await _api.deleteReviewMedia(reviewId, media.id);
    } on ApiException catch (e) {
      if (!e.isNotFound) rethrow; // Already gone.
    }
    _existing.removeWhere((m) => m.id == media.id);
    _notify();
  }

  /// Uploads every file worth (another) try, or just [only]. Files that fail stay in [pending]
  /// with their error; the review itself is never at risk.
  Future<void> upload(int reviewId, {PendingMedia? only}) async {
    if (isUploading) return;
    final batch = only != null ? [only] : _pending.where((p) => p.canRetry).toList();
    if (batch.isEmpty) return;
    final cancel = _cancel = Completer<void>();
    total = batch.length;
    problems = const [];
    for (final item in batch) {
      item
        ..state = PendingState.waiting
        ..error = null;
    }
    for (var n = 0; n < batch.length && !cancel.isCompleted; n++) {
      final item = batch[n]
        ..state = PendingState.uploading
        ..progress = 0;
      current = n + 1;
      _notify();
      try {
        final media = await _recover(reviewId, item) ?? await _send(reviewId, item, cancel.future);
        if (item.isVideo) _existing.removeWhere((m) => m.isVideo && m.isFailed);
        _existing.add(media);
        _pending.remove(item);
      } on ApiException catch (e) {
        if (e.isCancelled || cancel.isCompleted) {
          item.state = PendingState.waiting;
          break;
        }
        // A 5xx without a code comes from the proxy in front of the server, not from the server.
        item._unconfirmed = e.isNetwork || (e.statusCode! >= 500 && e.code == null);
        _fail(item, e.message, canRetry: !_permanent.contains(e.code));
        if (_stopsAll(e)) {
          for (final rest in batch.skip(n + 1)) {
            _fail(rest, e.message);
          }
          break;
        }
      } catch (_) {
        // The picked copy is gone (e.g. the system cleared the app's cache).
        _fail(item, 'This file can\'t be read any more. Remove it and choose it again.', canRetry: false);
      }
      _notify();
    }
    _cancel = null;
    _notify();
  }

  Future<ReviewMedia> _send(int reviewId, PendingMedia item, Future<void> cancel) async {
    final file = item.file;
    return _api.uploadReviewMedia(
      reviewId,
      UploadFile(name: file.name.isEmpty ? 'upload' : file.name, length: await file.length(), openRead: file.openRead),
      cancel: cancel,
      onProgress: (fraction) {
        item.progress = fraction;
        _notify();
      },
    );
  }

  /// After a broken connection, looks for the file on the review before sending it twice.
  Future<ReviewMedia?> _recover(int reviewId, PendingMedia item) async {
    if (!item._unconfirmed) return null;
    final known = {for (final m in _existing) m.id};
    final media = await _api.getReviewMedia(reviewId);
    item._unconfirmed = false;
    return media.where((m) => m.type == item.type && !m.isFailed && !known.contains(m.id)).firstOrNull;
  }

  static const _permanent = {ApiErrorCode.unsupportedMedia, ApiErrorCode.videoTooLong, ApiErrorCode.fileTooLarge};

  /// Errors the next file would run into as well.
  static bool _stopsAll(ApiException e) =>
      e.isNetwork ||
      e.isUnauthorized ||
      e.isForbidden ||
      e.isNotFound ||
      e.code == ApiErrorCode.rateLimited ||
      e.code == ApiErrorCode.mediaNotConfigured;

  void _fail(PendingMedia item, String message, {bool canRetry = true}) {
    item
      ..state = PendingState.failed
      ..error = message
      ..canRetry = canRetry;
  }

  void cancelUpload() {
    final cancel = _cancel;
    if (cancel != null && !cancel.isCompleted) cancel.complete();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    cancelUpload();
    super.dispose();
  }
}
