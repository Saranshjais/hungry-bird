import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/api_client.dart';
import '../../core/formatters.dart';
import '../../core/links.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import '../../services/street_zaika_api.dart';
import '../../state/app_config_provider.dart';
import '../../state/auth_provider.dart';
import '../../state/city_provider.dart';
import '../../state/favorites_provider.dart';
import '../../state/preferences_provider.dart';
import '../../state/premium_provider.dart';
import '../../widgets/city_picker.dart';
import '../../widgets/common.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final auth = context.watch<AuthProvider>();
    final config = context.watch<AppConfigProvider>();
    final settings = config.settings;
    final premium = context.watch<PremiumProvider>();
    final storeUrl = defaultTargetPlatform == TargetPlatform.iOS ? settings.appStoreUrl : settings.playStoreUrl;
    final websiteUrl = config.websiteUrl;
    // iOS only ever shows an existing pass (no "Get Premium": App Store rule 3.1.1).
    final showPremium = premium.enabled && (premium.isPremium || PremiumProvider.storeAllowed);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: readableInsets(context, EdgeInsets.fromLTRB(16, 16, 16, navBarSpace(context))),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 16),
              child: Text(l.profileTitle, style: theme.textTheme.headlineMedium),
            ),
            auth.isLoggedIn ? const _UserCard() : const _GuestCard(),
            if (auth.needsEmailVerification) ...[
              const SizedBox(height: 12),
              _VerifyEmailBanner(email: auth.user!.email, forPremium: premium.enabled && PremiumProvider.storeAllowed),
            ],
            if (showPremium) ...[
              const SizedBox(height: 12),
              _PremiumCard(active: premium.isPremium, until: premium.premiumUntil),
            ],
            const SizedBox(height: 20),
            _Section(
              title: l.profileYourActivity,
              children: [
                _Tile(
                  icon: Icons.add_location_alt_outlined,
                  title: l.submitTitle,
                  subtitle: l.profileSuggestStallHint,
                  onTap: () => context.push('/submit'),
                ),
                if (auth.isLoggedIn) ...[
                  _Tile(icon: Icons.storefront_outlined, title: l.mySubmissionsTitle, onTap: () => context.push('/profile/submissions')),
                  _Tile(icon: Icons.rate_review_outlined, title: l.myReviewsTitle, onTap: () => context.push('/profile/reviews')),
                ],
                _Tile(icon: Icons.favorite_border_rounded, title: l.profileSavedStalls, onTap: () => context.go('/saved')),
              ],
            ),
            _Section(
              title: l.profilePreferences,
              children: [
                _Tile(
                  icon: Icons.location_city_outlined,
                  title: l.profileCity,
                  trailingText: context.select<CityProvider, String?>((c) => c.selected?.name),
                  onTap: () => showCityPicker(context),
                ),
                _Tile(
                  icon: Icons.dark_mode_outlined,
                  title: l.settingsAppearance,
                  trailingText: switch (context.select<PreferencesProvider, ThemeMode>((p) => p.themeMode)) {
                    ThemeMode.light => l.settingsThemeLight,
                    ThemeMode.dark => l.settingsThemeDark,
                    ThemeMode.system => l.settingsThemeSystem,
                  },
                  onTap: () => context.push('/settings'),
                ),
                _Tile(icon: Icons.settings_outlined, title: l.settingsTitle, onTap: () => context.push('/settings')),
              ],
            ),
            _Section(
              title: l.profileSupport,
              children: [
                _Tile(icon: Icons.support_agent_rounded, title: l.helpTitle, onTap: () => context.push('/help')),
                _Tile(
                  icon: Icons.share_outlined,
                  title: l.profileShareApp,
                  onTap: () => SharePlus.instance.share(ShareParams(
                    text: l.profileShareText(storeUrl.isNotEmpty ? storeUrl : websiteUrl),
                  )),
                ),
                if (storeUrl.isNotEmpty)
                  _Tile(icon: Icons.star_outline_rounded, title: l.profileRateApp, onTap: () => Links.open(context, storeUrl)),
                _Tile(icon: Icons.info_outline_rounded, title: l.profileAbout, onTap: () => context.push('/about')),
                _Tile(icon: Icons.privacy_tip_outlined, title: l.profilePrivacy, onTap: () => Links.open(context, '$websiteUrl/privacy', inApp: true)),
                _Tile(icon: Icons.description_outlined, title: l.profileTerms, onTap: () => Links.open(context, '$websiteUrl/terms', inApp: true)),
              ],
            ),
            if (auth.isLoggedIn)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.dangerSoft)),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(l.profileLogOutTitle),
                        content: Text(l.profileLogOutBody),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.commonCancel)),
                          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.commonLogOut)),
                        ],
                      ),
                    );
                    if (ok == true && context.mounted) {
                      await context.read<AuthProvider>().logout();
                      if (context.mounted) showSnack(context, context.l10n.profileLoggedOut);
                    }
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(l.commonLogOut),
                ),
              ),
            const SizedBox(height: 16),
            const _VersionLabel(),
          ],
        ),
      ),
    );
  }
}

class _UserCard extends StatefulWidget {
  const _UserCard();

