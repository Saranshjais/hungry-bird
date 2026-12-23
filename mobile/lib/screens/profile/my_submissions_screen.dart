import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../services/street_zaika_api.dart';
import '../../widgets/common.dart';

class MySubmissionsScreen extends StatefulWidget {
  const MySubmissionsScreen({super.key});

  @override
  State<MySubmissionsScreen> createState() => _MySubmissionsScreenState();
}

class _MySubmissionsScreenState extends State<MySubmissionsScreen> {
  List<Submission>? _items;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final items = await context.read<StreetZaikaApi>().mySubmissions();
      if (mounted) setState(() => _items = items);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: Text(l.mySubmissionsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.brand,
        foregroundColor: Colors.white,
        onPressed: () => context.push('/submit'),
        icon: const Icon(Icons.add_location_alt_rounded),
        label: Text(l.submitTitle),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _error != null && items == null
            ? ListView(children: [ErrorState(message: describeError(l, _error!), onRetry: _load)])
            : items == null
                ? const Center(child: CircularProgressIndicator())
                : items.isEmpty
                    ? ListView(children: [
                        EmptyState(
                          icon: Icons.add_location_alt_outlined,
                          title: l.mySubmissionsEmptyTitle,
                          message: l.mySubmissionsEmptyMessage,
                        ),
                      ])
                    : ListView.separated(
                        padding: readableInsets(context, EdgeInsets.fromLTRB(16, 16, 16, 100 + MediaQuery.paddingOf(context).bottom)),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _SubmissionCard(item: items[i]),
                      ),
      ),
    );
  }
}

class _SubmissionCard extends StatelessWidget {
  const _SubmissionCard({required this.item});

  final Submission item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final (label, fg, bg, icon) = switch (item.status) {
      'approved' => (l.mySubmissionsLive, AppColors.success, AppColors.successSoft, Icons.check_circle_rounded),
      'rejected' => (l.mySubmissionsRejected, AppColors.danger, AppColors.dangerSoft, Icons.cancel_rounded),
      _ => (l.mySubmissionsPending, const Color(0xFFB45309), const Color(0xFFFEF3C7), Icons.hourglass_top_rounded),
    };
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(builder: (context, constraints) {
            final labelStyle = TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 12);
            final pill = Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 14, color: fg),
                  const SizedBox(width: 4),
                  Text(label, style: labelStyle),
                ],
              ),
            );
            // Pill (padding + icon + gap ~38pt) under the name when the name would have to break words.
            final nameRoom = constraints.maxWidth - textWidth(context, label, DefaultTextStyle.of(context).style.merge(labelStyle)) - 38;
            if (!wordsFit(context, item.stallName, theme.textTheme.titleMedium ?? const TextStyle(), nameRoom)) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(item.stallName, style: theme.textTheme.titleMedium), const SizedBox(height: 6), pill],
              );
            }
            return Row(children: [Expanded(child: Text(item.stallName, style: theme.textTheme.titleMedium)), pill]);
          }),
          const SizedBox(height: 4),
          Text(
            [item.cuisineType, item.cityName, item.address].whereType<String>().join(' • '),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Text(l.mySubmissionsSuggested(Fmt.timeAgo(item.createdAt)),
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          if (item.reviewNotes != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
              child: Text(l.mySubmissionsTeamNote(item.reviewNotes!), style: theme.textTheme.bodySmall),
            ),
          ],
        ],
      ),
    );
  }
}
