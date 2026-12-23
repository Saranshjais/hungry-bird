import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/theme.dart';
import '../l10n/l10n.dart';
import '../state/app_config_provider.dart';
import '../state/auth_provider.dart';
import '../state/preferences_provider.dart';
import '../widgets/common.dart';
import '../widgets/language_picker.dart';
import 'auth/auth_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final prefs = context.watch<PreferencesProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final pushAvailable = context.select<AppConfigProvider, bool>((c) => c.settings.pushAvailable);

    Widget heading(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 8),
          child: Text(text.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 1.1, fontWeight: FontWeight.w800, color: theme.colorScheme.onSurfaceVariant)),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        padding: readableInsets(context, EdgeInsets.only(bottom: 32 + MediaQuery.paddingOf(context).bottom)),
        children: [
          heading(l.settingsAppearance),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LayoutBuilder(builder: (context, constraints) {
              // Drop the segment icons when a third of the width can't hold icon + label, and
              // stack the segments when it can't even hold the label (cover screens, large text).
              final labelStyle = theme.textTheme.labelLarge ?? const TextStyle();
              final widest = [l.settingsThemeSystem, l.settingsThemeLight, l.settingsThemeDark].map((t) => textWidth(context, t, labelStyle)).reduce(math.max);
              final vertical = widest + 34 > constraints.maxWidth / 3;
              final icons = vertical || widest + 18 + 8 + 34 <= constraints.maxWidth / 3;
              return SegmentedButton<ThemeMode>(
                direction: vertical ? Axis.vertical : Axis.horizontal,
                segments: [
                  ButtonSegment(value: ThemeMode.system, icon: icons ? const Icon(Icons.brightness_auto_rounded) : null, label: Text(l.settingsThemeSystem)),
                  ButtonSegment(value: ThemeMode.light, icon: icons ? const Icon(Icons.light_mode_rounded) : null, label: Text(l.settingsThemeLight)),
                  ButtonSegment(value: ThemeMode.dark, icon: icons ? const Icon(Icons.dark_mode_rounded) : null, label: Text(l.settingsThemeDark)),
                ],
                selected: {prefs.themeMode},
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: AppColors.brand,
                  selectedForegroundColor: Colors.white,
                ),
                onSelectionChanged: (s) => prefs.setThemeMode(s.first),
              );
            }),
          ),
          heading(l.languageLabel),
          ListTile(
            leading: const Icon(Icons.translate_rounded, color: AppColors.brand),
            title: Text(prefs.locale == null ? l.languagePhoneDefault : currentLanguageName(context)),
            subtitle: prefs.locale == null ? Text(currentLanguageName(context)) : null,
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showLanguagePicker(context),
          ),
          // Push isn't wired up yet (no Firebase project): a switch that does nothing would mislead,
          // so it only appears once the server can actually send push notifications.
          if (user != null && pushAvailable) ...[
            heading(l.settingsNotifications),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_active_outlined, color: AppColors.brand),
              title: Text(l.settingsPushNotifications),
              subtitle: Text(l.settingsPushNotificationsHint),
              value: user.notificationsEnabled,
              onChanged: (v) async {
                try {
                  await context.read<AuthProvider>().setNotificationsEnabled(v);
                } on ApiException catch (e) {
                  if (context.mounted) showSnack(context, describeError(context.l10n, e), error: true);
                }
              },
            ),
          ],
          heading(l.settingsSearch),
          ListTile(
            leading: const Icon(Icons.history_rounded, color: AppColors.brand),
            title: Text(l.settingsClearRecentSearches),
            enabled: prefs.recentSearches.isNotEmpty,
            onTap: () async {
              await prefs.clearRecentSearches();
              if (context.mounted) showSnack(context, context.l10n.settingsRecentSearchesCleared);
            },
          ),
          if (user != null) ...[
            heading(l.settingsAccount),
            ListTile(
              leading: const Icon(Icons.person_outline_rounded, color: AppColors.brand),
              title: Text(l.settingsEditProfile),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/profile/edit'),
            ),
            ListTile(
              leading: const Icon(Icons.lock_reset_rounded, color: AppColors.brand),
              title: Text(l.settingsChangePassword),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/profile/password'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever_outlined, color: AppColors.danger),
              title: Text(l.settingsDeleteAccount, style: const TextStyle(color: AppColors.danger)),
              subtitle: Text(l.settingsDeleteAccountHint),
              onTap: () => _confirmDelete(context),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final deleted = await showDialog<bool>(context: context, builder: (_) => const _DeleteAccountDialog());
    if (deleted != true || !context.mounted) return;
    showSnack(context, context.l10n.settingsAccountDeleted);
    context.go('/home');
  }
}

/// Confirms account deletion. Deleting is permanent, so the server re-checks the password; a
/// wrong one (or a rate limit) is shown under the field and the dialog stays open.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _confirm = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _confirm.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _ready => _confirm.text.trim().toUpperCase() == 'DELETE' && _password.text.isNotEmpty;

  Future<void> _delete() async {
    if (!_ready || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<AuthProvider>().deleteAccount(currentPassword: _password.text);
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = switch (e.code) {
            ApiErrorCode.invalidPassword => context.l10n.settingsDeleteWrongPassword,
            _ => authErrorMessage(context.l10n, e),
          });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _forgotPassword() {
    final email = context.read<AuthProvider>().user?.email ?? '';
    final router = GoRouter.of(context);
    Navigator.pop(context, false);
    router.push(Uri(path: '/forgot-password', queryParameters: {if (email.isNotEmpty) 'email': email}).toString());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      // Scrolls when the keyboard leaves little room (short phones, large text).
      scrollable: true,
      title: Text(l.settingsDeleteDialogTitle),
      // Phone-sized on tablets: the warning's single-line width would otherwise widen the dialog.
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.settingsDeleteDialogBody),
            const SizedBox(height: 16),
            TextField(
              controller: _confirm,
              enabled: !_busy,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(hintText: l.settingsDeleteDialogConfirmHint),
            ),
            const SizedBox(height: 12),
            PasswordField(
              controller: _password,
              label: l.commonYourPassword,
              enabled: !_busy,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              errorText: _error,
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => _delete(),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(onPressed: _busy ? null : _forgotPassword, child: Text(l.commonForgotPassword)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context, false), child: Text(l.commonCancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: _ready && !_busy ? _delete : null,
          child: _busy
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : Text(l.commonDelete),
        ),
      ],
    );
  }
}
