import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../../core/api_client.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import '../../models/review.dart';
import '../../models/review_media.dart';
import '../../models/vendor.dart';
import '../../services/local_media.dart';
import '../../services/local_store.dart';
import '../../services/review_media_picker.dart';
import '../../services/street_zaika_api.dart';
import '../../state/app_config_provider.dart';
import '../../state/auth_provider.dart';
import '../../widgets/common.dart';
import 'review_media_queue.dart';
import 'review_media_widgets.dart';

/// Opens the write/edit review sheet. Returns the saved result, or null if nothing was saved.
/// [onMediaChanged] reports files removed from [existing] right away, saved or not.
Future<RateResult?> showReviewSheet(
  BuildContext context, {
  required Vendor vendor,
  Review? existing,
  ValueChanged<List<ReviewMedia>>? onMediaChanged,
}) async {
  final auth = context.read<AuthProvider>();
  final allowGuests = context.read<AppConfigProvider>().settings.allowGuestReviews;
  if (!auth.isLoggedIn && !allowGuests) {
    context.push('/login?reason=review');
    return null;
  }
  // The review is saved before its files are uploaded, so it counts however the sheet closes.
  RateResult? saved;
  final result = await showModalBottomSheet<RateResult>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    // A tall sheet (keyboard up, short screen) stops below the status bar / notch.
    useSafeArea: true,
    // The sheet draws its own handle, so it can refuse to be dragged away while uploading.
    showDragHandle: false,
    builder: (_) => _ReviewSheet(
      vendor: vendor,
      existing: existing,
      onSaved: (r) => saved = r,
      onMediaChanged: onMediaChanged,
    ),
  );
  return result ?? saved;
}

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.vendor, this.existing, required this.onSaved, this.onMediaChanged});

  final Vendor vendor;
  final Review? existing;

  /// Called when the review is saved and again as each file is added to it.
  final ValueChanged<RateResult> onSaved;
  final ValueChanged<List<ReviewMedia>>? onMediaChanged;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  late int _rating = widget.existing?.rating.round() ?? 0;
  late final _text = TextEditingController(text: widget.existing?.text ?? '');
  final _name = TextEditingController();
  final _picker = ReviewMediaPicker();
  late final _media =
      ReviewMediaQueue(context.read<StreetZaikaApi>(), _picker, existing: widget.existing?.media ?? const []);
  bool _saving = false;
  bool _picking = false;
  bool _confirming = false;
  bool _closed = false;
  String? _error;

  /// Set once the review is on the server; only its files are left to do.
  RateResult? _saved;

  static List<String> _labels(AppLocalizations l) =>
      ['', l.reviewRating1, l.reviewRating2, l.reviewRating3, l.reviewRating4, l.reviewRating5];

  /// What was typed before leaving for the camera or picker (Android may close the app meanwhile).
  static const _kDraft = 'review_media_draft';

  bool get _busy => _saving || _picking || _media.isUploading;

  @override
  void initState() {
    super.initState();
    _media
      ..limits = context.read<AppConfigProvider>().settings.reviewMedia
      ..addListener(_onMedia);
    unawaited(_restoreDraft());
  }

  @override
  void dispose() {
    _media
      ..removeListener(_onMedia)
      ..dispose(); // Also stops a running upload.
    _text.dispose();
    _name.dispose();
    super.dispose();
  }

  void _onMedia() {
    final saved = _saved;
    if (saved != null) widget.onSaved(_saved = saved.withMedia(_media.existing));
    if (mounted) setState(() {});
  }

  // ---------- submitting ----------

  Future<void> _submit() async {
    if (_busy) return;
    if (_rating == 0) {
      setState(() => _error = context.l10n.reviewTapStars);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final RateResult result;
    try {
      result = await context.read<StreetZaikaApi>().rateVendor(
            widget.vendor.id,
            rating: _rating.toDouble(),
            text: _text.text.trim(),
            authorName: _name.text.trim(),
          );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isUnauthorized) {
        Navigator.of(context).pop();
        context.push('/login?reason=review');
        return;
      }
      final l = context.l10n;
      setState(() => _error = switch (e.code) {
            ApiErrorCode.premiumRequired => l.reviewPremiumRequired,
            ApiErrorCode.rateLimited => l.reviewAlreadyRatedToday,
            ApiErrorCode.accountSuspended => l.reviewAccountSuspended,
            _ => describeError(l, e),
          });
      return;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    widget.onSaved(result);
    if (!mounted) return;
    _saved = result;
    _media.setExisting(result.review.media);
    await _upload();
  }

  Future<void> _upload({PendingMedia? only}) async {
    final saved = _saved;
    if (saved == null || _media.isUploading) return;
    await _media.upload(saved.review.id, only: only);
    // Closes by itself only when everything is on the review.
    if (mounted && _media.pending.isEmpty) _close();
  }

  void _close() {
    if (_closed) return;
    _closed = true;
    final navigator = Navigator.of(context);
    if (_confirming) navigator.pop(false); // The upload finished while "Stop uploading?" was open.
    navigator.pop(_saved);
  }

  /// Back button, tap outside, or "Stop" while the sheet can't simply close.
  Future<void> _requestClose() async {
    if (_saving || _confirming) return;
    if (_media.isUploading) {
      _confirming = true;
      final l = context.l10n;
      final stop = await confirmDialog(
        context,
        title: l.reviewStopUploadingTitle,
        message: l.reviewStopUploadingMessage,
        confirmLabel: l.reviewStop,
        cancelLabel: l.reviewKeepUploading,
      );
      _confirming = false;
      if (!stop || !mounted) return;
      _media.cancelUpload();
    }
    _close();
  }

  // ---------- photos and video ----------

  Future<void> _addMedia() async {
    FocusScope.of(context).unfocus();
    final source = await showModalBottomSheet<MediaSource>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _MediaSourceSheet(
        photosLeft: _media.photosLeft,
        videosLeft: _media.videosLeft,
        maxVideoSeconds: _media.limits.maxVideoSeconds,
        hasCamera: _picker.hasCamera,
      ),
    );
    if (source == null || !mounted || _busy) return;
    final store = context.read<LocalStore>();
    _media.setProblems(const []);
    setState(() => _picking = true);
    try {
      await store.setJson(_kDraft, {'vendor_id': widget.vendor.id, 'rating': _rating, 'text': _text.text});
      final files = await _picker.pick(source, limit: _media.photosLeft, maxVideoSeconds: _media.limits.maxVideoSeconds);
      if (mounted) await _media.add(files);
    } on MediaRejected catch (e) {
      if (mounted) _media.setProblems([e.message]);
    } finally {
      unawaited(store.setJson(_kDraft, null));
      if (mounted) setState(() => _picking = false);
    }
  }

  /// Brings back a review interrupted by Android closing the app behind the camera or picker.
  Future<void> _restoreDraft() async {
    final store = context.read<LocalStore>();
    final draft = store.getJson(_kDraft);
    if (draft is! Map) return;
    final usable =
        asInt(draft['vendor_id']) == widget.vendor.id && _media.limits.enabled && context.read<AuthProvider>().isLoggedIn;
    await store.setJson(_kDraft, null);
    // Read even for another stall: the files are handed out once and must not turn up here later.
    final files = await _picker.takeLostFiles();
    if (!usable || files.isEmpty || !mounted || _busy || _saved != null) return;
    setState(() {
      _picking = true;
      final rating = asInt(draft['rating']);
      if (rating > 0) _rating = rating.clamp(1, 5);
      final text = asString(draft['text']);
      if (text != null) _text.text = text;
    });
    await _media.add(files);
    if (mounted) setState(() => _picking = false);
  }

  Future<void> _removeExisting(ReviewMedia media) async {
    final review = _saved?.review ?? widget.existing;
    if (review == null || _busy) return;
    final l = context.l10n;
    final ok = await confirmDialog(
      context,
      title: media.isVideo ? l.reviewRemoveVideoTitle : l.reviewRemovePhotoTitle,
      message: l.reviewRemoveMediaMessage,
      confirmLabel: l.reviewRemove,
      cancelLabel: l.commonCancel,
    );
    if (!ok || !mounted || _busy) return;
    try {
      await _media.removeExisting(review.id, media);
      widget.onMediaChanged?.call(_media.existing);
    } on ApiException catch (e) {
      if (mounted) _media.setProblems([describeError(context.l10n, e)]);
    }
  }

  void _logIn() {
    Navigator.of(context).pop();
    context.push('/login?reason=review');
  }

  // ---------- layout ----------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final loggedIn = context.watch<AuthProvider>().isLoggedIn;
    final limits = context.watch<AppConfigProvider>().settings.reviewMedia;
    _media.limits = limits;
    final locked = _saving || _media.isUploading || _saved != null;
    final content = Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _DragHandle(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(widget.existing == null ? l.reviewRateTitle(widget.vendor.displayName) : l.reviewUpdateTitle,
                        style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    Text(
                      l.reviewHowWasIt,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: IgnorePointer(
                        ignoring: locked,
                        child: StarRatingInput(value: _rating, onChanged: (v) => setState(() => _rating = v)),
                      ),
                    ),
                    // At least 22pt tall so the sheet doesn't jump when a rating is picked, but free to grow
                    // with large text instead of clipping the label.
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 22),
                      child: Text(_labels(l)[_rating],
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.brand, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _text,
                      readOnly: locked,
                      maxLines: 4,
                      maxLength: 500,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: l.reviewTextHint,
                      ),
                    ),
                    if (limits.enabled || _media.existing.isNotEmpty || _media.pending.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      _mediaSection(theme, limits: limits, loggedIn: loggedIn),
                      const SizedBox(height: 12),
                    ],
                    if (!loggedIn && _saved == null) ...[
                      const SizedBox(height: 4),
                      TextField(
                        controller: _name,
                        maxLength: 60,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                            hintText: l.reviewNameHint, prefixIcon: const Icon(Icons.person_outline_rounded)),
                      ),
                      TextButton(
                        onPressed: _busy ? null : _logIn,
                        child: Text(l.reviewLogInToTrack),
                      ),
                    ],
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(_error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
                      ),
                    const SizedBox(height: 4),
                    ..._actions(theme, loggedIn: loggedIn),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return PopScope<RateResult>(
      canPop: !_saving && !_media.isUploading && _saved == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestClose();
      },
      // Wins vertical drags before the sheet does, so a swipe can't drop a running upload.
      child: GestureDetector(
        onVerticalDragStart: _saving || _media.isUploading ? (_) {} : null,
        child: content,
      ),
    );
  }

  List<Widget> _actions(ThemeData theme, {required bool loggedIn}) {
    final strong = theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700);
    final l = context.l10n;
    if (_media.isUploading) {
      return [
        Text(
          l.reviewUploadingProgress(_media.current, _media.total),
          textAlign: TextAlign.center,
          style: strong,
        ),
        const SizedBox(height: 4),
        TextButton(onPressed: _requestClose, child: Text(l.reviewStop)),
      ];
    }
    if (_saved != null) {
      return [
        Text(
          loggedIn ? l.reviewPostedFilesMissing : l.reviewPostedLogInAgain,
          textAlign: TextAlign.center,
          style: strong,
        ),
        const SizedBox(height: 12),
        if (loggedIn && _media.canUpload) ...[
          FilledButton(onPressed: _busy ? null : _upload, child: Text(l.reviewUploadAgain)),
          const SizedBox(height: 4),
          TextButton(onPressed: _busy ? null : _close, child: Text(l.reviewFinishWithout)),
        ] else
          FilledButton(onPressed: _busy ? null : _close, child: Text(l.reviewDone)),
      ];
    }
    return [
      FilledButton(
        onPressed: _busy ? null : _submit,
        child: _saving
            ? const SizedBox(
                width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
            : Text(widget.existing == null ? l.reviewPost : l.reviewSaveChanges),
      ),
    ];
  }

  Widget _mediaSection(ThemeData theme, {required ReviewMediaConfig limits, required bool loggedIn}) {
    final l = context.l10n;
    if (!loggedIn) {
      // After a session ran out mid-upload the message below the form explains what to do.
      if (_saved != null) return const SizedBox.shrink();
      return OutlinedButton.icon(
        onPressed: _busy ? null : _logIn,
        icon: const Icon(Icons.add_a_photo_outlined, size: 20),
        label: Text(l.reviewLogInToAddMedia, textAlign: TextAlign.center),
      );
    }
    final existing = _media.existing;
    final pending = _media.pending;
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    const danger = TextStyle(color: AppColors.danger, fontSize: 13, fontWeight: FontWeight.w600);
    final videos = l.mediaVideoCount(limits.maxVideos);
    final canAdd = limits.enabled && !_media.isUploading && (_media.photosLeft > 0 || _media.videosLeft > 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (existing.isNotEmpty || pending.isNotEmpty) ...[
          SquareGrid(
            children: [
              for (final (i, media) in existing.indexed)
                _RemovableTile(
                  key: ValueKey(media.id),
                  removeLabel: media.isVideo ? l.mediaRemoveVideo(i + 1) : l.mediaRemovePhoto(i + 1),
                  onRemove: _busy ? null : () => _removeExisting(media),
                  child: ReviewMediaThumb(
                      media: media,
                      label: media.isVideo ? l.mediaVideoOnYourReview(i + 1) : l.mediaPhotoOnYourReview(i + 1)),
                ),
              for (final (i, item) in pending.indexed)
                _RemovableTile(
                  key: ObjectKey(item),
                  removeLabel: item.isVideo
                      ? l.mediaRemoveVideo(existing.length + i + 1)
                      : l.mediaRemovePhoto(existing.length + i + 1),
                  onRemove: _busy ? null : () => _removePending(item),
                  child: _PendingTile(item: item, number: existing.length + i + 1),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (limits.enabled)
            Text(l.mediaCountSummary(_media.photoCount, limits.maxPhotos, _media.videoCount, limits.maxVideos), style: muted),
          const SizedBox(height: 8),
        ],
        for (final (i, item) in pending.indexed)
          if (item.state == PendingState.failed)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.isVideo
                          ? l.mediaVideoError(existing.length + i + 1, item.error ?? '')
                          : l.mediaPhotoError(existing.length + i + 1, item.error ?? ''),
                      style: danger,
                    ),
                  ),
                  if (item.canRetry && _saved != null)
                    TextButton(onPressed: _busy ? null : () => _upload(only: item), child: Text(l.commonRetry)),
                ],
              ),
            ),
        for (final problem in _media.problems)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(problem, style: danger)),
        if (canAdd) ...[
          OutlinedButton.icon(
            onPressed: _busy ? null : _addMedia,
            icon: _picking
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.2))
                : const Icon(Icons.add_a_photo_outlined, size: 20),
            label: Text(l.mediaAdd, textAlign: TextAlign.center),
          ),
          if (existing.isEmpty && pending.isEmpty) ...[
            const SizedBox(height: 6),
            Text(
              l.mediaLimitsHint(limits.maxPhotos, Fmt.megabytes(limits.maxPhotoBytes), videos,
                  Fmt.megabytes(limits.maxVideoBytes), limits.maxVideoSeconds),
              textAlign: TextAlign.center,
              style: muted,
            ),
          ],
        ],
      ],
    );
  }

  void _removePending(PendingMedia item) {
    _media.remove(item);
    // The last file that was holding the sheet open.
    if (_saved != null && _media.pending.isEmpty) _close();
  }
}

