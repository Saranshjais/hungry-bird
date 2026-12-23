import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/links.dart';
import '../core/theme.dart';
import '../l10n/l10n.dart';
import '../models/app_content.dart';
import '../services/street_zaika_api.dart';
import '../state/app_config_provider.dart';
import '../state/auth_provider.dart';
import '../state/premium_provider.dart';
import '../widgets/common.dart';
import 'auth/auth_widgets.dart';

/// FAQ answers that match the live settings: guest reviews and Premium are admin switches, and
/// the iOS app never talks about buying Premium (App Store rule 3.1.1).
List<(String, String)> _faqs(AppLocalizations l, AppSettings settings, {required bool sellsPremium}) => [
      (l.helpFaqFindQ, l.helpFaqFindA),
      (l.helpFaqGemQ, l.helpFaqGemA),
      if (settings.premium.enabled)
        sellsPremium ? (l.helpFaqPremiumQ, l.helpFaqPremiumA) : (l.helpFaqPremiumLabelQ, l.helpFaqPremiumLabelA),
      (l.helpFaqSuggestQ, l.helpFaqSuggestA),
      (l.helpFaqWrongQ, l.helpFaqWrongA),
      (l.helpFaqAccountQ, settings.allowGuestReviews ? l.helpFaqAccountGuestA : l.helpFaqAccountA),
      (l.helpFaqVerifyQ, settings.premium.enabled && sellsPremium ? l.helpFaqVerifyPremiumA : l.helpFaqVerifyA),
      (l.helpFaqForgotQ, l.helpFaqForgotA),
    ];

/// Contact topics. The English name is sent as the message subject (the support inbox and admin
/// panel are in English); the label is shown in the app's language.
const _topics = ['General question', 'Account & login', 'Wrong stall information', 'Partnership', 'Bug report', 'Other'];

String _topicLabel(AppLocalizations l, String topic) => switch (topic) {
      'Account & login' => l.helpTopicAccount,
      'Wrong stall information' => l.helpTopicWrongInfo,
      'Partnership' => l.helpTopicPartnership,
      'Bug report' => l.helpTopicBug,
      'Other' => l.helpTopicOther,
      _ => l.helpTopicGeneral,
    };

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  final _message = TextEditingController();
  String _topic = _topics.first;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _name = TextEditingController(text: user?.name ?? '');
    _email = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);
    try {
      final reply = await context.read<StreetZaikaApi>().sendContactMessage(
            name: _name.text.trim(),
            email: _email.text.trim(),
            subject: _topic,
            message: _message.text.trim(),
          );
      if (!mounted) return;
      _message.clear();
      // The server's thank-you sentence is English; other languages get the app's own.
      final l = context.l10n;
      showSnack(context, l.localeName == 'en' ? reply : l.helpMessageSent);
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
    final settings = context.watch<AppConfigProvider>().settings;
    final supportEmail = settings.supportEmail;
    final supportPhone = settings.supportPhone;
    final faqs = _faqs(l, settings, sellsPremium: PremiumProvider.storeAllowed);
    return Scaffold(
      appBar: AppBar(title: Text(l.helpTitle)),
      body: ListView(
        padding: readableInsets(context, EdgeInsets.fromLTRB(16, 8, 16, 32 + MediaQuery.paddingOf(context).bottom)),
        children: [
          Text(l.helpFaqTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (q, a) in faqs)
                  ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    iconColor: AppColors.brand,
                    title: Text(q, style: theme.textTheme.titleSmall),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    expandedAlignment: Alignment.topLeft,
                    children: [Text(a, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5))],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text(l.helpContactTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(l.helpReplyTime, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 14),
          Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l.helpYourName),
                  validator: (v) => (v == null || v.trim().isEmpty) ? l.authEnterName : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: l.authEmailLabel),
                  validator: validateEmail,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _topic,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.helpTopicLabel),
                  items: [for (final t in _topics) DropdownMenuItem(value: t, child: Text(_topicLabel(l, t), overflow: TextOverflow.ellipsis))],
                  onChanged: (v) => setState(() => _topic = v ?? _topic),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _message,
                  maxLines: 5,
                  maxLength: 2000,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: l.helpMessageLabel, alignLabelWithHint: true),
                  validator: (v) => (v == null || v.trim().length < 10) ? l.helpMessageTooShort : null,
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _sending ? null : _send,
                  icon: _sending
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : const Icon(Icons.send_rounded),
                  label: Text(l.helpSend),
                ),
                if (supportEmail.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    // The subject stays English: it is read by the support team, not shown in the app.
                    onPressed: () => Links.email(context, supportEmail, subject: 'Street Zaika app support'),
                    icon: const Icon(Icons.mail_outline_rounded),
                    label: Text(l.helpOrEmail(supportEmail)),
                  ),
                ],
                if (supportPhone.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => Links.call(context, supportPhone),
                    icon: const Icon(Icons.call_outlined),
                    label: Text(l.helpOrCall(supportPhone)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
