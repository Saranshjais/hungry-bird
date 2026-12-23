import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/formatters.dart';
import '../../l10n/l10n.dart';
import '../../models/review.dart';
import '../../services/street_zaika_api.dart';
import '../../widgets/common.dart';

class MyReviewsScreen extends StatefulWidget {
  const MyReviewsScreen({super.key});

  @override
  State<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends State<MyReviewsScreen> {
  List<MyReview>? _items;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final items = await context.read<StreetZaikaApi>().myReviews();
      if (mounted) setState(() => _items = items);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: Text(l.myReviewsTitle)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _error != null && items == null
            ? ListView(children: [ErrorState(message: describeError(l, _error!), onRetry: _load)])
            : items == null
                ? const Center(child: CircularProgressIndicator())
                : items.isEmpty
                    ? ListView(children: [
                        EmptyState(
                          icon: Icons.rate_review_outlined,
                          title: l.myReviewsEmptyTitle,
                          message: l.myReviewsEmptyMessage,
                          actionLabel: l.myReviewsFindStall,
                          onAction: () => context.go('/explore'),
                        ),
                      ])
                    : ListView.separated(
                        padding: readableInsets(context, EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.paddingOf(context).bottom)),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final r = items[i];
                          return SurfaceCard(
                            onTap: r.vendorId == null ? null : () => context.push('/vendor/${r.vendorId}'),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                r.vendorLocked
                                    ? LockedImage(url: r.vendorImageUrl, width: 60, height: 60, radius: 12, lockSize: 16)
                                    : AppNetworkImage(url: r.vendorImageUrl, width: 60, height: 60, radius: 12),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(r.vendorName, style: theme.textTheme.titleSmall),
                                      const SizedBox(height: 2),
                                      Row(children: [
                                        StarRow(rating: r.rating, size: 14),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(Fmt.timeAgo(r.createdAt),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                                        ),
                                      ]),
                                      if (r.text != null) ...[
                                        const SizedBox(height: 6),
                                        Text(r.text!, maxLines: 3, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
