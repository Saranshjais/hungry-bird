import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/links.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import '../../models/app_content.dart';
import '../../models/review.dart';
import '../../models/trail.dart';
import '../../state/city_provider.dart';
import '../../state/notifications_provider.dart';
import '../../widgets/city_picker.dart';
import '../../widgets/common.dart';
import '../premium/paywall.dart';

class HomeHeader extends StatefulWidget {
  const HomeHeader({super.key});

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _submit(String value) {
    final q = value.trim();
    context.go(q.isEmpty ? '/explore' : Uri(path: '/explore', queryParameters: {'q': q}).toString());
    _search.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final city = context.watch<CityProvider>().selected;
    final unread = context.select<NotificationsProvider, int>((n) => n.unreadCount);
    final theme = Theme.of(context);
    final l = context.l10n;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFB923C), AppColors.brand, AppColors.brandDark],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 12, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset('assets/images/logo_mark_white.png', height: 34),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => showCityPicker(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.homeExploring, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
                            Row(
                              children: [
                                const Icon(Icons.location_on_rounded, color: Colors.white, size: 18),
                                const SizedBox(width: 2),
                                Flexible(
                                  child: Text(
                                    city?.name ?? l.homeChooseCity,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                                  ),
                                ),
                                const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l.notificationsTitle,
                    onPressed: () => context.push('/notifications'),
                    style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.2)),
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      backgroundColor: AppColors.ink,
                      child: const Icon(Icons.notifications_none_rounded, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: '${l.homeHeadline}\n'),
                  TextSpan(text: l.homeHeadlineHighlight, style: const TextStyle(color: Color(0xFFFFEDD5))),
                ]),
                style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white, height: 1.2, fontSize: 25),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                // Search keeps a phone-like width on tablets instead of spanning the whole header.
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _submit,
                    style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      hintText: l.homeSearchHint,
                      hintStyle: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w500),
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.all(6),
                        child: IconButton.filled(
                          tooltip: l.homeSearch,
                          style: IconButton.styleFrom(backgroundColor: AppColors.ink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          onPressed: () => _submit(_search.text),
                          icon: const Icon(Icons.tune_rounded, color: Colors.white, size: 20),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AnnouncementStrip extends StatelessWidget {
  const AnnouncementStrip({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.brandSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.brandLight),
        ),
        child: Row(
          children: [
            const Icon(Icons.campaign_rounded, color: AppColors.brand),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text, style: const TextStyle(color: AppColors.inkSoft, fontWeight: FontWeight.w600, height: 1.35)),
            ),
          ],
        ),
      ),
    );
  }
}

class BannerCarousel extends StatefulWidget {
  const BannerCarousel({super.key, required this.banners});

