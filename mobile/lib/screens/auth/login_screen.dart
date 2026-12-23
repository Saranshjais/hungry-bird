import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/theme.dart';
import '../../state/auth_provider.dart';
import '../../widgets/common.dart';
import 'auth_widgets.dart';
import '../../l10n/l10n.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.reason, this.email});

  final String? reason;

  /// Pre-filled email (e.g. right after a password reset).
  final String? email;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email ?? '');
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _info;

  String _subtitle(AppLocalizations l) => switch (widget.reason) {
        'review' => l.loginSubtitleReview,
        'saved' => l.loginSubtitleSaved,
        'submit' => l.loginSubtitleSubmit,
        'premium' => l.loginSubtitlePremium,
        _ => l.loginSubtitle,
      };

  Future<void> _forgotPassword() async {
    final typed = _email.text.trim();
    final email = await context.push<String>(
      Uri(path: '/forgot-password', queryParameters: {if (validateEmail(typed) == null) 'email': typed}).toString(),
    );
    if (email == null || !mounted) return;
    _email.text = email;
    _password.clear();
    setState(() {
      _error = null;
      _info = context.l10n.loginPasswordUpdated;
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      final auth = context.read<AuthProvider>();
      await auth.login(_email.text, _password.text);
      if (!mounted) return;
      final first = auth.user?.name.split(' ').first;
      showSnack(context, first == null ? context.l10n.loginWelcomeBackFoodie : context.l10n.loginWelcomeBack(first));
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go('/profile');
      }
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
                  Image.asset('assets/images/logo.png', height: 64, alignment: Alignment.centerLeft),
                  const SizedBox(height: 20),
                  Text(l.loginTitle, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 6),
                  Text(_subtitle(l), style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 28),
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
                    autofillHints: const [AutofillHints.password],
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    validator: (v) => (v == null || v.isEmpty) ? l.loginEnterPassword : null,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(onPressed: _busy ? null : _forgotPassword, child: Text(l.commonForgotPassword)),
                  ),
                  if (_error != null) FormErrorBanner(message: _error!),
                  if (_info != null && _error == null) FormInfoBanner(message: _info!, icon: Icons.lock_reset_rounded),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                        : Text(l.commonLogIn),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(l.loginNewHere, style: theme.textTheme.bodyMedium),
                      TextButton(
                        onPressed: () => context.pushReplacement('/register'),
                        child: Text(l.authCreateAccount),
                      ),
                    ],
                  ),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: AppColors.muted),
                    onPressed: () => context.push('/help'),
                    child: Text(l.helpTitle),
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