  @override
  State<_UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<_UserCard> {
  int? _reviews;
  int? _suggestions;

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    final api = context.read<StreetZaikaApi>();
    try {
      final results = await Future.wait([api.myReviews(), api.mySubmissions()]);
      if (!mounted) return;
      setState(() {
        _reviews = results[0].length;
        _suggestions = results[1].length;
      });
    } on ApiException {
      // Counts are decorative; leave them blank when offline.
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final user = context.watch<AuthProvider>().user!;
    final saved = context.select<FavoritesProvider, int>((f) => f.count);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFB923C), AppColors.brandDark]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 62,
                height: 62,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), shape: BoxShape.circle),
                child: Text(Fmt.initials(user.name), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleLarge?.copyWith(color: Colors.white)),
                    Text(user.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                    if (user.createdAt != null)
                      Text(l.profileMemberSince(Fmt.date(user.createdAt)), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              IconButton.filled(
                tooltip: l.settingsEditProfile,
                style: IconButton.styleFrom(backgroundColor: Colors.white),
                onPressed: () => context.push('/profile/edit'),
                icon: const Icon(Icons.edit_rounded, color: AppColors.brandDark, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                _Stat(value: '$saved', label: l.profileStatSaved, onTap: () => context.go('/saved')),
                _Stat(value: _reviews?.toString() ?? '–', label: l.profileStatReviews, onTap: () => context.push('/profile/reviews')),
                _Stat(value: _suggestions?.toString() ?? '–', label: l.profileStatSuggestions, onTap: () => context.push('/profile/submissions')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.onTap});

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        // Scale down rather than break "Suggestions" on narrow screens with large text.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuestCard extends StatelessWidget {
  const _GuestCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(builder: (context, constraints) {
            final title = l.profileJoinTitle;
            final style = theme.textTheme.titleLarge?.copyWith(color: Colors.white);
            final logo = Container(
              width: 52,
              height: 52,
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(color: AppColors.brand, shape: BoxShape.circle),
              child: Image.asset('assets/images/logo_mark_white.png'),
            );
            // Logo above the title when "Street Zaika" can't fit beside it (cover screens, large text).
            if (!wordsFit(context, title, style ?? const TextStyle(), constraints.maxWidth - 66)) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [logo, const SizedBox(height: 12), Text(title, style: style)],
              );
            }
            return Row(
              children: [
                logo,
                const SizedBox(width: 14),
                Expanded(child: Text(title, style: style)),
              ],
            );
          }),
          const SizedBox(height: 10),
          Text(
            l.profileJoinBody,
            style: const TextStyle(color: Colors.white70, height: 1.45),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(onPressed: () => context.push('/register'), child: Text(l.profileSignUp)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white38)),
                  onPressed: () => context.push('/login'),
                  child: Text(l.commonLogIn),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VerifyEmailBanner extends StatelessWidget {
  const _VerifyEmailBanner({required this.email, required this.forPremium});

  final String email;
  final bool forPremium;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Material(
      color: AppColors.brandSoft,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: AppColors.brandLight)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/verify-email'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              const Icon(Icons.mark_email_unread_outlined, color: AppColors.brandDark),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.profileEmailNotVerified, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(
                      forPremium ? l.profileVerifyEmailHintPremium(email) : l.profileVerifyEmailHint(email),
                      style: const TextStyle(color: AppColors.inkSoft, fontSize: 13, height: 1.35),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.brandDark),
            ],
          ),
        ),
      ),
    );
  }
}

class _PremiumCard extends StatelessWidget {
  const _PremiumCard({required this.active, required this.until});

  final bool active;
  final DateTime? until;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return SurfaceCard(
      onTap: () => context.push('/premium'),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(color: AppColors.premiumSoft, shape: BoxShape.circle),
            child: const Icon(Icons.workspace_premium_rounded, color: AppColors.premium),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(active ? l.profilePremiumActive : l.profileGetPremium, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  active
                      ? (until == null ? l.profilePremiumAllUnlocked : l.profilePremiumUntil(Fmt.date(until)))
                      : l.profilePremiumPitch,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 8),
            child: Text(title.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 1.1, fontWeight: FontWeight.w800, color: theme.colorScheme.onSurfaceVariant)),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  children[i],
                  if (i < children.length - 1) const Divider(indent: 56),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, this.subtitle, this.trailingText, required this.onTap});

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600);
    // The value (e.g. a long city name) moves under the title when both don't fit on one line
    // (list + tile padding, leading icon and chevron take ~144pt of the list's width).
    final listWidth = math.min(MediaQuery.sizeOf(context).width, kContentMaxWidth + 32);
    final room = listWidth - 144;
    final valueBelow = trailingText != null &&
        textWidth(context, title, theme.listTileTheme.titleTextStyle ?? const TextStyle()) +
                textWidth(context, trailingText!, valueStyle ?? const TextStyle()) >
            room;
    final subtitleText = subtitle ?? (valueBelow ? trailingText : null);
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.brand),
      title: Text(title),
      subtitle: subtitleText == null ? null : Text(subtitleText),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null && !valueBelow)
            // A long city name must not take the whole tile (ListTile asserts and the page fails to lay out).
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: listWidth * 0.38),
              child: Text(trailingText!, maxLines: 1, overflow: TextOverflow.ellipsis, style: valueStyle),
            ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _VersionLabel extends StatelessWidget {
  const _VersionLabel();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snap) => Center(
        child: Text(
          snap.hasData ? 'Street Zaika v${snap.data!.version} (${snap.data!.buildNumber})' : 'Street Zaika',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
