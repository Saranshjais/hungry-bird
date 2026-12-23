import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import '../../models/review.dart';
import '../../models/trail.dart';
import '../../models/vendor.dart';
import '../../services/street_zaika_api.dart';
import '../../services/location_service.dart';
import '../../state/app_config_provider.dart';
import '../../state/city_provider.dart';
import '../../state/notifications_provider.dart';
import '../../state/premium_provider.dart';
import '../../widgets/common.dart';
import '../../widgets/vendor_cards.dart';
import 'home_widgets.dart';

/// Async state for one home section.
class _Load<T> {
  T? data;
  ApiException? error;
  bool loading = false;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _gems = _Load<List<Vendor>>();
  final _top = _Load<List<Vendor>>();
  final _nearby = _Load<List<Vendor>>();
  final _trails = _Load<List<FoodTrail>>();
  final _community = _Load<List<CommunityReview>>();

  String? _citySlug;
  String? _nearbyKey;
  String? _unlockKey;
  late final LocationProvider _location;

  StreetZaikaApi get _api => context.read<StreetZaikaApi>();

  @override
  void initState() {
    super.initState();
    _location = context.read<LocationProvider>();
    _location.addListener(_onLocationChanged);
    // The splash screen may already have a GPS fix before Home is built.
    if (_location.position != null) _onLocationChanged();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final slug = context.watch<CityProvider>().selectedSlug;
    // Gaining/losing Premium (or the admin switch) changes what the server locks.
    final unlock = context.watch<PremiumProvider>().unlockKey;
    final unlockChanged = _unlockKey != null && unlock != _unlockKey;
    _unlockKey = unlock;
    if (slug != null && (slug != _citySlug || unlockChanged)) {
      _citySlug = slug;
      _loadCitySections();
    }
    if (unlockChanged) {
      _nearbyKey = null;
      _onLocationChanged();
    }
  }

  @override
  void dispose() {
    _location.removeListener(_onLocationChanged);
    super.dispose();
  }