/// Same look as the theme's drag handle.
class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      button: true,
      onTap: () => Navigator.of(context).maybePop(),
      child: SizedBox(
        height: 48,
        width: double.infinity,
        child: Center(
          child: Container(
            width: 32,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}

/// Where to take files from. Choices that are already used up are greyed out.
class _MediaSourceSheet extends StatelessWidget {
  const _MediaSourceSheet({
    required this.photosLeft,
    required this.videosLeft,
    required this.maxVideoSeconds,
    required this.hasCamera,
  });

  final int photosLeft;
  final int videosLeft;
  final int maxVideoSeconds;
  final bool hasCamera;

  @override
  Widget build(BuildContext context) {
    Widget option(MediaSource source, IconData icon, String title, String subtitle, {required bool enabled}) => ListTile(
          enabled: enabled,
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          onTap: () => Navigator.of(context).pop(source),
        );

    final l = context.l10n;
    final photos = photosLeft == 0 ? l.mediaNoMorePhotos : l.mediaUpToMore(photosLeft);
    final video = videosLeft == 0 ? l.mediaNoMoreVideos : l.mediaUpToSeconds(maxVideoSeconds);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            option(MediaSource.photos, Icons.photo_library_outlined, l.mediaChoosePhotos, photos, enabled: photosLeft > 0),
            option(MediaSource.video, Icons.video_library_outlined, l.mediaChooseVideo, video, enabled: videosLeft > 0),
            if (hasCamera) ...[
              option(MediaSource.takePhoto, Icons.photo_camera_outlined, l.mediaTakePhoto, photos, enabled: photosLeft > 0),
              option(MediaSource.recordVideo, Icons.videocam_outlined, l.mediaRecordVideo, video, enabled: videosLeft > 0),
            ],
          ],
        ),
      ),
    );
  }
}

