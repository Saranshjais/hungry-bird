import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../core/formatters.dart';
import '../../l10n/l10n.dart';
import '../../models/review_media.dart';
import '../../widgets/common.dart';
import 'review_media_widgets.dart';
import 'vendor_sheets.dart';

/// Opens customer photos and videos full screen and uncropped, starting at [initialIndex].
Future<void> showReviewMediaViewer(BuildContext context, {required List<MediaEntry> entries, int initialIndex = 0}) {
  return Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(fullscreenDialog: true, builder: (_) => ReviewMediaViewer(entries: entries, initialIndex: initialIndex)),
  );
}

class ReviewMediaViewer extends StatefulWidget {
  const ReviewMediaViewer({super.key, required this.entries, this.initialIndex = 0});

  final List<MediaEntry> entries;
  final int initialIndex;

  @override
  State<ReviewMediaViewer> createState() => _ReviewMediaViewerState();
}

class _ReviewMediaViewerState extends State<ReviewMediaViewer> {
  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  /// Another sheet is on top: nothing should keep playing underneath.
  bool _covered = false;

  /// The open photo is zoomed in, so dragging moves the photo instead of turning the page.
  bool _zoomed = false;

  /// Only the file that was tapped starts by itself, and only once.
  bool _moved = false;

  /// Two fingers down is a pinch; without this the page swipe can win the gesture.
  int _pointers = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _countPointers(int change) {
    final wasPinching = _pointers > 1;
    _pointers = (_pointers + change).clamp(0, 10);
    if ((_pointers > 1) != wasPinching) setState(() {});
  }

  Future<void> _report() async {
    setState(() => _covered = true);
    await showReportSheet(
      context,
      targetType: 'review',
      targetId: widget.entries[_index].review.id,
      title: context.l10n.reviewReportThis,
    );
    if (mounted) setState(() => _covered = false);
  }

