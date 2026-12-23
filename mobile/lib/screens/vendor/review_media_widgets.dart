import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import '../../models/review.dart';
import '../../models/review_media.dart';
import '../../widgets/common.dart';

/// A file and the review it belongs to, as shown in the strip and the full-screen viewer.
typedef MediaEntry = ({Review review, ReviewMedia media});

/// Everything in [reviews] that can be opened full screen, in page order.
List<MediaEntry> readyMedia(Iterable<Review> reviews) => [
      for (final review in reviews)
        for (final media in review.media)
          if (media.isReady) (review: review, media: media),
    ];

/// Lays [children] out as equal squares filling the width.
class SquareGrid extends StatelessWidget {
  const SquareGrid({super.key, required this.children});

  final List<Widget> children;

  static const _gap = 8.0;
  static const _minSize = 88.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final columns = ((constraints.maxWidth + _gap) / (_minSize + _gap)).floor().clamp(3, 6);
      // Never negative: a page hidden under a full-screen one can be left with no width at all when
      // the window grows (tablet turned, foldable opened).
      final size = math.max(0.0, ((constraints.maxWidth - _gap * (columns - 1)) / columns).floorToDouble());
      return Wrap(
        spacing: _gap,
        runSpacing: _gap,
        children: [for (final child in children) SizedBox.square(dimension: size, child: child)],
      );
    });
  }
}

/// Square, cropped preview of one photo or video; fills its box.
class ReviewMediaThumb extends StatelessWidget {
  const ReviewMediaThumb({super.key, required this.media, required this.label, this.onTap});

  final ReviewMedia media;

  /// Read out by screen readers ("Photo 1 by Meera").
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    return Semantics(
      label: media.isProcessing
          ? l.mediaThumbProcessing(label)
          : media.isFailed
              ? l.mediaThumbFailed(label)
              : label,
      image: true,
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (media.thumbUrl != null || media.isReady)
              AppNetworkImage(url: media.thumbUrl, placeholderIcon: media.isVideo ? Icons.videocam_rounded : Icons.photo_rounded)
            else
              ColoredBox(color: scheme.surfaceContainerHighest),
            if (media.isProcessing)
              MediaTileStatus(
                label: l.mediaProcessing,
                dark: media.thumbUrl != null,
                indicator: const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
              )
            else if (media.isFailed)
              MediaTileStatus(
                label: l.mediaCouldNotProcess,
                indicator: const Icon(Icons.error_outline_rounded, size: 24, color: AppColors.danger),
              )
            else if (media.isVideo)
              VideoBadge(duration: media.duration),
            if (onTap != null) Material(type: MaterialType.transparency, child: InkWell(onTap: onTap)),
          ],
        ),
      ),
    );
  }
}

/// Indicator + caption centred on a square tile, scaled down to fit.
class MediaTileStatus extends StatelessWidget {
  const MediaTileStatus({super.key, required this.label, required this.indicator, this.dark = false});

  final String label;
  final Widget indicator;

  /// On top of a picture instead of a plain tile.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: dark ? const Color(0x99000000) : Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              indicator,
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: dark ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Play icon and length on a video's square.
class VideoBadge extends StatelessWidget {
  const VideoBadge({super.key, this.duration});

  final Duration? duration;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(color: Color(0x99000000), shape: BoxShape.circle),
            child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24),
          ),
        ),
        if (duration != null)
          Positioned(
            right: 5,
            bottom: 5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(color: const Color(0xB3000000), borderRadius: BorderRadius.circular(6)),
              child: Text(
                Fmt.clock(duration!),
                maxLines: 1,
                style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
              ),
            ),
          ),
      ],
    );
  }
}

/// The squares under one review. Failed files are shown to their owner only.
class ReviewMediaGrid extends StatelessWidget {
  const ReviewMediaGrid({super.key, required this.review, required this.onOpen});

  final Review review;
  final ValueChanged<ReviewMedia> onOpen;

  static bool hasContent(Review review) => review.media.any((m) => !m.isFailed || review.isMine);

  @override
  Widget build(BuildContext context) {
    final shown = review.media.where((m) => !m.isFailed || review.isMine).toList();
    final l = context.l10n;
    return SquareGrid(
      children: [
        for (final (i, media) in shown.indexed)
          ReviewMediaThumb(
            key: ValueKey(media.id),
            media: media,
            label: media.isVideo ? l.mediaVideoNumberBy(i + 1, review.authorName) : l.mediaPhotoNumberBy(i + 1, review.authorName),
            onTap: media.isReady ? () => onOpen(media) : null,
          ),
      ],
    );
  }
}

/// "Customer photos & videos": every ready file of the stall's reviews in one scrolling row.
class CustomerMediaStrip extends StatelessWidget {
  const CustomerMediaStrip({super.key, required this.entries, required this.onOpen});

  final List<MediaEntry> entries;
  final ValueChanged<int> onOpen;

  static const _size = 108.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l.mediaCustomerTitle),
        SizedBox(
          height: _size,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final (:review, :media) = entries[i];
              return SizedBox.square(
                dimension: _size,
                child: ReviewMediaThumb(
                  media: media,
                  label: media.isVideo
                      ? l.mediaVideoByPosition(review.authorName, i + 1, entries.length)
                      : l.mediaPhotoByPosition(review.authorName, i + 1, entries.length),
                  onTap: () => onOpen(i),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
