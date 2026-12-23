import '../core/formatters.dart';

enum ReviewMediaType { image, video }

enum ReviewMediaStatus { ready, processing, failed }

/// A customer photo or video attached to a review.
class ReviewMedia {
  const ReviewMedia({
    required this.id,
    this.type = ReviewMediaType.image,
    this.status = ReviewMediaStatus.ready,
    this.url,
    this.thumbUrl,
    this.width,
    this.height,
    this.duration,
  });

  final int id;
  final ReviewMediaType type;
  final ReviewMediaStatus status;

  /// Full image or MP4; null unless [status] is ready.
  final String? url;

  /// Square still; may be null while a video is processing.
  final String? thumbUrl;
  final int? width;
  final int? height;

  /// Videos only.
  final Duration? duration;

  bool get isVideo => type == ReviewMediaType.video;
  bool get isProcessing => status == ReviewMediaStatus.processing;
  bool get isFailed => status == ReviewMediaStatus.failed;

  /// Can be opened full screen.
  bool get isReady => status == ReviewMediaStatus.ready && url != null;

  factory ReviewMedia.fromJson(Map<String, dynamic> json) {
    final seconds = asDouble(json['duration']);
    return ReviewMedia(
      id: asInt(json['id']),
      type: json['type'] == 'video' ? ReviewMediaType.video : ReviewMediaType.image,
      status: switch (json['status']) {
        'processing' => ReviewMediaStatus.processing,
        'failed' => ReviewMediaStatus.failed,
        _ => ReviewMediaStatus.ready,
      },
      url: asString(json['url']),
      thumbUrl: asString(json['thumb_url']),
      width: json['width'] == null ? null : asInt(json['width']),
      height: json['height'] == null ? null : asInt(json['height']),
      duration: seconds == null ? null : Duration(milliseconds: (seconds * 1000).round()),
    );
  }

  /// Reads a `media` list; missing (older server) means none.
  static List<ReviewMedia> listFrom(Object? value) => [
        if (value is List)
          for (final item in value)
            if (item is Map) ReviewMedia.fromJson(Map<String, dynamic>.from(item)),
      ];
}

/// `/api/app/config` → `review_media`: whether files can be attached to reviews, and the limits.
class ReviewMediaConfig {
  const ReviewMediaConfig({
    this.enabled = false,
    this.maxPhotos = 5,
    this.maxPhotoBytes = 10 * 1024 * 1024,
    this.maxVideos = 1,
    this.maxVideoBytes = 50 * 1024 * 1024,
    this.maxVideoSeconds = 60,
  });

  final bool enabled;
  final int maxPhotos;
  final int maxPhotoBytes;
  final int maxVideos;
  final int maxVideoBytes;
  final int maxVideoSeconds;

  factory ReviewMediaConfig.fromJson(Object? json) {
    const d = ReviewMediaConfig();
    if (json is! Map) return d;
    return ReviewMediaConfig(
      enabled: asBool(json['enabled']),
      maxPhotos: asInt(json['max_photos'], d.maxPhotos),
      maxPhotoBytes: asInt(json['max_photo_bytes'], d.maxPhotoBytes),
      maxVideos: asInt(json['max_videos'], d.maxVideos),
      maxVideoBytes: asInt(json['max_video_bytes'], d.maxVideoBytes),
      maxVideoSeconds: asInt(json['max_video_seconds'], d.maxVideoSeconds),
    );
  }
}