  @override
  Widget build(BuildContext context) {
    final review = widget.entries[_index].review;
    final l = context.l10n;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: l.commonClose,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          l.mediaViewerPosition(_index + 1, widget.entries.length),
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        actions: [
          if (!review.isMine)
            IconButton(tooltip: l.reviewReport, icon: const Icon(Icons.flag_outlined), onPressed: _report),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Listener(
              onPointerDown: (_) => _countPointers(1),
              onPointerUp: (_) => _countPointers(-1),
              onPointerCancel: (_) => _countPointers(-1),
              child: PageView.builder(
                controller: _pages,
                physics: _zoomed || _pointers > 1 ? const NeverScrollableScrollPhysics() : null,
                itemCount: widget.entries.length,
                onPageChanged: (i) => setState(() {
                  _index = i;
                  _moved = true;
                  _zoomed = false;
                }),
                itemBuilder: (_, i) {
                  final (:review, :media) = widget.entries[i];
                  final label = media.isVideo ? l.mediaVideoBy(review.authorName) : l.mediaPhotoBy(review.authorName);
                  return media.isVideo
                      ? _VideoPage(
                          key: ValueKey(media.id),
                          media: media,
                          label: label,
                          active: i == _index && !_covered,
                          autoPlay: !_moved && i == widget.initialIndex,
                        )
                      : _PhotoPage(
                          key: ValueKey(media.id),
                          media: media,
                          label: label,
                          onZoomChanged: (zoomed) {
                            if (i == _index && zoomed != _zoomed) setState(() => _zoomed = zoomed);
                          },
                        );
                },
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: ReadableWidth(
                child: Row(
                  children: [
                    Avatar(name: review.authorName, size: 36),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            review.authorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Semantics(
                            label: l.mediaRatingStars(Fmt.rating(review.rating)),
                            child: StarRow(rating: review.rating, size: 15),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoPage extends StatefulWidget {
  const _PhotoPage({super.key, required this.media, required this.label, required this.onZoomChanged});

  final ReviewMedia media;
  final String label;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_PhotoPage> createState() => _PhotoPageState();
}

class _PhotoPageState extends State<_PhotoPage> {
  final _transform = TransformationController();
  Offset _tapAt = Offset.zero;

  bool get _isZoomed => _transform.value.getMaxScaleOnAxis() > 1.01;

  @override
  void initState() {
    super.initState();
    _transform.addListener(() => widget.onZoomChanged(_isZoomed));
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    const scale = 2.5;
    _transform.value = _isZoomed
        ? Matrix4.identity()
        : (Matrix4.identity()
          ..translateByDouble(-_tapAt.dx * (scale - 1), -_tapAt.dy * (scale - 1), 0, 1)
          ..scaleByDouble(scale, scale, 1, 1));
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: widget.label,
      child: GestureDetector(
        onDoubleTapDown: (d) => _tapAt = d.localPosition,
        onDoubleTap: _toggleZoom,
        child: InteractiveViewer(
          transformationController: _transform,
          minScale: 1,
          maxScale: 5,
          child: SizedBox.expand(
            child: CachedNetworkImage(
              imageUrl: widget.media.url!,
              fit: BoxFit.contain,
              fadeInDuration: const Duration(milliseconds: 150),
              placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
              errorWidget: (context, __, ___) => _Unavailable(message: context.l10n.mediaPhotoLoadFailed),
            ),
          ),
        ),
      ),
    );
  }
}

class _VideoPage extends StatefulWidget {
  const _VideoPage({super.key, required this.media, required this.label, required this.active, required this.autoPlay});

  final ReviewMedia media;
  final String label;

  /// The page on screen. Swiping away pauses.
  final bool active;
  final bool autoPlay;

  @override
  State<_VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<_VideoPage> with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  bool _failed = false;

  /// Where the seek bar is being dragged to, in milliseconds.
  double? _seeking;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _open(play: widget.autoPlay);
  }

  @override
  void didUpdateWidget(_VideoPage old) {
    super.didUpdateWidget(old);
    if (!widget.active) _pause();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) _pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _release();
    super.dispose();
  }

  void _release() {
    final controller = _controller;
    _controller = null;
    if (controller != null) unawaited(controller.dispose().catchError((_) {}));
  }

  Future<void> _open({required bool play}) async {
    _release();
    final controller = _controller = VideoPlayerController.networkUrl(Uri.parse(widget.media.url!));
    setState(() => _failed = false);
    try {
      await controller.initialize();
      if (!mounted || _controller != controller) return;
      final foreground = WidgetsBinding.instance.lifecycleState;
      if (play && widget.active && (foreground == null || foreground == AppLifecycleState.resumed)) {
        await controller.play();
      }
    } catch (_) {
      if (mounted && _controller == controller) setState(() => _failed = true);
    }
  }

  void _pause() {
    final controller = _controller;
    if (controller != null && controller.value.isPlaying) unawaited(controller.pause().catchError((_) {}));
  }

  void _toggle() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    unawaited((controller.value.isPlaying ? controller.pause() : controller.play()).catchError((_) {}));
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return const SizedBox.shrink();
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        if (_failed || value.hasError) {
          return _Unavailable(message: context.l10n.mediaVideoPlayFailed, onRetry: () => _open(play: true));
        }
        if (!value.isInitialized) return const Center(child: CircularProgressIndicator());
        final length = value.duration.inMilliseconds.toDouble();
        final at = (_seeking ?? value.position.inMilliseconds.toDouble()).clamp(0.0, length);
        const time = TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600);
        return Column(
          children: [
            Expanded(
              child: Semantics(
                label: widget.label,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _toggle,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Center(child: AspectRatio(aspectRatio: value.aspectRatio, child: VideoPlayer(controller))),
                      if (value.isBuffering && value.isPlaying)
                        const CircularProgressIndicator()
                      else if (!value.isPlaying)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(color: Color(0x99000000), shape: BoxShape.circle),
                          child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 44),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: value.isPlaying ? context.l10n.mediaPause : context.l10n.mediaPlay,
                    color: Colors.white,
                    icon: Icon(value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                    onPressed: _toggle,
                  ),
                  Text(Fmt.clock(Duration(milliseconds: at.round())), maxLines: 1, style: time),
                  Expanded(
                    child: Slider(
                      value: at,
                      max: length > 0 ? length : 1,
                      inactiveColor: Colors.white24,
                      semanticFormatterCallback: (v) => Fmt.clock(Duration(milliseconds: v.round())),
                      onChanged: (v) => setState(() => _seeking = v),
                      onChangeEnd: (v) async {
                        try {
                          await controller.seekTo(Duration(milliseconds: v.round()));
                        } catch (_) {
                          // Playback carries on from where it was.
                        }
                        if (mounted) setState(() => _seeking = null);
                      },
                    ),
                  ),
                  Text(Fmt.clock(value.duration), maxLines: 1, style: time),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.broken_image_outlined, color: Colors.white54, size: 44),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onRetry, child: Text(context.l10n.commonTryAgain)),
            ],
          ],
        ),
      ),
    );
  }
}
