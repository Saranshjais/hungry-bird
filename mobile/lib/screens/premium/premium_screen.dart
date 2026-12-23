import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import '../../models/premium.dart';
import '../../state/auth_provider.dart';
import '../../state/premium_provider.dart';
import '../../widgets/common.dart';
import 'paywall.dart';

/// Street Zaika Premium: the account's pass, its history and — on Android only — the passes on sale.
///
/// iOS never shows prices, plans or a buy button (App Store rule 3.1.1); it only reports status.
class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> with WidgetsBindingObserver {
  int? _planId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Back from the UPI app (or later): the webhook may have activated the pass meanwhile.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) context.read<PremiumProvider>().refreshStatus();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final premium = context.read<PremiumProvider>();
    await Future.wait([
      if (PremiumProvider.storeAllowed) premium.loadPlans(),
      premium.refreshStatus(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final premium = context.watch<PremiumProvider>();
    final auth = context.watch<AuthProvider>();
    final sells = PremiumProvider.storeAllowed;
    final l = context.l10n;

    if (!premium.enabled) {
      return Scaffold(
        appBar: AppBar(title: Text(l.premiumTitle)),
        body: EmptyState(
          icon: Icons.workspace_premium_outlined,
          title: l.premiumUnavailableTitle,
          message: l.premiumUnavailableMessage,
        ),
      );
    }

    final plans = sells ? premium.plans : const <PremiumPlan>[];
    final selected = plans.isEmpty ? null : plans.firstWhere((p) => p.id == _planId, orElse: () => plans.first);
    final history = premium.status?.history ?? const [];
    final active = premium.isPremium;

    return Scaffold(
      appBar: AppBar(title: Text(l.premiumTitle)),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          // Without the pay bar the list itself has to clear the home indicator / nav bar.
          padding: readableInsets(context, EdgeInsets.fromLTRB(16, 8, 16, 24 + (selected == null ? MediaQuery.paddingOf(context).bottom : 0))),
          children: [
            const _Hero(),
            const SizedBox(height: 16),
            _StatusCard(loggedIn: auth.isLoggedIn, active: active, until: premium.premiumUntil, sells: sells),
            if (premium.benefits.isNotEmpty && (sells || active)) ...[
              _heading(context, active && !sells ? l.premiumWhatsUnlocked : l.premiumWhatYouGet),
              SurfaceCard(
                child: Column(children: [for (final b in premium.benefits) BenefitRow(text: b)]),
              ),
            ],
            if (sells) ...[
              _heading(context, active ? l.premiumAddMoreDays : l.premiumChoosePass),
              if (!premium.paymentsAvailable || plans.isEmpty)
                SurfaceCard(
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.premium),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l.premiumCantBuy,
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              if (plans.isNotEmpty)
                RadioGroup<int>(
                  groupValue: selected!.id,
                  onChanged: (id) => setState(() => _planId = id),
                  child: Column(
                    children: [
                      for (final plan in plans)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: PlanTile(
                            plan: plan,
                            selected: plan.id == selected.id,
                            caption: plan.extensionLabel(active ? premium.premiumUntil : null),
                            onTap: () => setState(() => _planId = plan.id),
                          ),
                        ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                child: Text(
                  '${oneTimeNote(l, premium.config)} ${l.premiumBuyAgainNote}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ],
            if (history.isNotEmpty) ...[
              _heading(context, l.premiumHistory),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < history.length; i++) ...[
                      _HistoryRow(event: history[i], showAmount: sells),
                      if (i < history.length - 1) const Divider(indent: 16, endIndent: 16),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: selected == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: ReadableWidth(
                child: FilledButton(
                  onPressed: premium.purchaseOffered && !premium.buying ? () => startPremiumPurchase(context, selected) : null,
                  child: premium.buying
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : Text(payLabel(l, selected, premium.config), maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
            ),
    );
  }

  Widget _heading(BuildContext context, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
      child: Text(text, style: theme.textTheme.titleLarge?.copyWith(fontSize: 19)),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.ink, Color(0xFF4C1D95)]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(color: AppColors.premiumSoft, shape: BoxShape.circle),
            child: const Icon(Icons.workspace_premium_rounded, color: AppColors.premium, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.premiumTitle,
                    style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                  context.l10n.premiumHeroTagline,
                  style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.loggedIn, required this.active, required this.until, required this.sells});

  final bool loggedIn;
  final bool active;
  final DateTime? until;
  final bool sells;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final l = context.l10n;
    final (IconData icon, Color color, String title, String message) = !loggedIn
        ? (
            Icons.person_outline_rounded,
            muted,
            l.premiumStatusLoggedOut,
            sells ? l.premiumStatusLoggedOutSells : l.premiumStatusLoggedOutBody,
          )
        : active
            ? (
                Icons.verified_rounded,
                AppColors.success,
                l.premiumStatusActive,
                until == null ? l.premiumStatusActiveBody : l.premiumStatusActiveUntil(Fmt.date(until)),
              )
            : (
                Icons.lock_outline_rounded,
                AppColors.premium,
                sells ? l.premiumStatusNone : l.premiumStatusInactive,
                sells ? l.premiumStatusNoneBody : l.premiumStatusInactiveBody,
              );
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(message, style: theme.textTheme.bodyMedium?.copyWith(color: muted, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
          if (!loggedIn) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.push('/login?reason=premium'),
              icon: const Icon(Icons.login_rounded),
              label: Text(l.commonLogIn),
            ),
          ],
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.event, required this.showAmount});

  final PremiumEvent event;

  /// Amounts paid stay off the iOS app (no prices there at all).
  final bool showAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final details = [
      if (event.createdAt != null) Fmt.date(event.createdAt),
      if (showAmount && event.amountPaise != null && event.amountPaise! > 0) Fmt.rupees(event.amountPaise!),
      if (event.endsAt != null) context.l10n.premiumHistoryEnds(Fmt.date(event.endsAt)),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(event.kind == 'revoke' ? Icons.remove_circle_outline_rounded : Icons.add_circle_outline_rounded, color: muted, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.days > 0 && event.kind != 'revoke' ? '${event.title} · +${Fmt.days(event.days)}' : event.title,
                  style: theme.textTheme.titleSmall,
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(details, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