  Future<void> _run<T>(_Load<T> slot, Future<T> Function() task) async {
    setState(() {
      slot.loading = true;
      slot.error = null;
    });
    try {
      final result = await task();
      if (!mounted) return;
      setState(() => slot.data = result);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => slot.error = e);
    } finally {
      if (mounted) setState(() => slot.loading = false);
    }
  }

  void _loadCitySections() {
    final city = _citySlug;
    unawaited(_run(_gems, () async => (await _api.getVendors(city: city, hiddenGem: true, limit: 10)).vendors));
    unawaited(_run(_top, () async => (await _api.getVendors(city: city, sort: VendorSort.popular, limit: 6)).vendors));
    if (city != null) {
      // A previous city's trails must not linger while this city's load.
      _trails.data = null;
      unawaited(_run(_trails, () => _api.getTrails(city: city)));
    }
    _loadCommunity();
  }

  void _loadCommunity() => unawaited(_run(_community, () => _api.getCommunityReviews(city: _citySlug)));

  void _onLocationChanged() {
    final pos = _location.position;
    if (pos == null) {
      if (mounted) setState(() {});
      return;
    }
    // Avoid refetching for tiny GPS jitter.
    final key = '${pos.latitude.toStringAsFixed(3)},${pos.longitude.toStringAsFixed(3)}';
    if (key == _nearbyKey) return;
    _nearbyKey = key;
    unawaited(_run(_nearby, () => _api.getNearby(lat: pos.latitude, lng: pos.longitude, radiusKm: 5, limit: 10)));
  }

  Future<void> _refresh() async {
    final config = context.read<AppConfigProvider>();
    final notifications = context.read<NotificationsProvider>();
    _nearbyKey = null;
    _loadCitySections();
    await Future.wait([
      config.load(),
      notifications.load(city: _citySlug),
      _location.refreshIfPermitted(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<AppConfigProvider>();
    final l = context.l10n;
    final cityName = context.select<CityProvider, String?>((c) => c.selected?.name);
    final announcement = config.settings.announcement;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refresh,
        edgeOffset: 120,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: HomeHeader()),
            if (announcement.isNotEmpty) SliverToBoxAdapter(child: AnnouncementStrip(text: announcement)),
            SliverToBoxAdapter(child: BannerCarousel(banners: config.banners)),
            if (config.categories.isNotEmpty) ...[
              SliverToBoxAdapter(child: SectionHeader(title: l.homeCraving)),
              SliverToBoxAdapter(child: CategoryStrip(categories: config.categories)),
            ],
            SliverToBoxAdapter(
              child: SectionHeader(
                title: l.homeHiddenGemsTitle,
                subtitle: l.homeHiddenGemsSubtitle,
                onSeeAll: () => context.push(Uri(path: '/vendors', queryParameters: {'hidden': '1', 'title': l.homeHiddenGemsListTitle}).toString()),
              ),
            ),
            SliverToBoxAdapter(child: _carousel(_gems, onRetry: _loadCitySections)),
            SliverToBoxAdapter(child: _nearbySection()),
            SliverToBoxAdapter(
              child: SectionHeader(
                title: cityName == null ? l.homeMostLovedInYourCity : l.homeMostLovedIn(cityName),
                subtitle: l.homeMostLovedSubtitle,
                onSeeAll: () => context.push(Uri(path: '/vendors', queryParameters: {'sort': 'popular', 'title': l.homeMostLovedListTitle}).toString()),
              ),
            ),
            _topList(),
            if ((_trails.data ?? const []).isNotEmpty) ...[
              SliverToBoxAdapter(child: SectionHeader(title: l.homeFoodTrails, subtitle: l.homeFoodTrailsSubtitle)),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 190,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _trails.data!.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => TrailCard(trail: _trails.data![i]),
                  ),
                ),
              ),
            ],
            if ((_community.data ?? const []).isNotEmpty) ...[
              SliverToBoxAdapter(child: SectionHeader(title: l.homeCommunity)),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 178,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _community.data!.length.clamp(0, 10),
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => CommunityReviewCard(review: _community.data![i]),
                  ),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SuggestStallCard()),
            SliverToBoxAdapter(child: SizedBox(height: navBarSpace(context))),
          ],
        ),
      ),
    );
  }

  Widget _carousel(_Load<List<Vendor>> slot, {required VoidCallback onRetry}) {
    final l = context.l10n;
    if (slot.error != null && slot.data == null) {
      return ErrorState(message: describeError(l, slot.error!), onRetry: onRetry, compact: true);
    }
    final items = slot.data;
    if (items != null && items.isEmpty) {
      return EmptyState(
        icon: Icons.diamond_outlined,
        title: l.homeNoGemsTitle,
        message: l.homeNoGemsMessage,
        compact: true,
      );
    }
    return SizedBox(
      height: 252,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items?.length ?? 3,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => items == null ? const VendorCardSkeleton() : VendorCard(vendor: items[i]),
      ),
    );
  }

  Widget _nearbySection() {
    final location = context.watch<LocationProvider>();
    final l = context.l10n;
    if (location.hasFix) {
      final items = _nearby.data;
      return Column(
        children: [
          SectionHeader(
            title: l.homeNearYou,
            subtitle: l.homeNearYouSubtitle,
            onSeeAll: () => context.push(Uri(path: '/vendors', queryParameters: {'sort': 'distance', 'scope': 'all', 'title': l.homeNearYou}).toString()),
          ),
          if (_nearby.error != null && items == null)
            ErrorState(message: describeError(l, _nearby.error!), onRetry: () {
              _nearbyKey = null;
              _onLocationChanged();
            }, compact: true)
          else if (items != null && items.isEmpty)
            EmptyState(
              icon: Icons.near_me_disabled_outlined,
              title: l.homeNothingNearbyTitle,
              message: l.homeNothingNearbyMessage,
              compact: true,
            )
          else
            SizedBox(
              height: 252,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items?.length ?? 3,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => items == null ? const VendorCardSkeleton() : VendorCard(vendor: items[i]),
              ),
            ),
        ],
      );
    }

    final action = location.busy
        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.gem))
        : TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.gem),
            onPressed: () async {
              if (location.status == LocationStatus.deniedForever || location.status == LocationStatus.serviceDisabled) {
                await location.openSettings();
              } else {
                await location.locate();
              }
            },
            child: Text(location.status == LocationStatus.deniedForever ? l.homeLocationSettings : l.homeLocationEnable),
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.gemSoft,
          borderRadius: BorderRadius.circular(20),
        ),
        child: LayoutBuilder(builder: (context, constraints) {
          // On cover screens / with large text the button moves under the copy so the title
          // keeps enough width not to break mid-word.
          final stacked = constraints.maxWidth < 260 * MediaQuery.textScalerOf(context).scale(15) / 15;
          return Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.near_me_rounded, color: AppColors.gem),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.homeNearbyPromptTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
                    const SizedBox(height: 2),
                    Text(
                      location.message.isNotEmpty ? location.message : l.homeNearbyPromptMessage,
                      style: const TextStyle(color: AppColors.inkSoft, fontSize: 12.5, height: 1.35),
                    ),
                    if (stacked) action,
                  ],
                ),
              ),
              if (!stacked) ...[const SizedBox(width: 8), action],
            ],
          );
        }),
      ),
    );
  }

  Widget _topList() {
    final items = _top.data;
    final l = context.l10n;
    if (_top.error != null && items == null) {
      return SliverToBoxAdapter(child: ErrorState(message: describeError(l, _top.error!), onRetry: _loadCitySections, compact: true));
    }
    if (items != null && items.isEmpty) {
      return SliverToBoxAdapter(
        child: EmptyState(
          icon: Icons.storefront_outlined,
          title: l.homeNoStallsTitle,
          message: l.homeNoStallsMessage,
          compact: true,
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverToBoxAdapter(
        child: VendorTileColumn(children: [
          for (var i = 0; i < (items?.length ?? 3); i++) items == null ? const VendorTileSkeleton() : VendorTile(vendor: items[i]),
        ]),
      ),
    );
  }
}