  final List<AppBanner> banners;

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  PageController _controller = PageController(viewportFraction: 0.9);
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_controller.hasClients || widget.banners.length < 2) return;
      final next = (_index + 1) % widget.banners.length;
      _controller.animateToPage(next, duration: const Duration(milliseconds: 500), curve: Curves.easeOutCubic);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Phones show 90%-wide banners; wider screens keep them banner-sized (~420pt) with
  /// neighbours peeking in, instead of one stretched strip.
  PageController _controllerFor(double width) {
    final fraction = width > 600 ? (420 / width).clamp(0.3, 0.9) : 0.9;
    if (_controller.viewportFraction != fraction) {
      final old = _controller;
      _controller = PageController(viewportFraction: fraction, initialPage: _index);
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    return _controller;
  }

  @override
  Widget build(BuildContext context) {
    final banners = widget.banners;
    final width = MediaQuery.sizeOf(context).width;
    // On wide screens the row of banners starts at the content edge instead of centring the first.
    final wide = width > 600;
    return Column(
      children: [
        const SizedBox(height: 18),
        Container(
          height: 168,
          padding: EdgeInsets.symmetric(horizontal: wide ? 10 : 0),
          child: PageView.builder(
            controller: _controllerFor(width),
            padEnds: !wide,
            itemCount: banners.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) {
              final banner = banners[i];
              final clickable = banner.linkType != LinkType.none;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Material(
                    child: InkWell(
                      onTap: clickable ? () => Links.follow(context, banner.linkType, banner.linkValue) : null,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (banner.assetImage != null)
                            Image.asset(banner.assetImage!, fit: BoxFit.cover, semanticLabel: banner.title)
                          else
                            Semantics(
                              image: true,
                              label: banner.showTitle ? null : banner.title,
                              child: AppNetworkImage(url: banner.imageUrl),
                            ),
                          if (banner.showTitle) ...[
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [Color(0xCC1C1917), Color(0x001C1917)],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  SizedBox(
                                    width: 220,
                                    child: Text(
                                      banner.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.15),
                                    ),
                                  ),
                                  if (banner.subtitle != null) ...[
                                    const SizedBox(height: 4),
                                    SizedBox(
                                      width: 220,
                                      child: Text(
                                        banner.subtitle!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (banners.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(banners.length, (i) {
                final active = i == _index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: 6,
                  width: active ? 18 : 6,
                  decoration: BoxDecoration(
                    color: active ? AppColors.brand : Theme.of(context).colorScheme.outline,
                    borderRadius: BorderRadius.circular(6),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}

class CategoryStrip extends StatelessWidget {
  const CategoryStrip({super.key, required this.categories});

  final List<FoodCategory> categories;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Room for the 64pt icon and two label lines at the user's text size.
    final labelLines = MediaQuery.textScalerOf(context).scale(theme.textTheme.labelSmall?.fontSize ?? 11) * 1.2 * 2;
    return SizedBox(
      height: math.max(104, 64 + 8 + labelLines + 6),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, i) {
          final cat = categories[i];
          return SizedBox(
            width: 82,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => context.push(Uri(path: '/vendors', queryParameters: {'category': cat.slug, 'title': cat.name}).toString()),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.brandLight, width: 2),
                      boxShadow: [BoxShadow(color: AppColors.brand.withValues(alpha: 0.12), blurRadius: 12, offset: const Offset(0, 4))],
                    ),
                    child: cat.imageUrl != null
                        ? ClipOval(child: AppNetworkImage(url: cat.imageUrl, width: 60, height: 60))
                        : Text(cat.icon ?? '🍽️', style: const TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cat.name,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.2),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class TrailCard extends StatelessWidget {
  const TrailCard({super.key, required this.trail});

  final FoodTrail trail;

  @override
  Widget build(BuildContext context) {
    final stops = trail.stopCount <= 0 ? '' : context.l10n.homeTrailStops(trail.stopCount);
    return SizedBox(
      width: 280,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Material(
          child: InkWell(
            onTap: () => showTrailSheet(context, trail),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (trail.locked)
                  LockedImage(url: trail.imageUrl, lockSize: 22)
                else
                  AppNetworkImage(url: trail.imageUrl, placeholderIcon: Icons.route_rounded),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x001C1917), Color(0xE61C1917)],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (trail.locked) const VendorBadge(BadgeKind.premium, small: true),
                          if (stops.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: AppColors.brand, borderRadius: BorderRadius.circular(20)),
                              child: Text(stops, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        trail.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800, height: 1.2),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [trail.duration, trail.price].whereType<String>().join(' • '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A trail's details. Unlocked: its stops (a stop linked to a listed stall opens it).
/// Locked (Premium): what it is and how many stops, plus the paywall.
Future<void> showTrailSheet(BuildContext context, FoodTrail trail) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final l = sheetContext.l10n;
      final muted = theme.colorScheme.onSurfaceVariant;
      // Long trails scroll instead of overflowing short screens.
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (trail.locked) ...[
                const Align(alignment: Alignment.centerLeft, child: VendorBadge(BadgeKind.premium)),
                const SizedBox(height: 8),
              ],
              Text(trail.title, style: theme.textTheme.titleLarge),
              if (trail.description != null) ...[
                const SizedBox(height: 6),
                Text(trail.description!, style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
              ],
              if (trail.duration != null || trail.price != null) ...[
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  if (trail.duration != null)
                    Chip(
                      avatar: const Icon(Icons.schedule_rounded, size: 16),
                      label: Text(trail.duration!, overflow: TextOverflow.ellipsis),
                    ),
                  if (trail.price != null)
                    Chip(
                      avatar: const Icon(Icons.payments_outlined, size: 16),
                      label: Text(trail.price!, overflow: TextOverflow.ellipsis),
                    ),
                ]),
              ],
              const SizedBox(height: 16),
              if (trail.locked) ...[
                LockedHeading(
                  title: trail.stopCount <= 0 ? l.homeTrailPremium : l.homeTrailStopsToDiscover(trail.stopCount),
                  subtitle: l.homeTrailStopsArePremium,
                ),
                const SizedBox(height: 16),
                PaywallPanel(onUnlocked: () => Navigator.of(sheetContext).pop()),
              ] else if (trail.stops.isNotEmpty) ...[
                Text(l.homeTrailStopsHeading, style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                for (final (i, stop) in trail.stops.indexed)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.brandSoft,
                      child: Text('${i + 1}', style: const TextStyle(color: AppColors.brand, fontWeight: FontWeight.w800, fontSize: 13)),
                    ),
                    title: Text(stop.name),
                    subtitle: stop.note == null ? null : Text(stop.note!),
                    trailing: stop.vendorId == null ? null : const Icon(Icons.chevron_right_rounded),
                    onTap: stop.vendorId == null
                        ? null
                        : () {
                            Navigator.of(sheetContext).pop();
                            context.push('/vendor/${stop.vendorId}');
                          },
                  ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class CommunityReviewCard extends StatelessWidget {
  const CommunityReviewCard({super.key, required this.review});

  final CommunityReview review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 270,
      child: SurfaceCard(
        onTap: review.vendorId == null ? null : () => context.push('/vendor/${review.vendorId}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Avatar(name: review.authorName, size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(review.authorName, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
                      Text(Fmt.timeAgo(review.createdAt), style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                StarRow(rating: review.rating, size: 14),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              // Up to three lines; fewer when large text leaves less room in the fixed-height strip.
              child: LayoutBuilder(builder: (context, constraints) {
                final style = theme.textTheme.bodyMedium?.copyWith(height: 1.4);
                final lineHeight = MediaQuery.textScalerOf(context).scale(style?.fontSize ?? 14) * 1.4;
                return Text(
                  '“${review.text ?? ''}”',
                  maxLines: (constraints.maxHeight / lineHeight).floor().clamp(1, 3),
                  overflow: TextOverflow.ellipsis,
                  style: style,
                );
              }),
            ),
            Row(
              children: [
                const Icon(Icons.storefront_rounded, size: 15, color: AppColors.brand),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    review.vendorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.brand, fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SuggestStallCard extends StatelessWidget {
  const SuggestStallCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.homeKnowAGem, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(
                    l.homeKnowAGemMessage,
                    style: const TextStyle(color: Colors.white70, height: 1.4, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                    onPressed: () => context.push('/submit'),
                    icon: const Icon(Icons.add_location_alt_rounded, size: 20),
                    label: Text(l.browserSuggestStall),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Text('🛺', style: TextStyle(fontSize: 54)),
          ],
        ),
      ),
    );
  }
}
