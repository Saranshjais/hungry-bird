import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import '../../services/street_zaika_api.dart';
import '../../widgets/common.dart';

/// Lets people flag wrong listings or abusive reviews for the moderators.
Future<void> showReportSheet(BuildContext context, {required String targetType, required int targetId, required String title}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (_) => _ReportSheet(targetType: targetType, targetId: targetId, title: title),
  );
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.targetType, required this.targetId, required this.title});

  final String targetType;
  final int targetId;
  final String title;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  String? _reason;
  final _details = TextEditingController();
  bool _sending = false;

  /// Each reason as sent to the moderators (English) and as shown in the app's language.
  List<(String, String)> _reasons(AppLocalizations l) => widget.targetType == 'review'
      ? [
          ('Spam or advertising', l.vendorSheetReasonSpam),
          ('Offensive or abusive', l.vendorSheetReasonOffensive),
          ('Fake review', l.vendorSheetReasonFakeReview),
          ('Not about this stall', l.vendorSheetReasonNotAboutStall),
          ('Other', l.vendorSheetReasonOther),
        ]
      : [
          ('Permanently closed', l.vendorSheetReasonClosed),
          ('Wrong location on map', l.vendorSheetReasonWrongLocation),
          ('Wrong details (hours, price, menu)', l.vendorSheetReasonWrongDetails),
          ('Duplicate listing', l.vendorSheetReasonDuplicate),
          ('Inappropriate content', l.vendorSheetReasonInappropriate),
          ('Other', l.vendorSheetReasonOther),
        ];

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_reason == null) return;
    setState(() => _sending = true);
    try {
      final message = await context.read<StreetZaikaApi>().report(
            targetType: widget.targetType,
            targetId: widget.targetId,
            reason: _reason!,
            details: _details.text.trim(),
          );
      if (!mounted) return;
      final l = context.l10n;
      Navigator.of(context).pop();
      // The server thanks in English; other languages say the same in their own words.
      showSnack(context, l.localeName == 'en' ? message : l.vendorSheetReportThanks);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, describeError(context.l10n, e), error: true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(widget.title, style: theme.textTheme.titleLarge),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(l.vendorSheetModeratorsNote,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ),
              const SizedBox(height: 8),
              RadioGroup<String>(
                groupValue: _reason,
                onChanged: (v) => setState(() => _reason = v),
                child: Column(
                  children: [
                    for (final (value, label) in _reasons(l))
                      RadioListTile<String>(
                        value: value,
                        title: Text(label),
                        activeColor: AppColors.brand,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: TextField(
                  controller: _details,
                  maxLines: 3,
                  maxLength: 500,
                  decoration: InputDecoration(hintText: l.vendorSheetDetailsHint),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: FilledButton(
                  onPressed: _reason == null || _sending ? null : _send,
                  child: _sending
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : Text(l.vendorSheetSend),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