class _RemovableTile extends StatelessWidget {
  const _RemovableTile({super.key, required this.child, required this.removeLabel, this.onRemove});

  final Widget child;
  final String removeLabel;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (onRemove != null)
          Align(
            alignment: Alignment.topRight,
            child: Semantics(
              button: true,
              label: removeLabel,
              excludeSemantics: true,
              onTap: onRemove,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onRemove,
                // A finger-sized target around the small cross.
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 5, 5, 14),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Color(0xCC1C1917), shape: BoxShape.circle),
                    child: const Icon(Icons.close_rounded, size: 16, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A picked file: local preview with its upload state on top.
class _PendingTile extends StatelessWidget {
  const _PendingTile({required this.item, required this.number});

  final PendingMedia item;
  final int number;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final failed = item.state == PendingState.failed;
    final percent = (item.progress * 100).round();
    final l = context.l10n;
    final state = switch (item.state) {
      PendingState.waiting => l.mediaStateReady,
      PendingState.uploading => l.mediaStateUploading(percent),
      PendingState.failed => l.mediaStateNotUploaded,
    };
    return Semantics(
      image: true,
      label: item.isVideo ? l.mediaPendingVideo(number, state) : l.mediaPendingPhoto(number, state),
      excludeSemantics: true,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: failed ? AppColors.danger : scheme.outline, width: failed ? 2 : 1),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (item.isVideo)
              _LocalVideoPreview(file: item.file)
            else
              Image(
                // Decoded near tile size: five full camera photos would take hundreds of MB.
                image: ResizeImage(localImage(item.file), width: 400, height: 400, policy: ResizeImagePolicy.fit),
                fit: BoxFit.cover,
                // Some phones can't draw HEIC; the server converts it.
                errorBuilder: (_, __, ___) => const ImagePlaceholder(icon: Icons.photo_rounded),
              ),
            if (item.state == PendingState.uploading)
              MediaTileStatus(
                dark: true,
                label: item.progress < 1 ? '$percent%' : l.mediaFinishing,
                indicator: SizedBox.square(
                  dimension: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    backgroundColor: Colors.white24,
                    value: item.progress > 0 && item.progress < 1 ? item.progress : null,
                  ),
                ),
              )
            else if (failed)
              MediaTileStatus(
                dark: true,
                label: l.mediaNotUploaded,
                indicator: const Icon(Icons.error_outline_rounded, size: 24, color: Color(0xFFFCA5A5)),
              )
            else if (item.isVideo)
              VideoBadge(duration: item.duration),
          ],
        ),
      ),
    );
  }
}

/// First frame of a picked video, or a plain icon when this device can't show it.
class _LocalVideoPreview extends StatefulWidget {
  const _LocalVideoPreview({required this.file});

  final XFile file;

  @override
  State<_LocalVideoPreview> createState() => _LocalVideoPreviewState();
}

class _LocalVideoPreviewState extends State<_LocalVideoPreview> {
  late final _controller = localVideo(widget.file);
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    try {
      await _controller.initialize();
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      // The icon stays.
    }
  }

  @override
  void dispose() {
    unawaited(_controller.dispose().catchError((_) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = _controller.value.size;
    if (!_ready || size.isEmpty) return const ImagePlaceholder(icon: Icons.videocam_rounded);
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox.fromSize(size: size, child: VideoPlayer(_controller)),
    );
  }
}
