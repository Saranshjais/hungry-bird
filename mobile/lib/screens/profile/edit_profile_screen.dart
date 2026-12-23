import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../state/auth_provider.dart';
import '../../widgets/common.dart';
import '../auth/auth_widgets.dart';
import '../../l10n/l10n.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, this.fromVerify = false});

  /// Opened from "Wrong email? Change it": pop `true` after an email change instead of
  /// opening another verify screen.
  final bool fromVerify;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  final _password = TextEditingController();
  late final String _originalEmail;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _originalEmail = user?.email ?? '';
    _name = TextEditingController(text: user?.name ?? '');
    _email = TextEditingController(text: _originalEmail);
    _phone = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _emailChanged => _email.text.trim().toLowerCase() != _originalEmail.toLowerCase();

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final needsVerification = await context.read<AuthProvider>().updateProfile(
            name: _name.text,
            email: _email.text,
            phone: _phone.text,
            currentPassword: _emailChanged ? _password.text : null,
          );
      if (!mounted) return;
      if (!needsVerification) {
        showSnack(context, context.l10n.profileUpdated);
        context.pop();
      } else if (widget.fromVerify) {
        context.pop(true);
      } else {
        showSnack(context, context.l10n.profileUpdatedVerify);
        context.pushReplacement('/verify-email?sent=1');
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
      appBar: AppBar(title: Text(l.settingsEditProfile)),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: readableInsets(context, const EdgeInsets.all(20)),
            children: [
              Center(child: Avatar(name: _name.text.isEmpty ? '?' : _name.text, size: 84)),
              const SizedBox(height: 24),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.authFullNameLabel, prefixIcon: const Icon(Icons.person_outline_rounded)),
                validator: (v) => (v == null || v.trim().length < 2) ? l.authEnterName : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofocus: widget.fromVerify,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.authEmailLabel, prefixIcon: const Icon(Icons.alternate_email_rounded)),
                validator: validateEmail,
              ),
              if (_emailChanged) ...[
                const SizedBox(height: 14),
                PasswordField(
                  controller: _password,
                  label: l.passwordCurrent,
                  autofillHints: const [AutofillHints.password],
                  validator: (v) => (v == null || v.isEmpty) ? l.profileEnterPasswordForEmail : null,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 4),
                  child: Text(
                    l.profileEmailCodeNote,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: l.profilePhoneLabel, prefixIcon: const Icon(Icons.phone_outlined)),
                validator: (v) {
                  final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                  if (digits.isNotEmpty && (digits.length < 10 || digits.length > 13)) return l.profileInvalidPhone;
                  return null;
                },
              ),
              if (_error != null) FormErrorBanner(message: _error!),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: _busy
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : Text(l.profileSaveChanges),
              ),
              if (!widget.fromVerify) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.push('/profile/password'),
                  icon: const Icon(Icons.lock_reset_rounded),
                  label: Text(l.settingsChangePassword),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
