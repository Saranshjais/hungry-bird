import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/links.dart';
import '../../core/theme.dart';
import '../../state/app_config_provider.dart';
import '../../state/auth_provider.dart';
import '../../widgets/common.dart';
import 'auth_widgets.dart';
import '../../l10n/l10n.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = () => Links.open(context, '${context.read<AppConfigProvider>().websiteUrl}/terms', inApp: true);
  late final TapGestureRecognizer _privacyTap = TapGestureRecognizer()
    ..onTap = () => Links.open(context, '${context.read<AppConfigProvider>().websiteUrl}/privacy', inApp: true);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final sent = await context.read<AuthProvider>().register(_name.text, _email.text, _password.text);
      if (!mounted) return;
      showSnack(context, context.l10n.registerWelcome(_name.text.trim().split(' ').first));
      // Verifying is optional for browsing; the screen offers "I'll do this later".
      context.pushReplacement(Uri(path: '/verify-email', queryParameters: {if (sent) 'sent': '1'}).toString());
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    const link = TextStyle(color: AppColors.brand, fontWeight: FontWeight.w700);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: readableInsets(context, const EdgeInsets.fromLTRB(24, 0, 24, 24), maxWidth: 480),
          child: Form(
            key: _form,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.registerTitle, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 6),
                  Text(
                    l.registerSubtitle,
                    style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.name],
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: l.authFullNameLabel, prefixIcon: const Icon(Icons.person_outline_rounded)),
                    validator: (v) => (v == null || v.trim().length < 2) ? l.authEnterName : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: l.authEmailLabel, prefixIcon: const Icon(Icons.alternate_email_rounded)),
                    validator: validateEmail,
                  ),
                  const SizedBox(height: 14),
                  PasswordField(
                    controller: _password,
                    label: l.authPasswordLabel,
                    autofillHints: const [AutofillHints.newPassword],
                    textInputAction: TextInputAction.next,
                    validator: validateNewPassword,
                  ),
                  PasswordRulesHint(controller: _password),
                  const SizedBox(height: 14),
                  PasswordField(
                    controller: _confirm,
                    label: l.authConfirmPassword,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    validator: (v) => v != _password.text ? l.authPasswordsDontMatch : null,
                  ),
                  if (_error != null) FormErrorBanner(message: _error!),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                        : Text(l.authCreateAccount),
                  ),
                  const SizedBox(height: 14),
                  Text.rich(
                    TextSpan(
                      children: slotSpans(l.registerLegal(kSlot1, kSlot2), [
                        TextSpan(text: l.registerTerms, style: link, recognizer: _termsTap),
                        TextSpan(text: l.registerPrivacy, style: link, recognizer: _privacyTap),
                      ]),
                    ),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(l.registerHaveAccount, style: theme.textTheme.bodyMedium),
                      TextButton(onPressed: () => context.pushReplacement('/login'), child: Text(l.commonLogIn)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
