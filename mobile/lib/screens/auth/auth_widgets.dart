import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/api_client.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

// Validators run without a BuildContext (`validator: validateEmail`), so they use [currentL10n].
String? validateEmail(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return currentL10n.authEnterEmail;
  if (!_emailPattern.hasMatch(v)) return currentL10n.authInvalidEmail;
  return null;
}

/// The server's password rule (register, reset, change): 8+ characters with a letter and a digit.
List<(String, bool Function(String))> passwordRules(AppLocalizations l) => [
      (l.passwordRuleLength, _longEnough),
      (l.passwordRuleLetter, _hasLetter),
      (l.passwordRuleDigit, _hasDigit),
    ];

bool _longEnough(String v) => v.length >= 8;
bool _hasLetter(String v) => RegExp(r'[A-Za-z]').hasMatch(v);
bool _hasDigit(String v) => RegExp(r'\d').hasMatch(v);

String? validateNewPassword(String? value) {
  final v = value ?? '';
  if (!_longEnough(v)) return currentL10n.passwordTooShort;
  if (!_hasLetter(v) || !_hasDigit(v)) return currentL10n.passwordNeedsLetterAndDigit;
  return null;
}

/// Markers for [slotSpans]: pass them to a translated message in place of the parts that are
/// styled differently (a bold email address, a tappable link).
const kSlot1 = '\u0001';
const kSlot2 = '\u0002';

/// Splits a translated sentence that was filled with [kSlot1]/[kSlot2] into spans, putting
/// [slots] in their places, so each language keeps its own word order.
List<InlineSpan> slotSpans(String text, List<InlineSpan> slots) {
  final spans = <InlineSpan>[];
  var start = 0;
  for (var i = 0; i < text.length; i++) {
    final slot = text.codeUnitAt(i) - 1;
    if (slot < 0 || slot >= slots.length) continue;
    if (i > start) spans.add(TextSpan(text: text.substring(start, i)));
    spans.add(slots[slot]);
    start = i + 1;
  }
  if (start < text.length) spans.add(TextSpan(text: text.substring(start)));
  return spans;
}

/// A clear message for the auth/email-code error codes, in the current language; falls back to
/// the server's text. [sending]: the request asked for a new email code.
String authErrorMessage(AppLocalizations l, ApiException e, {bool sending = false}) {
  if (sending && e.code == ApiErrorCode.rateLimited) return l.errorWaitBeforeResend(waitText(l, e.retryAfter));
  return describeError(l, e);
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.autofillHints,
    this.textInputAction,
    this.onSubmitted,
    this.onChanged,
    this.errorText,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String>? validator;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  /// A server-side error shown under the field (e.g. "Your current password isn't right.").
  final String? errorText;
  final bool enabled;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscure,
      autofillHints: widget.autofillHints,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onSubmitted,
      onChanged: widget.onChanged,
      validator: widget.validator,
      enabled: widget.enabled,
      decoration: InputDecoration(
        labelText: widget.label,
        errorText: widget.errorText,
        errorMaxLines: 3,
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        suffixIcon: IconButton(
          tooltip: _obscure ? context.l10n.passwordShow : context.l10n.passwordHide,
          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }
}

/// Live checklist of [passwordRules] under a new-password field.
class PasswordRulesHint extends StatelessWidget {
  const PasswordRulesHint({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rules = passwordRules(context.l10n);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final value = controller.text;
        return Padding(
          padding: const EdgeInsets.only(top: 8, left: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (label, rule) in rules)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Icon(
                        rule(value) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                        size: 16,
                        color: rule(value) ? AppColors.success : theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          label,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: rule(value) ? AppColors.success : theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Keeps digits only (so a pasted "Your code: 123 456" becomes 123456), at most six.
class _OtpFormatter extends TextInputFormatter {
  const _OtpFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final text = digits.length > 6 ? digits.substring(0, 6) : digits;
    if (text == newValue.text) return newValue;
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

/// One field for the 6-digit email code: SMS/email autofill, paste (system menu or the
/// paste button) and auto-submit once six digits are in.
class OtpCodeField extends StatelessWidget {
  const OtpCodeField({super.key, required this.controller, this.onCompleted, this.enabled = true});

  final TextEditingController controller;
  final ValueChanged<String>? onCompleted;
  final bool enabled;

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final digits = (data?.text ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.length < 6) return;
    final code = digits.substring(0, 6);
    controller.value = TextEditingValue(text: code, selection: TextSelection.collapsed(offset: code.length));
    onCompleted?.call(code);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: const [_OtpFormatter()],
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 8),
      onChanged: (value) {
        if (value.length == 6) onCompleted?.call(value);
      },
      onSubmitted: onCompleted,
      decoration: InputDecoration(
        labelText: l.authCodeLabel,
        prefixIcon: const Icon(Icons.pin_outlined),
        suffixIcon: IconButton(
          tooltip: l.authPasteCode,
          icon: const Icon(Icons.content_paste_rounded),
          onPressed: enabled ? _paste : null,
        ),
      ),
    );
  }
}

/// Counts down the wait before another code may be requested.
class ResendCooldown extends ChangeNotifier {
  static const defaultSeconds = 60;

  Timer? _timer;
  int _seconds = 0;

  int get seconds => _seconds;

  void start(int seconds) {
    _timer?.cancel();
    _seconds = seconds;
    notifyListeners();
    if (seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _seconds--;
      if (_seconds <= 0) {
        _seconds = 0;
        timer.cancel();
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class ResendCodeButton extends StatelessWidget {
  const ResendCodeButton({super.key, required this.cooldown, required this.sending, required this.onPressed});

  final ResendCooldown cooldown;
  final bool sending;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cooldown,
      builder: (context, _) {
        final l = context.l10n;
        final wait = cooldown.seconds;
        final label = sending
            ? l.authSending
            : wait > 0
                ? l.authResendCodeIn('${wait ~/ 60}:${(wait % 60).toString().padLeft(2, '0')}')
                : l.authResendCode;
        return TextButton.icon(
          onPressed: sending || wait > 0 ? null : onPressed,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(label),
        );
      },
    );
  }
}

/// Round brand-tinted icon at the top of the auth flows.
class AuthIconBadge extends StatelessWidget {
  const AuthIconBadge({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 64,
        height: 64,
        decoration: const BoxDecoration(color: AppColors.brandSoft, shape: BoxShape.circle),
        child: Icon(icon, size: 30, color: AppColors.brand),
      ),
    );
  }
}

class FormErrorBanner extends StatelessWidget {
  const FormErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.dangerSoft, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(message, style: const TextStyle(color: Color(0xFF991B1B), fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }
}

/// Neutral counterpart of [FormErrorBanner] ("We sent a new code…").
class FormInfoBanner extends StatelessWidget {
  const FormInfoBanner({super.key, required this.message, this.icon = Icons.mark_email_read_outlined});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.successSoft, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Icon(icon, color: AppColors.success, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(message, style: const TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }
}
