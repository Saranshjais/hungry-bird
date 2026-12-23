import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../l10n/l10n.dart';
import '../state/preferences_provider.dart';

/// Name of the language the app is showing right now, e.g. "हिंदी".
String currentLanguageName(BuildContext context) {
  final code = Localizations.localeOf(context).languageCode;
  return kLanguageNames[code] ?? code;
}

/// Bottom sheet: the phone's language, then every language the app has.
Future<void> showLanguagePicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final prefs = sheetContext.watch<PreferencesProvider>();
      final l = sheetContext.l10n;
      final selected = prefs.locale?.languageCode;

      Widget option({required String? code, required String title, String? subtitle}) {
        final active = selected == code;
        return ListTile(
          title: Text(title, style: TextStyle(fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
          subtitle: subtitle == null ? null : Text(subtitle),
          trailing: active ? const Icon(Icons.check_circle_rounded, color: AppColors.brand) : null,
          onTap: () {
            prefs.setLocale(code == null ? null : Locale(code));
            Navigator.pop(sheetContext);
          },
        );
      }

      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(l.languageChoose, style: Theme.of(sheetContext).textTheme.titleLarge),
              ),
              option(code: null, title: l.languagePhoneDefault),
              for (final entry in kLanguageNames.entries) option(code: entry.key, title: entry.value),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

/// Compact "🌐 हिंदी" button for screens shown before Settings is reachable (onboarding).
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key, this.style});

  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final name = currentLanguageName(context);
    return Semantics(
      button: true,
      label: '${context.l10n.languageLabel}: $name',
      excludeSemantics: true,
      child: TextButton.icon(
        style: style,
        onPressed: () => showLanguagePicker(context),
        icon: const Icon(Icons.translate_rounded, size: 18),
        label: Text(name),
      ),
    );
  }
}
