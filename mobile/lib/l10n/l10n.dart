// Translations. Import this file (not app_localizations.dart) and use `context.l10n.someKey`.
// Strings live in lib/l10n/app_<code>.arb; see docs/TRANSLATIONS.md for adding text or a language.
import 'package:flutter/widgets.dart';

import '../core/api_client.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

AppLocalizations? _current;

/// The strings of the language on screen, for code without a BuildContext (models, providers,
/// formatters). Widgets use `context.l10n`. English until the app has built once (unit tests).
AppLocalizations get currentL10n => _current ?? lookupAppLocalizations(const Locale('en'));

/// Called by the app whenever its language is (re)resolved.
void bindL10n(AppLocalizations strings) => _current = strings;

/// Each supported language, named in its own script so people can always find theirs.
const Map<String, String> kLanguageNames = {
  'en': 'English',
  'hi': 'हिंदी',
};

/// "30 seconds", "2 minutes", "a minute" — for rate-limit messages.
String waitText(AppLocalizations l, int? seconds) {
  if (seconds == null || seconds <= 0) return l.errorWaitAMinute;
  if (seconds < 90) return l.errorWaitSeconds(seconds);
  return l.errorWaitMinutes((seconds / 60).ceil());
}

/// Error codes the app has always worded itself (in every language). For other codes English keeps
/// showing the server's own sentence, which is often more specific ("Please wait 42 seconds").
const _appWorded = {
  ApiErrorCode.rateLimited,
  ApiErrorCode.invalidCode,
  ApiErrorCode.codeExpired,
  ApiErrorCode.tooManyAttempts,
  ApiErrorCode.weakPassword,
  ApiErrorCode.emailNotConfigured,
  ApiErrorCode.emailSendFailed,
  ApiErrorCode.emailNotVerified,
  ApiErrorCode.emailInUse,
  ApiErrorCode.invalidCredentials,
  ApiErrorCode.invalidPassword,
  ApiErrorCode.accountSuspended,
  ApiErrorCode.alreadyVerified,
};

/// A sentence for any API failure, in the current language. Known error codes, connection problems
/// and server failures are translated; anything else shows the server's own (English) sentence.
String describeError(AppLocalizations l, ApiException e) {
  if (e.isCancelled) return l.errorUploadCancelled;
  final english = l.localeName == 'en';
  final translated = _codeText(l, e);
  if (translated != null && (!english || _appWorded.contains(e.code))) return translated;
  if (e.statusCode == null && e.code == null) return e.isTimeout ? l.errorTimeout : l.errorNetwork;
  if (!english && (e.statusCode ?? 0) >= 500) return l.errorServer;
  if (e.message.isNotEmpty) return e.message;
  return translated ?? l.errorServer;
}

String? _codeText(AppLocalizations l, ApiException e) {
  switch (e.code) {
    case ApiErrorCode.rateLimited:
      return l.errorRateLimited(waitText(l, e.retryAfter));
    case ApiErrorCode.invalidCode:
      final left = e.attemptsLeft;
      return left == null ? l.errorInvalidCode : (left > 0 ? l.errorInvalidCodeTriesLeft(left) : l.errorTooManyAttempts);
    case ApiErrorCode.codeExpired:
      return l.errorCodeExpired;
    case ApiErrorCode.tooManyAttempts:
      return l.errorTooManyAttempts;
    case ApiErrorCode.weakPassword:
      return l.errorWeakPassword;
    case ApiErrorCode.emailNotConfigured:
      return l.errorEmailNotConfigured;
    case ApiErrorCode.emailSendFailed:
      return l.errorEmailSendFailed;
    case ApiErrorCode.emailNotVerified:
      return l.errorEmailNotVerified;
    case ApiErrorCode.emailInUse:
      return l.errorEmailInUse;
    case ApiErrorCode.invalidCredentials:
      return l.errorInvalidCredentials;
    case ApiErrorCode.invalidPassword:
      return l.errorInvalidPassword;
    case ApiErrorCode.accountSuspended:
      return l.errorAccountSuspended;
    case ApiErrorCode.alreadyVerified:
      return l.errorAlreadyVerified;
    case ApiErrorCode.paymentsNotConfigured:
      return l.errorPaymentsNotConfigured;
    case ApiErrorCode.paymentProviderError:
      return l.errorPaymentProviderError;
    case ApiErrorCode.premiumDisabled:
      return l.errorPremiumDisabled;
    case ApiErrorCode.premiumRequired:
      return l.errorPremiumRequired;
    case ApiErrorCode.paymentVerificationFailed:
      return l.errorPaymentVerificationFailed;
    case ApiErrorCode.unsupportedMedia:
      return l.errorUnsupportedMedia;
    case ApiErrorCode.mediaLimit:
      return l.errorMediaLimit;
    case ApiErrorCode.videoTooLong:
      return l.errorVideoTooLong;
    case ApiErrorCode.fileTooLarge:
      return l.errorFileTooLarge;
    case ApiErrorCode.mediaNotConfigured:
      return l.errorMediaNotConfigured;
    case ApiErrorCode.mediaUploadFailed:
      return l.errorMediaUploadFailed;
    case ApiErrorCode.unauthorized:
      return l.errorUnauthorized;
    case ApiErrorCode.notFound:
      return l.errorNotFound;
    case ApiErrorCode.validation:
    case ApiErrorCode.unknown:
    case null:
      return null;
  }
}
