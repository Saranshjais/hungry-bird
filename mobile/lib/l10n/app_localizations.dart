import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi')
  ];

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authFullNameLabel;

  /// No description provided for @authEnterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get authEnterName;

  /// No description provided for @authEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get authEnterEmail;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get authInvalidEmail;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authPasswordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get authPasswordsDontMatch;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from the email.'**
  String get authEnterCode;

  /// No description provided for @authCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'Codes work for 10 minutes. Can\'t find the email? Check your spam folder.'**
  String get authCodeHelp;

  /// No description provided for @authCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get authCodeLabel;

  /// No description provided for @authPasteCode.
  ///
  /// In en, this message translates to:
  /// **'Paste code'**
  String get authPasteCode;

  /// No description provided for @authSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get authSending;

  /// No description provided for @authResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResendCode;

  /// No description provided for @authResendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String authResendCodeIn(String time);

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordHide;

  /// No description provided for @passwordRuleLength.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordRuleLength;

  /// No description provided for @passwordRuleLetter.
  ///
  /// In en, this message translates to:
  /// **'At least one letter'**
  String get passwordRuleLetter;

  /// No description provided for @passwordRuleDigit.
  ///
  /// In en, this message translates to:
  /// **'At least one digit'**
  String get passwordRuleDigit;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @passwordNeedsLetterAndDigit.
  ///
  /// In en, this message translates to:
  /// **'Use at least one letter and one digit'**
  String get passwordNeedsLetterAndDigit;

  /// No description provided for @passwordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get passwordCurrent;

  /// No description provided for @passwordEnterCurrent.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get passwordEnterCurrent;

  /// No description provided for @passwordNew.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get passwordNew;

  /// No description provided for @passwordConfirmNew.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get passwordConfirmNew;

  /// No description provided for @passwordUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get passwordUpdate;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Your other devices have been logged out.'**
  String get passwordChanged;

  /// No description provided for @passwordForgotCurrent.
  ///
  /// In en, this message translates to:
  /// **'Forgot your current password?'**
  String get passwordForgotCurrent;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back! Log in to continue your food trail.'**
  String get loginSubtitle;

  /// No description provided for @loginSubtitleReview.
  ///
  /// In en, this message translates to:
  /// **'Log in to post and manage your reviews.'**
  String get loginSubtitleReview;

  /// No description provided for @loginSubtitleSaved.
  ///
  /// In en, this message translates to:
  /// **'Log in to keep your saved stalls on every device.'**
  String get loginSubtitleSaved;

  /// No description provided for @loginSubtitleSubmit.
  ///
  /// In en, this message translates to:
  /// **'Log in to track the stalls you suggest.'**
  String get loginSubtitleSubmit;

  /// No description provided for @loginSubtitlePremium.
  ///
  /// In en, this message translates to:
  /// **'Log in to use Street Zaika Premium on this device.'**
  String get loginSubtitlePremium;

  /// No description provided for @loginEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginEnterPassword;

  /// No description provided for @loginPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Log in with your new password.'**
  String get loginPasswordUpdated;

  /// No description provided for @loginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}!'**
  String loginWelcomeBack(String name);

  /// No description provided for @loginWelcomeBackFoodie.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, foodie!'**
  String get loginWelcomeBackFoodie;

  /// No description provided for @loginNewHere.
  ///
  /// In en, this message translates to:
  /// **'New to Street Zaika?'**
  String get loginNewHere;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save stalls, write reviews and track the gems you suggest.'**
  String get registerSubtitle;

  /// No description provided for @registerWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Street Zaika, {name}!'**
  String registerWelcome(String name);

  /// {terms} is registerTerms and {privacy} is registerPrivacy, shown as links.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to our {terms} and {privacy}.'**
  String registerLegal(String terms, String privacy);

  /// No description provided for @registerTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get registerTerms;

  /// No description provided for @registerPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get registerPrivacy;

  /// No description provided for @registerHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get registerHaveAccount;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotTitle;

  /// No description provided for @forgotBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the email on your account and we\'ll send you a 6-digit code to set a new password.'**
  String get forgotBody;

  /// No description provided for @forgotSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get forgotSendCode;

  /// No description provided for @forgotHaveCode.
  ///
  /// In en, this message translates to:
  /// **'I already have a code'**
  String get forgotHaveCode;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get resetTitle;

  /// No description provided for @resetEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to {email} and choose a new password.'**
  String resetEnterCode(String email);

  /// No description provided for @resetCodeResent.
  ///
  /// In en, this message translates to:
  /// **'If {email} has a Street Zaika account, a new code is on its way.'**
  String resetCodeResent(String email);

  /// No description provided for @resetDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get resetDoneTitle;

  /// No description provided for @resetDoneBody.
  ///
  /// In en, this message translates to:
  /// **'For your security we\'ve logged your account out on every device. Log in again with your new password.'**
  String get resetDoneBody;

  /// No description provided for @resetBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get resetBackToLogin;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyTitle;

  /// No description provided for @verifyEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to {email}.'**
  String verifyEnterCode(String email);

  /// No description provided for @verifyNewCodeSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a new code to {email}.'**
  String verifyNewCodeSent(String email);

  /// No description provided for @verifyNewCodeSentNoEmail.
  ///
  /// In en, this message translates to:
  /// **'We sent a new code to your email.'**
  String get verifyNewCodeSentNoEmail;

  /// No description provided for @verifyCodeSentToNewAddress.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to your new address.'**
  String get verifyCodeSentToNewAddress;

  /// No description provided for @verifyVerified.
  ///
  /// In en, this message translates to:
  /// **'Email verified. Thanks!'**
  String get verifyVerified;

  /// No description provided for @verifyLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to verify your email'**
  String get verifyLoginTitle;

  /// No description provided for @verifyLoginMessage.
  ///
  /// In en, this message translates to:
  /// **'Verification codes are linked to your Street Zaika account.'**
  String get verifyLoginMessage;

  /// No description provided for @verifyAlreadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your email is verified'**
  String get verifyAlreadyTitle;

  /// No description provided for @verifyDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get verifyDone;

  /// No description provided for @verifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get verifyButton;

  /// No description provided for @verifyChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Wrong email? Change it'**
  String get verifyChangeEmail;

  /// No description provided for @verifyLater.
  ///
  /// In en, this message translates to:
  /// **'I\'ll do this later'**
  String get verifyLater;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileYourActivity.
  ///
  /// In en, this message translates to:
  /// **'Your activity'**
  String get profileYourActivity;

  /// No description provided for @profileSuggestStallHint.
  ///
  /// In en, this message translates to:
  /// **'Add a hidden gem to the map'**
  String get profileSuggestStallHint;

  /// No description provided for @profileSavedStalls.
  ///
  /// In en, this message translates to:
  /// **'Saved stalls'**
  String get profileSavedStalls;

  /// No description provided for @profilePreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profilePreferences;

  /// No description provided for @profileCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get profileCity;

  /// No description provided for @profileSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get profileSupport;

  /// No description provided for @profileShareApp.
  ///
  /// In en, this message translates to:
  /// **'Share Street Zaika'**
  String get profileShareApp;

  /// No description provided for @profileShareText.
  ///
  /// In en, this message translates to:
  /// **'Find the best street food & hidden gems near you on Street Zaika 🍢 {url}'**
  String profileShareText(String url);

  /// No description provided for @profileRateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get profileRateApp;

  /// No description provided for @profileAbout.
  ///
  /// In en, this message translates to:
  /// **'About Street Zaika'**
  String get profileAbout;

  /// No description provided for @profilePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get profilePrivacy;

  /// No description provided for @profileTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get profileTerms;

  /// No description provided for @profileLogOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get profileLogOutTitle;

  /// No description provided for @profileLogOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your saved stalls stay in your account.'**
  String get profileLogOutBody;

  /// No description provided for @profileLoggedOut.
  ///
  /// In en, this message translates to:
  /// **'You\'re logged out'**
  String get profileLoggedOut;

  /// No description provided for @profileMemberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String profileMemberSince(String date);

  /// No description provided for @profileStatSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get profileStatSaved;

  /// No description provided for @profileStatReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get profileStatReviews;

  /// No description provided for @profileStatSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get profileStatSuggestions;

  /// No description provided for @profileJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join the Street Zaika family'**
  String get profileJoinTitle;

  /// No description provided for @profileJoinBody.
  ///
  /// In en, this message translates to:
  /// **'Sync your saved stalls, post reviews under your name and follow the gems you suggest.'**
  String get profileJoinBody;

  /// No description provided for @profileSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get profileSignUp;

  /// No description provided for @profileEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Email not verified'**
  String get profileEmailNotVerified;

  /// No description provided for @profileVerifyEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Verify {email} so you can always reset your password.'**
  String profileVerifyEmailHint(String email);

  /// No description provided for @profileVerifyEmailHintPremium.
  ///
  /// In en, this message translates to:
  /// **'Verify {email} so you can always reset your password and buy Premium.'**
  String profileVerifyEmailHintPremium(String email);

  /// No description provided for @profilePremiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium is active'**
  String get profilePremiumActive;

  /// No description provided for @profileGetPremium.
  ///
  /// In en, this message translates to:
  /// **'Get Premium'**
  String get profileGetPremium;

  /// No description provided for @profilePremiumAllUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Every hidden gem and food trail is unlocked'**
  String get profilePremiumAllUnlocked;

  /// No description provided for @profilePremiumUntil.
  ///
  /// In en, this message translates to:
  /// **'Unlocked until {date}'**
  String profilePremiumUntil(String date);

  /// No description provided for @profilePremiumPitch.
  ///
  /// In en, this message translates to:
  /// **'Unlock every hidden gem and food trail'**
  String get profilePremiumPitch;

  /// No description provided for @profileEnterPasswordForEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password to change your email'**
  String get profileEnterPasswordForEmail;

  /// No description provided for @profileEmailCodeNote.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a 6-digit code to the new address to verify it.'**
  String get profileEmailCodeNote;

  /// No description provided for @profilePhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get profilePhoneLabel;

  /// No description provided for @profileInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get profileInvalidPhone;

  /// No description provided for @profileSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profileSaveChanges;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdated;

  /// No description provided for @profileUpdatedVerify.
  ///
  /// In en, this message translates to:
  /// **'Profile updated. Now verify your new email.'**
  String get profileUpdatedVerify;

  /// No description provided for @myReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'My reviews'**
  String get myReviewsTitle;

  /// No description provided for @myReviewsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get myReviewsEmptyTitle;

  /// No description provided for @myReviewsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tried a stall recently? Rate it to help fellow foodies.'**
  String get myReviewsEmptyMessage;

  /// No description provided for @myReviewsFindStall.
  ///
  /// In en, this message translates to:
  /// **'Find a stall'**
  String get myReviewsFindStall;

  /// No description provided for @mySubmissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'My suggestions'**
  String get mySubmissionsTitle;

  /// No description provided for @mySubmissionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No suggestions yet'**
  String get mySubmissionsEmptyTitle;

  /// No description provided for @mySubmissionsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Know a stall that deserves to be on the map? Suggest it and we\'ll verify it.'**
  String get mySubmissionsEmptyMessage;

  /// No description provided for @mySubmissionsLive.
  ///
  /// In en, this message translates to:
  /// **'Live on the map'**
  String get mySubmissionsLive;

  /// No description provided for @mySubmissionsRejected.
  ///
  /// In en, this message translates to:
  /// **'Not approved'**
  String get mySubmissionsRejected;

  /// No description provided for @mySubmissionsPending.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get mySubmissionsPending;

  /// No description provided for @mySubmissionsSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested {time}'**
  String mySubmissionsSuggested(String time);

  /// No description provided for @mySubmissionsTeamNote.
  ///
  /// In en, this message translates to:
  /// **'Note from our team: {note}'**
  String mySubmissionsTeamNote(String note);

  /// No description provided for @shellHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get shellHome;

  /// No description provided for @shellExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get shellExplore;

  /// No description provided for @shellMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get shellMap;

  /// No description provided for @shellSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get shellSaved;

  /// No description provided for @shellProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get shellProfile;

  /// No description provided for @shellPageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get shellPageNotFound;

  /// No description provided for @shellGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go home'**
  String get shellGoHome;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Street food & hidden gems near you'**
  String get splashTagline;

  /// No description provided for @splashSlow.
  ///
  /// In en, this message translates to:
  /// **'Warming up the kitchen…\nThe first load can take a few seconds.'**
  String get splashSlow;

  /// No description provided for @splashCantReach.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach Street Zaika'**
  String get splashCantReach;

  /// No description provided for @splashCouldNotLoadCities.
  ///
  /// In en, this message translates to:
  /// **'Could not load cities.'**
  String get splashCouldNotLoadCities;

  /// No description provided for @statusMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll be right back'**
  String get statusMaintenanceTitle;

  /// No description provided for @statusCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get statusCheckAgain;

  /// No description provided for @statusUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for an update'**
  String get statusUpdateTitle;

  /// No description provided for @statusUpdateMessage.
  ///
  /// In en, this message translates to:
  /// **'This version of Street Zaika is no longer supported. Please update to continue.'**
  String get statusUpdateMessage;

  /// No description provided for @statusUpdateFromStore.
  ///
  /// In en, this message translates to:
  /// **'Update from your app store'**
  String get statusUpdateFromStore;

  /// No description provided for @statusUpdateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get statusUpdateNow;

  /// No description provided for @monitorUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get monitorUpdateTitle;

  /// No description provided for @monitorUpdateBody.
  ///
  /// In en, this message translates to:
  /// **'Street Zaika {latest} has fixes and improvements. You\'re on {installed}.'**
  String monitorUpdateBody(String latest, String installed);

  /// No description provided for @monitorUpdateFromStore.
  ///
  /// In en, this message translates to:
  /// **'Update from the {store} when it suits you.'**
  String monitorUpdateFromStore(String store);

  /// No description provided for @monitorLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get monitorLater;

  /// No description provided for @monitorUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get monitorUpdate;

  /// No description provided for @homeExploring.
  ///
  /// In en, this message translates to:
  /// **'Exploring'**
  String get homeExploring;

  /// No description provided for @homeChooseCity.
  ///
  /// In en, this message translates to:
  /// **'Choose city'**
  String get homeChooseCity;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Hungry? Find your next'**
  String get homeHeadline;

  /// No description provided for @homeHeadlineHighlight.
  ///
  /// In en, this message translates to:
  /// **'favourite street bite.'**
  String get homeHeadlineHighlight;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search kachori, chai, lassi…'**
  String get homeSearchHint;

  /// No description provided for @homeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get homeSearch;

  /// No description provided for @homeCraving.
  ///
  /// In en, this message translates to:
  /// **'What are you craving?'**
  String get homeCraving;

  /// No description provided for @homeHiddenGemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hidden gems 💎'**
  String get homeHiddenGemsTitle;

  /// No description provided for @homeHiddenGemsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Loved by locals, missed by tourists'**
  String get homeHiddenGemsSubtitle;

  /// No description provided for @homeHiddenGemsListTitle.
  ///
  /// In en, this message translates to:
  /// **'Hidden gems'**
  String get homeHiddenGemsListTitle;

  /// No description provided for @homeMostLovedIn.
  ///
  /// In en, this message translates to:
  /// **'Most loved in {city}'**
  String homeMostLovedIn(String city);

  /// No description provided for @homeMostLovedInYourCity.
  ///
  /// In en, this message translates to:
  /// **'Most loved in your city'**
  String get homeMostLovedInYourCity;

  /// No description provided for @homeMostLovedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The stalls everyone keeps reviewing'**
  String get homeMostLovedSubtitle;

  /// No description provided for @homeMostLovedListTitle.
  ///
  /// In en, this message translates to:
  /// **'Most loved'**
  String get homeMostLovedListTitle;

  /// No description provided for @homeFoodTrails.
  ///
  /// In en, this message translates to:
  /// **'Food trails'**
  String get homeFoodTrails;

  /// No description provided for @homeFoodTrailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Curated walks through the best bites'**
  String get homeFoodTrailsSubtitle;

  /// No description provided for @homeCommunity.
  ///
  /// In en, this message translates to:
  /// **'Fresh from the community'**
  String get homeCommunity;

  /// No description provided for @homeNoGemsTitle.
  ///
  /// In en, this message translates to:
  /// **'No hidden gems yet'**
  String get homeNoGemsTitle;

  /// No description provided for @homeNoGemsMessage.
  ///
  /// In en, this message translates to:
  /// **'Be the first to suggest one in this city!'**
  String get homeNoGemsMessage;

  /// No description provided for @homeNearYou.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get homeNearYou;

  /// No description provided for @homeNearYouSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Within 5 km of where you are'**
  String get homeNearYouSubtitle;

  /// No description provided for @homeNothingNearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing mapped nearby yet'**
  String get homeNothingNearbyTitle;

  /// No description provided for @homeNothingNearbyMessage.
  ///
  /// In en, this message translates to:
  /// **'We haven\'t mapped stalls within 5 km of you. Know one? Suggest it!'**
  String get homeNothingNearbyMessage;

  /// No description provided for @homeLocationSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeLocationSettings;

  /// No description provided for @homeLocationEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get homeLocationEnable;

  /// No description provided for @homeNearbyPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s cooking near you?'**
  String get homeNearbyPromptTitle;

  /// No description provided for @homeNearbyPromptMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to see the closest stalls.'**
  String get homeNearbyPromptMessage;

  /// No description provided for @homeNoStallsTitle.
  ///
  /// In en, this message translates to:
  /// **'No stalls here yet'**
  String get homeNoStallsTitle;

  /// No description provided for @homeNoStallsMessage.
  ///
  /// In en, this message translates to:
  /// **'We\'re still mapping this city. Suggest a stall to get it started!'**
  String get homeNoStallsMessage;

  /// No description provided for @homeTrailStops.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stop} other{{count} stops}}'**
  String homeTrailStops(int count);

  /// No description provided for @homeTrailStopsToDiscover.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stop to discover} other{{count} stops to discover}}'**
  String homeTrailStopsToDiscover(int count);

  /// No description provided for @homeTrailPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium food trail'**
  String get homeTrailPremium;

  /// No description provided for @homeTrailStopsArePremium.
  ///
  /// In en, this message translates to:
  /// **'The stops are part of Street Zaika Premium.'**
  String get homeTrailStopsArePremium;

  /// No description provided for @homeTrailStopsHeading.
  ///
  /// In en, this message translates to:
  /// **'Stops'**
  String get homeTrailStopsHeading;

  /// No description provided for @homeKnowAGem.
  ///
  /// In en, this message translates to:
  /// **'Know a hidden gem?'**
  String get homeKnowAGem;

  /// No description provided for @homeKnowAGemMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your favourite stall to the map and help fellow foodies find it.'**
  String get homeKnowAGemMessage;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// No description provided for @exploreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every stall we\'ve mapped in {city}'**
  String exploreSubtitle(String city);

  /// No description provided for @exploreSubtitleYourCity.
  ///
  /// In en, this message translates to:
  /// **'Every stall we\'ve mapped in your city'**
  String get exploreSubtitleYourCity;

  /// No description provided for @browserStallsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stalls'**
  String get browserStallsTitle;

  /// No description provided for @browserSortTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get browserSortTopRated;

  /// No description provided for @browserSortMostReviewed.
  ///
  /// In en, this message translates to:
  /// **'Most reviewed'**
  String get browserSortMostReviewed;

  /// No description provided for @browserSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get browserSortNewest;

  /// No description provided for @browserSortNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get browserSortNearest;

  /// No description provided for @browserLocationNeeded.
  ///
  /// In en, this message translates to:
  /// **'Location is needed to sort by distance.'**
  String get browserLocationNeeded;

  /// No description provided for @browserSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search stalls, dishes or areas'**
  String get browserSearchHint;

  /// No description provided for @browserClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get browserClear;

  /// No description provided for @browserSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get browserSearching;

  /// No description provided for @browserCountAllCities.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stall across all cities} other{{count} stalls across all cities}}'**
  String browserCountAllCities(int count);

  /// No description provided for @browserCountInCity.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stall in {city}} other{{count} stalls in {city}}}'**
  String browserCountInCity(int count, String city);

  /// No description provided for @browserCountInYourCity.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stall in your city} other{{count} stalls in your city}}'**
  String browserCountInYourCity(int count);

  /// No description provided for @browserSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get browserSort;

  /// No description provided for @browserAllCities.
  ///
  /// In en, this message translates to:
  /// **'All cities'**
  String get browserAllCities;

  /// No description provided for @browserYourCity.
  ///
  /// In en, this message translates to:
  /// **'your city'**
  String get browserYourCity;

  /// No description provided for @browserHiddenGems.
  ///
  /// In en, this message translates to:
  /// **'Hidden gems'**
  String get browserHiddenGems;

  /// No description provided for @browserLocalLegends.
  ///
  /// In en, this message translates to:
  /// **'Local legends'**
  String get browserLocalLegends;

  /// No description provided for @browserNoStallsTitle.
  ///
  /// In en, this message translates to:
  /// **'No stalls found'**
  String get browserNoStallsTitle;

  /// No description provided for @browserNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches \"{query}\". Try another dish or area — or tell us about a stall we\'re missing.'**
  String browserNoMatch(String query);

  /// No description provided for @browserNoStallsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try removing a filter, or suggest a stall we\'re missing.'**
  String get browserNoStallsMessage;

  /// No description provided for @browserSuggestStall.
  ///
  /// In en, this message translates to:
  /// **'Suggest a stall'**
  String get browserSuggestStall;

  /// No description provided for @browserRecentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get browserRecentSearches;

  /// No description provided for @browserByCategory.
  ///
  /// In en, this message translates to:
  /// **'Browse by category'**
  String get browserByCategory;

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapTitle;

  /// No description provided for @mapLoadingStalls.
  ///
  /// In en, this message translates to:
  /// **'Loading stalls…'**
  String get mapLoadingStalls;

  /// No description provided for @mapStallCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stall on the map} other{{count} stalls on the map}}'**
  String mapStallCount(int count);

  /// No description provided for @mapHiddenGemsOnly.
  ///
  /// In en, this message translates to:
  /// **'Hidden gems only'**
  String get mapHiddenGemsOnly;

  /// No description provided for @mapBackToCityCentre.
  ///
  /// In en, this message translates to:
  /// **'Back to city centre'**
  String get mapBackToCityCentre;

  /// No description provided for @mapMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get mapMyLocation;

  /// No description provided for @mapDistanceAway.
  ///
  /// In en, this message translates to:
  /// **'{distance} away'**
  String mapDistanceAway(String distance);

  /// No description provided for @mapDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get mapDirections;

  /// No description provided for @mapViewStall.
  ///
  /// In en, this message translates to:
  /// **'View stall'**
  String get mapViewStall;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedTitle;

  /// No description provided for @savedSubtitleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your shortlist of stalls to try'**
  String get savedSubtitleEmpty;

  /// No description provided for @savedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stall on your list} other{{count} stalls on your list}}'**
  String savedCount(int count);

  /// No description provided for @savedLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone only. Log in to keep them safe across devices.'**
  String get savedLocalOnly;

  /// No description provided for @savedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get savedEmptyTitle;

  /// No description provided for @savedEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on any stall to build your list of places to try.'**
  String get savedEmptyMessage;

  /// No description provided for @savedExploreStalls.
  ///
  /// In en, this message translates to:
  /// **'Explore stalls'**
  String get savedExploreStalls;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'News about new stalls, food trails and offers will show up here.'**
  String get notificationsEmptyMessage;

  /// No description provided for @notificationsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get notificationsOpen;

  /// No description provided for @cityPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your city'**
  String get cityPickerTitle;

  /// No description provided for @cityPickerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'re mapping street food city by city.'**
  String get cityPickerSubtitle;

  /// No description provided for @cityPickerStalls.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stall} other{{count} stalls}}'**
  String cityPickerStalls(int count);

  /// No description provided for @cityPickerComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get cityPickerComingSoon;

  /// No description provided for @cardSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}'**
  String cardSaved(String name);

  /// No description provided for @cardRemovedFromSaved.
  ///
  /// In en, this message translates to:
  /// **'Removed from saved'**
  String get cardRemovedFromSaved;

  /// No description provided for @cardRemoveFromSaved.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get cardRemoveFromSaved;

  /// No description provided for @cardSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get cardSave;

  /// No description provided for @cardUnlockWithPremium.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Premium'**
  String get cardUnlockWithPremium;

  /// No description provided for @cardPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get cardPremium;

  /// No description provided for @cardNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get cardNew;

  /// No description provided for @cardBadgeHiddenGem.
  ///
  /// In en, this message translates to:
  /// **'Hidden Gem'**
  String get cardBadgeHiddenGem;

  /// No description provided for @cardBadgeLocalLegend.
  ///
  /// In en, this message translates to:
  /// **'Local Legend'**
  String get cardBadgeLocalLegend;

  /// No description provided for @cardBadgeVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get cardBadgeVerified;

  /// No description provided for @widgetCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this'**
  String get widgetCouldNotLoad;

  /// No description provided for @widgetStars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String widgetStars(int count);

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonTryAgain;

  /// No description provided for @commonLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get commonLogIn;

  /// No description provided for @commonLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get commonLogOut;

  /// No description provided for @commonSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get commonSeeAll;

  /// No description provided for @commonForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get commonForgotPassword;

  /// No description provided for @commonYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get commonYourPassword;

  /// No description provided for @languagePhoneDefault.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s language'**
  String get languagePhoneDefault;

  /// No description provided for @languageChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get languageChoose;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach Street Zaika. Check your internet connection.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long to respond. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find what you were looking for.'**
  String get errorNotFound;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again shortly.'**
  String get errorServer;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Please log in to continue.'**
  String get errorUnauthorized;

  /// No description provided for @errorUploadCancelled.
  ///
  /// In en, this message translates to:
  /// **'Upload cancelled.'**
  String get errorUploadCancelled;

  /// No description provided for @errorFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large.'**
  String get errorFileTooLarge;

  /// No description provided for @errorWaitAMinute.
  ///
  /// In en, this message translates to:
  /// **'a minute'**
  String get errorWaitAMinute;

  /// No description provided for @errorWaitSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String errorWaitSeconds(int count);

  /// No description provided for @errorWaitMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String errorWaitMinutes(int count);

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Please wait {wait} and try again.'**
  String errorRateLimited(String wait);

  /// No description provided for @errorInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code isn\'t right. Check the latest email from Street Zaika and try again.'**
  String get errorInvalidCode;

  /// No description provided for @errorInvalidCodeTriesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{That code isn\'t right. You have 1 try left before you need a new code.} other{That code isn\'t right. You have {count} tries left.}}'**
  String errorInvalidCodeTriesLeft(int count);

  /// No description provided for @errorCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'That code has expired. Tap \"Resend code\" to get a new one.'**
  String get errorCodeExpired;

  /// No description provided for @errorTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong tries for this code. Tap \"Resend code\" to get a new one.'**
  String get errorTooManyAttempts;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password: at least 8 characters with a letter and a digit.'**
  String get errorWeakPassword;

  /// No description provided for @errorEmailNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'We can\'t send emails right now. Please try again later, or write to us from Help & support.'**
  String get errorEmailNotConfigured;

  /// No description provided for @errorEmailSendFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send the email just now. Please try again in a moment.'**
  String get errorEmailSendFailed;

  /// No description provided for @errorEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email address first.'**
  String get errorEmailNotVerified;

  /// No description provided for @errorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already uses this email. Log in instead, or reset its password.'**
  String get errorEmailInUse;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'That email and password don\'t match. Check for typos or reset your password.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorInvalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Your current password isn\'t right.'**
  String get errorInvalidPassword;

  /// No description provided for @errorAccountSuspended.
  ///
  /// In en, this message translates to:
  /// **'This account has been suspended. Please contact Street Zaika support.'**
  String get errorAccountSuspended;

  /// No description provided for @errorAlreadyVerified.
  ///
  /// In en, this message translates to:
  /// **'Your email is already verified.'**
  String get errorAlreadyVerified;

  /// No description provided for @errorPaymentsNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Payments aren\'t available right now. Please try again later.'**
  String get errorPaymentsNotConfigured;

  /// No description provided for @errorPaymentProviderError.
  ///
  /// In en, this message translates to:
  /// **'The payment service is having trouble. Please try again in a moment.'**
  String get errorPaymentProviderError;

  /// No description provided for @errorPremiumDisabled.
  ///
  /// In en, this message translates to:
  /// **'Premium isn\'t available right now.'**
  String get errorPremiumDisabled;

  /// No description provided for @errorPremiumRequired.
  ///
  /// In en, this message translates to:
  /// **'This is a Premium stall. Unlock Street Zaika Premium to rate it.'**
  String get errorPremiumRequired;

  /// No description provided for @errorPaymentVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm this payment. If money was taken, contact support with your payment ID.'**
  String get errorPaymentVerificationFailed;

  /// No description provided for @errorUnsupportedMedia.
  ///
  /// In en, this message translates to:
  /// **'This file type isn\'t supported. Use JPG, PNG, WebP, HEIC, MP4, MOV or WebM.'**
  String get errorUnsupportedMedia;

  /// No description provided for @errorMediaLimit.
  ///
  /// In en, this message translates to:
  /// **'This review already has the maximum number of photos or videos.'**
  String get errorMediaLimit;

  /// No description provided for @errorVideoTooLong.
  ///
  /// In en, this message translates to:
  /// **'This video is too long.'**
  String get errorVideoTooLong;

  /// No description provided for @errorMediaNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Photos and videos can\'t be added right now. Please try again later.'**
  String get errorMediaNotConfigured;

  /// No description provided for @errorMediaUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save this file. Please try again.'**
  String get errorMediaUploadFailed;

  /// No description provided for @errorWaitBeforeResend.
  ///
  /// In en, this message translates to:
  /// **'We just sent a code. Please wait {wait} before asking for another one.'**
  String errorWaitBeforeResend(String wait);

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpTitle;

  /// No description provided for @helpFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked'**
  String get helpFaqTitle;

  /// No description provided for @helpFaqFindQ.
  ///
  /// In en, this message translates to:
  /// **'How do you find these stalls?'**
  String get helpFaqFindQ;

  /// No description provided for @helpFaqFindA.
  ///
  /// In en, this message translates to:
  /// **'Our team maps stalls from public sources and field visits, and the community suggests hidden gems. Every suggestion is checked by a moderator before it goes live. Stalls with the Verified badge have been checked by the Street Zaika team.'**
  String get helpFaqFindA;

  /// No description provided for @helpFaqGemQ.
  ///
  /// In en, this message translates to:
  /// **'What makes a stall a \"Hidden Gem\"?'**
  String get helpFaqGemQ;

  /// No description provided for @helpFaqGemA.
  ///
  /// In en, this message translates to:
  /// **'Hidden gems are much-loved local spots that rarely show up on big food apps — small carts, decades-old shops and neighbourhood favourites.'**
  String get helpFaqGemA;

  /// No description provided for @helpFaqPremiumQ.
  ///
  /// In en, this message translates to:
  /// **'What is Street Zaika Premium?'**
  String get helpFaqPremiumQ;

  /// No description provided for @helpFaqPremiumA.
  ///
  /// In en, this message translates to:
  /// **'A pass that unlocks every Premium hidden gem — name, address and directions — and every food trail for a fixed number of days. You pay once with UPI; it never renews by itself, and buying again adds the days to your current pass. You need an account with a verified email.'**
  String get helpFaqPremiumA;

  /// No description provided for @helpFaqPremiumLabelQ.
  ///
  /// In en, this message translates to:
  /// **'What does the \"Premium\" label mean?'**
  String get helpFaqPremiumLabelQ;

  /// No description provided for @helpFaqPremiumLabelA.
  ///
  /// In en, this message translates to:
  /// **'Some hidden gems and food trails are part of Street Zaika Premium. They unlock automatically on accounts that have Premium — just log in.'**
  String get helpFaqPremiumLabelA;

  /// No description provided for @helpFaqSuggestQ.
  ///
  /// In en, this message translates to:
  /// **'I suggested a stall. When will it appear?'**
  String get helpFaqSuggestQ;

  /// No description provided for @helpFaqSuggestA.
  ///
  /// In en, this message translates to:
  /// **'Usually within a few days. You can follow the status under Profile → My suggestions.'**
  String get helpFaqSuggestA;

  /// No description provided for @helpFaqWrongQ.
  ///
  /// In en, this message translates to:
  /// **'Something about a stall is wrong.'**
  String get helpFaqWrongQ;

  /// No description provided for @helpFaqWrongA.
  ///
  /// In en, this message translates to:
  /// **'Open the stall, tap the ⋮ menu and choose \"Report a problem\". Our moderators will fix it.'**
  String get helpFaqWrongA;

  /// No description provided for @helpFaqAccountQ.
  ///
  /// In en, this message translates to:
  /// **'Do I need an account?'**
  String get helpFaqAccountQ;

  /// No description provided for @helpFaqAccountGuestA.
  ///
  /// In en, this message translates to:
  /// **'No. You can browse, save stalls on your phone and even post reviews as a guest. An account keeps your saved list and reviews across devices.'**
  String get helpFaqAccountGuestA;

  /// No description provided for @helpFaqAccountA.
  ///
  /// In en, this message translates to:
  /// **'Not to browse or save stalls on your phone. To post a review you need a free account, which also keeps your saved list across devices.'**
  String get helpFaqAccountA;

  /// No description provided for @helpFaqVerifyQ.
  ///
  /// In en, this message translates to:
  /// **'Why should I verify my email?'**
  String get helpFaqVerifyQ;

  /// No description provided for @helpFaqVerifyA.
  ///
  /// In en, this message translates to:
  /// **'Verifying proves the address is yours, so we can send you a code if you ever forget your password. Tap the \"Email not verified\" banner on your profile to get a 6-digit code.'**
  String get helpFaqVerifyA;

  /// No description provided for @helpFaqVerifyPremiumA.
  ///
  /// In en, this message translates to:
  /// **'Verifying proves the address is yours, so we can send you a code if you ever forget your password — and it\'s needed to buy Premium. Tap the \"Email not verified\" banner on your profile to get a 6-digit code.'**
  String get helpFaqVerifyPremiumA;

  /// No description provided for @helpFaqForgotQ.
  ///
  /// In en, this message translates to:
  /// **'I forgot my password.'**
  String get helpFaqForgotQ;

  /// No description provided for @helpFaqForgotA.
  ///
  /// In en, this message translates to:
  /// **'On the Log in screen tap \"Forgot password?\" and enter your email. We\'ll send a 6-digit code to set a new password. For your security this logs your account out on all devices.'**
  String get helpFaqForgotA;

  /// No description provided for @helpContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get helpContactTitle;

  /// No description provided for @helpReplyTime.
  ///
  /// In en, this message translates to:
  /// **'We usually reply within a day.'**
  String get helpReplyTime;

  /// No description provided for @helpYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get helpYourName;

  /// No description provided for @helpTopicLabel.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get helpTopicLabel;

  /// No description provided for @helpTopicGeneral.
  ///
  /// In en, this message translates to:
  /// **'General question'**
  String get helpTopicGeneral;

  /// No description provided for @helpTopicAccount.
  ///
  /// In en, this message translates to:
  /// **'Account & login'**
  String get helpTopicAccount;

  /// No description provided for @helpTopicWrongInfo.
  ///
  /// In en, this message translates to:
  /// **'Wrong stall information'**
  String get helpTopicWrongInfo;

  /// No description provided for @helpTopicPartnership.
  ///
  /// In en, this message translates to:
  /// **'Partnership'**
  String get helpTopicPartnership;

  /// No description provided for @helpTopicBug.
  ///
  /// In en, this message translates to:
  /// **'Bug report'**
  String get helpTopicBug;

  /// No description provided for @helpTopicOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get helpTopicOther;

  /// No description provided for @helpMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'How can we help?'**
  String get helpMessageLabel;

  /// No description provided for @helpMessageTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please write at least a sentence'**
  String get helpMessageTooShort;

  /// No description provided for @helpSend.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get helpSend;

  /// No description provided for @helpMessageSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent.'**
  String get helpMessageSent;

  /// No description provided for @helpOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Or email {email}'**
  String helpOrEmail(String email);

  /// No description provided for @helpOrCall.
  ///
  /// In en, this message translates to:
  /// **'Or call {phone}'**
  String helpOrCall(String phone);

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String aboutVersion(String version, String build);

  /// No description provided for @aboutIntro.
  ///
  /// In en, this message translates to:
  /// **'Street Zaika is a street-food compass for India. We map the carts, tapris and decades-old shops that locals swear by — and give the community a way to share the hidden gems that never make it onto big delivery apps.'**
  String get aboutIntro;

  /// No description provided for @aboutListings.
  ///
  /// In en, this message translates to:
  /// **'Listings come from our own research and from community suggestions, which a moderator reviews before they go live. Stalls marked Verified have been checked by the Street Zaika team, and every rating and review comes from food lovers like you.'**
  String get aboutListings;

  /// No description provided for @aboutWebsite.
  ///
  /// In en, this message translates to:
  /// **'Visit our website'**
  String get aboutWebsite;

  /// No description provided for @aboutOnNetwork.
  ///
  /// In en, this message translates to:
  /// **'Street Zaika on {network}'**
  String aboutOnNetwork(String network);

  /// No description provided for @aboutMapData.
  ///
  /// In en, this message translates to:
  /// **'Map data © OpenStreetMap contributors'**
  String get aboutMapData;

  /// No description provided for @aboutLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutLicences;

  /// No description provided for @aboutMadeIn.
  ///
  /// In en, this message translates to:
  /// **'Made with ❤️ and a lot of chai in Jaipur'**
  String get aboutMadeIn;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Street Zaika Premium'**
  String get premiumTitle;

  /// No description provided for @premiumHeroTagline.
  ///
  /// In en, this message translates to:
  /// **'Every hidden gem and food trail, unlocked.'**
  String get premiumHeroTagline;

  /// No description provided for @premiumUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium isn\'t available right now'**
  String get premiumUnavailableTitle;

  /// No description provided for @premiumUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Every stall and food trail on Street Zaika is open to everyone at the moment.'**
  String get premiumUnavailableMessage;

  /// No description provided for @premiumWhatsUnlocked.
  ///
  /// In en, this message translates to:
  /// **'What\'s unlocked'**
  String get premiumWhatsUnlocked;

  /// No description provided for @premiumWhatYouGet.
  ///
  /// In en, this message translates to:
  /// **'What you get'**
  String get premiumWhatYouGet;

  /// No description provided for @premiumAddMoreDays.
  ///
  /// In en, this message translates to:
  /// **'Add more days'**
  String get premiumAddMoreDays;

  /// No description provided for @premiumChoosePass.
  ///
  /// In en, this message translates to:
  /// **'Choose a pass'**
  String get premiumChoosePass;

  /// No description provided for @premiumCantBuy.
  ///
  /// In en, this message translates to:
  /// **'Premium passes can\'t be bought right now. Please try again a little later.'**
  String get premiumCantBuy;

  /// No description provided for @premiumBuyAgainNote.
  ///
  /// In en, this message translates to:
  /// **'Buying again adds the days to your current pass.'**
  String get premiumBuyAgainNote;

  /// No description provided for @premiumHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get premiumHistory;

  /// No description provided for @premiumHistoryEnds.
  ///
  /// In en, this message translates to:
  /// **'ends {date}'**
  String premiumHistoryEnds(String date);

  /// No description provided for @premiumStatusLoggedOut.
  ///
  /// In en, this message translates to:
  /// **'Not logged in'**
  String get premiumStatusLoggedOut;

  /// No description provided for @premiumStatusLoggedOutSells.
  ///
  /// In en, this message translates to:
  /// **'Log in to see your Premium status. You\'ll be asked to log in before paying.'**
  String get premiumStatusLoggedOutSells;

  /// No description provided for @premiumStatusLoggedOutBody.
  ///
  /// In en, this message translates to:
  /// **'Log in to see your Premium status.'**
  String get premiumStatusLoggedOutBody;

  /// No description provided for @premiumStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Premium is active'**
  String get premiumStatusActive;

  /// No description provided for @premiumStatusActiveBody.
  ///
  /// In en, this message translates to:
  /// **'Every hidden gem and food trail is unlocked.'**
  String get premiumStatusActiveBody;

  /// No description provided for @premiumStatusActiveUntil.
  ///
  /// In en, this message translates to:
  /// **'Unlocked until {date}.'**
  String premiumStatusActiveUntil(String date);

  /// No description provided for @premiumStatusNone.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have Premium yet'**
  String get premiumStatusNone;

  /// No description provided for @premiumStatusNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a pass below — it starts as soon as you pay.'**
  String get premiumStatusNoneBody;

  /// No description provided for @premiumStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'Premium isn\'t active on this account'**
  String get premiumStatusInactive;

  /// No description provided for @premiumStatusInactiveBody.
  ///
  /// In en, this message translates to:
  /// **'Premium content unlocks automatically when your account has Premium.'**
  String get premiumStatusInactiveBody;

  /// No description provided for @premiumAlreadyActive.
  ///
  /// In en, this message translates to:
  /// **'Your account already has Premium — everything is unlocked.'**
  String get premiumAlreadyActive;

  /// No description provided for @premiumPassGone.
  ///
  /// In en, this message translates to:
  /// **'That pass is no longer available. Please pick another one.'**
  String get premiumPassGone;

  /// No description provided for @premiumWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Premium!'**
  String get premiumWelcomeTitle;

  /// No description provided for @premiumWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Every hidden gem and food trail is now unlocked.'**
  String get premiumWelcomeBody;

  /// No description provided for @premiumWelcomeBodyUntil.
  ///
  /// In en, this message translates to:
  /// **'Every hidden gem and food trail is unlocked until {date}.'**
  String premiumWelcomeBodyUntil(String date);

  /// No description provided for @premiumStartExploring.
  ///
  /// In en, this message translates to:
  /// **'Start exploring'**
  String get premiumStartExploring;

  /// No description provided for @premiumExtendsTo.
  ///
  /// In en, this message translates to:
  /// **'Extends Premium to {date}'**
  String premiumExtendsTo(String date);

  /// No description provided for @premiumUntil.
  ///
  /// In en, this message translates to:
  /// **'Premium until {date}'**
  String premiumUntil(String date);

  /// No description provided for @premiumPassDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Premium pass'**
  String get premiumPassDefaultName;

  /// No description provided for @premiumEventPurchased.
  ///
  /// In en, this message translates to:
  /// **'Pass purchased'**
  String get premiumEventPurchased;

  /// No description provided for @premiumEventGranted.
  ///
  /// In en, this message translates to:
  /// **'Premium granted by Street Zaika'**
  String get premiumEventGranted;

  /// No description provided for @premiumEventExtended.
  ///
  /// In en, this message translates to:
  /// **'Premium extended by Street Zaika'**
  String get premiumEventExtended;

  /// No description provided for @premiumEventEnded.
  ///
  /// In en, this message translates to:
  /// **'Premium ended by Street Zaika'**
  String get premiumEventEnded;

  /// No description provided for @premiumEventUpdated.
  ///
  /// In en, this message translates to:
  /// **'Premium updated'**
  String get premiumEventUpdated;

  /// No description provided for @paywallUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This listing isn\'t available right now. Please check back later.'**
  String get paywallUnavailable;

  /// No description provided for @paywallUnlocking.
  ///
  /// In en, this message translates to:
  /// **'Your account has Premium — this unlocks in a moment.'**
  String get paywallUnlocking;

  /// No description provided for @paywallStoreless.
  ///
  /// In en, this message translates to:
  /// **'This is part of Street Zaika Premium. Premium hidden gems and food trails open automatically when your account has Premium.'**
  String get paywallStoreless;

  /// No description provided for @paywallNotActive.
  ///
  /// In en, this message translates to:
  /// **'Premium isn\'t active on this account.'**
  String get paywallNotActive;

  /// No description provided for @paywallUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Premium'**
  String get paywallUnlockTitle;

  /// No description provided for @paywallDefaultBenefit.
  ///
  /// In en, this message translates to:
  /// **'A Premium pass opens every hidden gem — name, address and directions — and every food trail.'**
  String get paywallDefaultBenefit;

  /// No description provided for @paywallAboutPremium.
  ///
  /// In en, this message translates to:
  /// **'About Premium'**
  String get paywallAboutPremium;

  /// No description provided for @paymentPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {price}'**
  String paymentPay(String price);

  /// No description provided for @paymentPayWithUpi.
  ///
  /// In en, this message translates to:
  /// **'Pay {price} with UPI'**
  String paymentPayWithUpi(String price);

  /// No description provided for @paymentOneTimeNote.
  ///
  /// In en, this message translates to:
  /// **'One-time payment. Passes don\'t renew automatically.'**
  String get paymentOneTimeNote;

  /// No description provided for @paymentOneTimeUpiNote.
  ///
  /// In en, this message translates to:
  /// **'One-time UPI payment. Passes don\'t renew automatically.'**
  String get paymentOneTimeUpiNote;

  /// No description provided for @paymentCancelledShort.
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled.'**
  String get paymentCancelledShort;

  /// No description provided for @paymentFailedShort.
  ///
  /// In en, this message translates to:
  /// **'The payment didn\'t go through. Please try again.'**
  String get paymentFailedShort;

  /// No description provided for @paymentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Payments aren\'t available right now. Please try again a little later.'**
  String get paymentUnavailable;

  /// No description provided for @paymentStartFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t start the payment. Nothing was charged — please try again.'**
  String get paymentStartFailed;

  /// No description provided for @paymentConfirmingTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirming your payment'**
  String get paymentConfirmingTitle;

  /// No description provided for @paymentStillWaiting.
  ///
  /// In en, this message translates to:
  /// **'We\'re still waiting to hear back about your payment. If you paid, Premium switches on by itself within a few minutes.'**
  String get paymentStillWaiting;

  /// No description provided for @paymentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled. You haven\'t been charged.'**
  String get paymentCancelled;

  /// No description provided for @paymentConnectionDropped.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped during payment. If money left your account, Premium switches on by itself within a few minutes — otherwise please try again.'**
  String get paymentConnectionDropped;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'The payment didn\'t go through. No money was taken — please try again.'**
  String get paymentFailed;

  /// No description provided for @paymentNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm this payment. If money left your account, Premium switches on by itself within a few minutes, or write to us from Help & support.'**
  String get paymentNotConfirmed;

  /// No description provided for @paymentConfirming.
  ///
  /// In en, this message translates to:
  /// **'Payment received — we\'re confirming it. Premium switches on by itself within a few minutes.'**
  String get paymentConfirming;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsPushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get settingsPushNotifications;

  /// No description provided for @settingsPushNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Announcements about new stalls and food trails. The in-app inbox always shows them.'**
  String get settingsPushNotificationsHint;

  /// No description provided for @settingsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get settingsSearch;

  /// No description provided for @settingsClearRecentSearches.
  ///
  /// In en, this message translates to:
  /// **'Clear recent searches'**
  String get settingsClearRecentSearches;

  /// No description provided for @settingsRecentSearchesCleared.
  ///
  /// In en, this message translates to:
  /// **'Recent searches cleared'**
  String get settingsRecentSearchesCleared;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get settingsEditProfile;

  /// No description provided for @settingsChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get settingsChangePassword;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove your account and saved stalls'**
  String get settingsDeleteAccountHint;

  /// No description provided for @settingsAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted'**
  String get settingsAccountDeleted;

  /// No description provided for @settingsDeleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get settingsDeleteDialogTitle;

  /// No description provided for @settingsDeleteDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and saved stalls. Your reviews stay up anonymously. This can\'t be undone.'**
  String get settingsDeleteDialogBody;

  /// No description provided for @settingsDeleteDialogConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to confirm'**
  String get settingsDeleteDialogConfirmHint;

  /// No description provided for @settingsDeleteWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That password isn\'t right. Your account was not deleted.'**
  String get settingsDeleteWrongPassword;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Find the stalls'**
  String get onboardingTitle1;

  /// No description provided for @onboardingHighlight1.
  ///
  /// In en, this message translates to:
  /// **'locals love'**
  String get onboardingHighlight1;

  /// No description provided for @onboardingBody1.
  ///
  /// In en, this message translates to:
  /// **'Discover hidden street-food gems, legendary chaat corners and chai tapris the tourist apps miss.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Explore your city'**
  String get onboardingTitle2;

  /// No description provided for @onboardingHighlight2.
  ///
  /// In en, this message translates to:
  /// **'one bite at a time'**
  String get onboardingHighlight2;

  /// No description provided for @onboardingBody2.
  ///
  /// In en, this message translates to:
  /// **'Browse by craving, see what\'s near you on the map and get walking directions in a tap.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Share your'**
  String get onboardingTitle3;

  /// No description provided for @onboardingHighlight3.
  ///
  /// In en, this message translates to:
  /// **'favourite spots'**
  String get onboardingHighlight3;

  /// No description provided for @onboardingBody3.
  ///
  /// In en, this message translates to:
  /// **'Rate stalls, write reviews and suggest the hidden gems only you know about.'**
  String get onboardingBody3;

  /// No description provided for @onboardingFindFoodNearMe.
  ///
  /// In en, this message translates to:
  /// **'Find food near me'**
  String get onboardingFindFoodNearMe;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingMaybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get onboardingMaybeLater;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String timeHoursAgo(int count);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} d ago'**
  String timeDaysAgo(int count);

  /// No description provided for @priceFrom.
  ///
  /// In en, this message translates to:
  /// **'From {price}'**
  String priceFrom(String price);

  /// No description provided for @priceUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {price}'**
  String priceUpTo(String price);

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

  /// No description provided for @locationServicesOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off. Enable them to see stalls near you.'**
  String get locationServicesOff;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied.'**
  String get locationDenied;

  /// No description provided for @locationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Location is blocked for Street Zaika. Allow it from your phone settings.'**
  String get locationBlocked;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We could not get your location right now.'**
  String get locationUnavailable;

  /// No description provided for @locationCouldNotGet.
  ///
  /// In en, this message translates to:
  /// **'Could not get your location'**
  String get locationCouldNotGet;

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link'**
  String get linkOpenFailed;

  /// No description provided for @mapsOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open maps'**
  String get mapsOpenFailed;

  /// No description provided for @callUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Calling is not available on this device'**
  String get callUnavailable;

  /// No description provided for @noEmailApp.
  ///
  /// In en, this message translates to:
  /// **'No email app found. Write to {address}'**
  String noEmailApp(String address);

  /// No description provided for @vendorPremiumHiddenGem.
  ///
  /// In en, this message translates to:
  /// **'Premium hidden gem'**
  String get vendorPremiumHiddenGem;

  /// No description provided for @vendorUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed stall'**
  String get vendorUnnamed;

  /// No description provided for @vendorNearLandmark.
  ///
  /// In en, this message translates to:
  /// **'Near {landmark}'**
  String vendorNearLandmark(String landmark);

  /// No description provided for @reviewVendorGone.
  ///
  /// In en, this message translates to:
  /// **'A stall that\'s no longer listed'**
  String get reviewVendorGone;

  /// No description provided for @submitTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggest a stall'**
  String get submitTitle;

  /// No description provided for @submitIntro.
  ///
  /// In en, this message translates to:
  /// **'Know a stall everyone should try? Tell us about it — our team verifies every suggestion before it goes live.'**
  String get submitIntro;

  /// No description provided for @submitNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Stall name *'**
  String get submitNameLabel;

  /// No description provided for @submitNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rawat Mishtan Bhandar'**
  String get submitNameHint;

  /// No description provided for @submitNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the stall\'s name'**
  String get submitNameRequired;

  /// No description provided for @submitCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City *'**
  String get submitCityLabel;

  /// No description provided for @submitCityRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a city'**
  String get submitCityRequired;

  /// No description provided for @submitCityMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose the city the stall is in.'**
  String get submitCityMissing;

  /// No description provided for @submitCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get submitCategoryLabel;

  /// No description provided for @submitChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get submitChoose;

  /// No description provided for @submitCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get submitCategoryOther;

  /// No description provided for @submitSpecialLabel.
  ///
  /// In en, this message translates to:
  /// **'What makes it special?'**
  String get submitSpecialLabel;

  /// No description provided for @submitSpecialHint.
  ///
  /// In en, this message translates to:
  /// **'What to order, the story, best time to go…'**
  String get submitSpecialHint;

  /// No description provided for @submitPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price per person'**
  String get submitPriceLabel;

  /// No description provided for @submitPriceUnder.
  ///
  /// In en, this message translates to:
  /// **'Under {price}'**
  String submitPriceUnder(String price);

  /// No description provided for @submitAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address or landmark *'**
  String get submitAddressLabel;

  /// No description provided for @submitAddressHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Near Hawa Mahal gate, Johari Bazaar'**
  String get submitAddressHint;

  /// No description provided for @submitAddressRequired.
  ///
  /// In en, this message translates to:
  /// **'Tell us where to find it'**
  String get submitAddressRequired;

  /// No description provided for @submitMapsLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Have a Google Maps link?'**
  String get submitMapsLinkTitle;

  /// No description provided for @submitMapsLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the share link (optional)'**
  String get submitMapsLinkHint;

  /// No description provided for @submitRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Your rating (optional)'**
  String get submitRatingLabel;

  /// No description provided for @submitAboutYou.
  ///
  /// In en, this message translates to:
  /// **'About you (optional)'**
  String get submitAboutYou;

  /// No description provided for @submitYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get submitYourName;

  /// No description provided for @submitEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Email, so we can thank you'**
  String get submitEmailHint;

  /// No description provided for @submitLoginToTrack.
  ///
  /// In en, this message translates to:
  /// **'Log in to track your suggestions'**
  String get submitLoginToTrack;

  /// No description provided for @submitSend.
  ///
  /// In en, this message translates to:
  /// **'Submit suggestion'**
  String get submitSend;

  /// No description provided for @submitPinnedAt.
  ///
  /// In en, this message translates to:
  /// **'Pinned at {coordinates}'**
  String submitPinnedAt(String coordinates);

  /// No description provided for @submitPinHint.
  ///
  /// In en, this message translates to:
  /// **'Pin the exact spot — stalls with a pin get approved faster.'**
  String get submitPinHint;

  /// No description provided for @submitImHere.
  ///
  /// In en, this message translates to:
  /// **'I\'m here'**
  String get submitImHere;

  /// No description provided for @submitAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get submitAdjust;

  /// No description provided for @submitPickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick on map'**
  String get submitPickOnMap;

  /// No description provided for @submitThanksTitle.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get submitThanksTitle;

  /// No description provided for @submitThanksBody.
  ///
  /// In en, this message translates to:
  /// **'Your suggestion is with our team. Once verified, it will appear on the map for everyone.'**
  String get submitThanksBody;

  /// No description provided for @submitTrack.
  ///
  /// In en, this message translates to:
  /// **'Track my suggestions'**
  String get submitTrack;

  /// No description provided for @submitAnother.
  ///
  /// In en, this message translates to:
  /// **'Suggest another stall'**
  String get submitAnother;

  /// No description provided for @submitBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get submitBackHome;

  /// No description provided for @locationPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Pin the stall'**
  String get locationPickerTitle;

  /// No description provided for @locationPickerHint.
  ///
  /// In en, this message translates to:
  /// **'Move the map so the pin sits exactly on the stall.'**
  String get locationPickerHint;

  /// No description provided for @locationPickerMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get locationPickerMyLocation;

  /// No description provided for @locationPickerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm this spot'**
  String get locationPickerConfirm;

  /// No description provided for @vendorDetailGone.
  ///
  /// In en, this message translates to:
  /// **'This stall is no longer listed on Street Zaika.'**
  String get vendorDetailGone;

  /// No description provided for @vendorDetailLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get vendorDetailLoadFailed;

  /// No description provided for @vendorDetailBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get vendorDetailBack;

  /// No description provided for @vendorDetailShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get vendorDetailShare;

  /// No description provided for @vendorDetailMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get vendorDetailMore;

  /// No description provided for @vendorDetailReportListing.
  ///
  /// In en, this message translates to:
  /// **'Report this listing'**
  String get vendorDetailReportListing;

  /// No description provided for @vendorDetailReportListingCta.
  ///
  /// In en, this message translates to:
  /// **'Something wrong? Report this listing'**
  String get vendorDetailReportListingCta;

  /// No description provided for @vendorDetailAddressCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied'**
  String get vendorDetailAddressCopied;

  /// No description provided for @vendorDetailCopyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get vendorDetailCopyAddress;

  /// No description provided for @vendorDetailReportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get vendorDetailReportProblem;

  /// No description provided for @vendorDetailMoreNearby.
  ///
  /// In en, this message translates to:
  /// **'More stalls nearby'**
  String get vendorDetailMoreNearby;

  /// No description provided for @vendorDetailReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get vendorDetailReview;

  /// No description provided for @vendorDetailGetDirections.
  ///
  /// In en, this message translates to:
  /// **'Get directions'**
  String get vendorDetailGetDirections;

  /// No description provided for @vendorDetailDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get vendorDetailDirections;

  /// No description provided for @vendorDetailCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get vendorDetailCall;

  /// No description provided for @vendorDetailRatingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rating} other{{count} ratings}}'**
  String vendorDetailRatingCount(int count);

  /// No description provided for @vendorDetailNewBeFirst.
  ///
  /// In en, this message translates to:
  /// **'New on Street Zaika — be the first to review!'**
  String get vendorDetailNewBeFirst;

  /// No description provided for @vendorDetailMustTry.
  ///
  /// In en, this message translates to:
  /// **'Must try'**
  String get vendorDetailMustTry;

  /// No description provided for @vendorDetailHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get vendorDetailHours;

  /// No description provided for @vendorDetailClosedOn.
  ///
  /// In en, this message translates to:
  /// **'Closed: {days}'**
  String vendorDetailClosedOn(String days);

  /// No description provided for @vendorDetailPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get vendorDetailPrice;

  /// No description provided for @vendorDetailAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get vendorDetailAddress;

  /// No description provided for @vendorDetailPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get vendorDetailPhone;

  /// No description provided for @vendorDetailWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get vendorDetailWebsite;

  /// No description provided for @vendorDetailAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get vendorDetailAbout;

  /// No description provided for @vendorDetailShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get vendorDetailShowLess;

  /// No description provided for @vendorDetailReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get vendorDetailReadMore;

  /// No description provided for @vendorDetailLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get vendorDetailLocation;

  /// No description provided for @vendorDetailOpenInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get vendorDetailOpenInMaps;

  /// No description provided for @vendorDetailVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch this stall'**
  String get vendorDetailVideo;

  /// No description provided for @vendorDetailWatchOnYoutube.
  ///
  /// In en, this message translates to:
  /// **'Watch on YouTube'**
  String get vendorDetailWatchOnYoutube;

  /// No description provided for @vendorDetailGooglePhotos.
  ///
  /// In en, this message translates to:
  /// **'See photos on Google Maps'**
  String get vendorDetailGooglePhotos;

  /// No description provided for @vendorDetailReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get vendorDetailReviews;

  /// No description provided for @vendorDetailWriteReview.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get vendorDetailWriteReview;

  /// No description provided for @vendorDetailEditYours.
  ///
  /// In en, this message translates to:
  /// **'Edit yours'**
  String get vendorDetailEditYours;

  /// No description provided for @vendorDetailNoReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet. Tried it? Tell everyone what to order!'**
  String get vendorDetailNoReviews;

  /// No description provided for @vendorDetailShowFewerReviews.
  ///
  /// In en, this message translates to:
  /// **'Show fewer reviews'**
  String get vendorDetailShowFewerReviews;

  /// No description provided for @vendorDetailShowAllReviews.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} reviews'**
  String vendorDetailShowAllReviews(int count);

  /// No description provided for @vendorDetailLockedHeading.
  ///
  /// In en, this message translates to:
  /// **'Name, address & directions are Premium'**
  String get vendorDetailLockedHeading;

  /// No description provided for @vendorDetailYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get vendorDetailYou;

  /// No description provided for @vendorSheetModeratorsNote.
  ///
  /// In en, this message translates to:
  /// **'Our moderators review every report.'**
  String get vendorSheetModeratorsNote;

  /// No description provided for @vendorSheetReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or advertising'**
  String get vendorSheetReasonSpam;

  /// No description provided for @vendorSheetReasonOffensive.
  ///
  /// In en, this message translates to:
  /// **'Offensive or abusive'**
  String get vendorSheetReasonOffensive;

  /// No description provided for @vendorSheetReasonFakeReview.
  ///
  /// In en, this message translates to:
  /// **'Fake review'**
  String get vendorSheetReasonFakeReview;

  /// No description provided for @vendorSheetReasonNotAboutStall.
  ///
  /// In en, this message translates to:
  /// **'Not about this stall'**
  String get vendorSheetReasonNotAboutStall;

  /// No description provided for @vendorSheetReasonClosed.
  ///
  /// In en, this message translates to:
  /// **'Permanently closed'**
  String get vendorSheetReasonClosed;

  /// No description provided for @vendorSheetReasonWrongLocation.
  ///
  /// In en, this message translates to:
  /// **'Wrong location on map'**
  String get vendorSheetReasonWrongLocation;

  /// No description provided for @vendorSheetReasonWrongDetails.
  ///
  /// In en, this message translates to:
  /// **'Wrong details (hours, price, menu)'**
  String get vendorSheetReasonWrongDetails;

  /// No description provided for @vendorSheetReasonDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate listing'**
  String get vendorSheetReasonDuplicate;

  /// No description provided for @vendorSheetReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get vendorSheetReasonInappropriate;

  /// No description provided for @vendorSheetReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get vendorSheetReasonOther;

  /// No description provided for @vendorSheetDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Anything else we should know? (optional)'**
  String get vendorSheetDetailsHint;

  /// No description provided for @vendorSheetSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get vendorSheetSend;

  /// No description provided for @vendorSheetReportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks for letting us know. Our moderators will review it.'**
  String get vendorSheetReportThanks;

  /// No description provided for @reviewOptions.
  ///
  /// In en, this message translates to:
  /// **'Review options'**
  String get reviewOptions;

  /// No description provided for @reviewEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit review'**
  String get reviewEdit;

  /// No description provided for @reviewDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete review'**
  String get reviewDelete;

  /// No description provided for @reviewReport.
  ///
  /// In en, this message translates to:
  /// **'Report review'**
  String get reviewReport;

  /// No description provided for @reviewReportThis.
  ///
  /// In en, this message translates to:
  /// **'Report this review'**
  String get reviewReportThis;

  /// No description provided for @reviewDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your review?'**
  String get reviewDeleteTitle;

  /// No description provided for @reviewDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Your rating, comment, photos and video will be removed for good.'**
  String get reviewDeleteMessage;

  /// No description provided for @reviewDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your review was deleted'**
  String get reviewDeleted;

  /// No description provided for @reviewUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your review was updated'**
  String get reviewUpdated;

  /// No description provided for @reviewPosted.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your review is live'**
  String get reviewPosted;

  /// No description provided for @reviewRating1.
  ///
  /// In en, this message translates to:
  /// **'Not great'**
  String get reviewRating1;

  /// No description provided for @reviewRating2.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get reviewRating2;

  /// No description provided for @reviewRating3.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get reviewRating3;

  /// No description provided for @reviewRating4.
  ///
  /// In en, this message translates to:
  /// **'Really good'**
  String get reviewRating4;

  /// No description provided for @reviewRating5.
  ///
  /// In en, this message translates to:
  /// **'Must try!'**
  String get reviewRating5;

  /// No description provided for @reviewTapStars.
  ///
  /// In en, this message translates to:
  /// **'Tap the stars to rate this stall.'**
  String get reviewTapStars;

  /// No description provided for @reviewPremiumRequired.
  ///
  /// In en, this message translates to:
  /// **'This hidden gem is part of Street Zaika Premium.'**
  String get reviewPremiumRequired;

  /// No description provided for @reviewAlreadyRatedToday.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already rated this stall today. Try again tomorrow.'**
  String get reviewAlreadyRatedToday;

  /// No description provided for @reviewAccountSuspended.
  ///
  /// In en, this message translates to:
  /// **'This account has been suspended, so it can\'t post reviews.'**
  String get reviewAccountSuspended;

  /// No description provided for @reviewStopUploadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop uploading?'**
  String get reviewStopUploadingTitle;

  /// No description provided for @reviewStopUploadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your review is already posted. Files that haven\'t finished uploading won\'t be added.'**
  String get reviewStopUploadingMessage;

  /// No description provided for @reviewStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get reviewStop;

  /// No description provided for @reviewKeepUploading.
  ///
  /// In en, this message translates to:
  /// **'Keep uploading'**
  String get reviewKeepUploading;

  /// No description provided for @reviewRemovePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this photo?'**
  String get reviewRemovePhotoTitle;

  /// No description provided for @reviewRemoveVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this video?'**
  String get reviewRemoveVideoTitle;

  /// No description provided for @reviewRemoveMediaMessage.
  ///
  /// In en, this message translates to:
  /// **'It will be deleted from your review right away.'**
  String get reviewRemoveMediaMessage;

  /// No description provided for @reviewRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get reviewRemove;

  /// No description provided for @reviewRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate {name}'**
  String reviewRateTitle(String name);

  /// No description provided for @reviewUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update your review'**
  String get reviewUpdateTitle;

  /// No description provided for @reviewHowWasIt.
  ///
  /// In en, this message translates to:
  /// **'How was your experience?'**
  String get reviewHowWasIt;

  /// No description provided for @reviewTextHint.
  ///
  /// In en, this message translates to:
  /// **'What should people order? How\'s the taste, hygiene, wait time?'**
  String get reviewTextHint;

  /// No description provided for @reviewNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name (optional)'**
  String get reviewNameHint;

  /// No description provided for @reviewLogInToTrack.
  ///
  /// In en, this message translates to:
  /// **'Log in to keep track of your reviews'**
  String get reviewLogInToTrack;

  /// No description provided for @reviewUploadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Your review is posted. Uploading {current} of {total}…'**
  String reviewUploadingProgress(int current, int total);

  /// No description provided for @reviewPostedFilesMissing.
  ///
  /// In en, this message translates to:
  /// **'Your review is posted, but some files aren\'t on it yet.'**
  String get reviewPostedFilesMissing;

  /// No description provided for @reviewPostedLogInAgain.
  ///
  /// In en, this message translates to:
  /// **'Your review is posted. To add your files, log in again and edit your review.'**
  String get reviewPostedLogInAgain;

  /// No description provided for @reviewUploadAgain.
  ///
  /// In en, this message translates to:
  /// **'Upload again'**
  String get reviewUploadAgain;

  /// No description provided for @reviewFinishWithout.
  ///
  /// In en, this message translates to:
  /// **'Finish without them'**
  String get reviewFinishWithout;

  /// No description provided for @reviewDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reviewDone;

  /// No description provided for @reviewPost.
  ///
  /// In en, this message translates to:
  /// **'Post review'**
  String get reviewPost;

  /// No description provided for @reviewSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get reviewSaveChanges;

  /// No description provided for @reviewLogInToAddMedia.
  ///
  /// In en, this message translates to:
  /// **'Log in to add photos or video'**
  String get reviewLogInToAddMedia;

  /// No description provided for @mediaAdd.
  ///
  /// In en, this message translates to:
  /// **'Add photos / video'**
  String get mediaAdd;

  /// No description provided for @mediaVideoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 video} other{{count} videos}}'**
  String mediaVideoCount(int count);

  /// No description provided for @mediaCountSummary.
  ///
  /// In en, this message translates to:
  /// **'{photoCount} of {maxPhotos} photos • {videoCount} of {maxVideos, plural, =1{1 video} other{{maxVideos} videos}}'**
  String mediaCountSummary(
      int photoCount, int maxPhotos, int videoCount, int maxVideos);

  /// No description provided for @mediaLimitsHint.
  ///
  /// In en, this message translates to:
  /// **'Up to {maxPhotos} photos ({photoSize} each) and {videos} ({videoSize}, {seconds} seconds).'**
  String mediaLimitsHint(int maxPhotos, String photoSize, String videos,
      String videoSize, int seconds);

  /// No description provided for @mediaRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo {number}'**
  String mediaRemovePhoto(int number);

  /// No description provided for @mediaRemoveVideo.
  ///
  /// In en, this message translates to:
  /// **'Remove video {number}'**
  String mediaRemoveVideo(int number);

  /// No description provided for @mediaPhotoOnYourReview.
  ///
  /// In en, this message translates to:
  /// **'Photo {number} on your review'**
  String mediaPhotoOnYourReview(int number);

  /// No description provided for @mediaVideoOnYourReview.
  ///
  /// In en, this message translates to:
  /// **'Video {number} on your review'**
  String mediaVideoOnYourReview(int number);

  /// No description provided for @mediaPhotoError.
  ///
  /// In en, this message translates to:
  /// **'Photo {number}: {error}'**
  String mediaPhotoError(int number, String error);

  /// No description provided for @mediaVideoError.
  ///
  /// In en, this message translates to:
  /// **'Video {number}: {error}'**
  String mediaVideoError(int number, String error);

  /// No description provided for @mediaChoosePhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose photos'**
  String get mediaChoosePhotos;

  /// No description provided for @mediaChooseVideo.
  ///
  /// In en, this message translates to:
  /// **'Choose a video'**
  String get mediaChooseVideo;

  /// No description provided for @mediaTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get mediaTakePhoto;

  /// No description provided for @mediaRecordVideo.
  ///
  /// In en, this message translates to:
  /// **'Record a video'**
  String get mediaRecordVideo;

  /// No description provided for @mediaNoMorePhotos.
  ///
  /// In en, this message translates to:
  /// **'No more photos can be added'**
  String get mediaNoMorePhotos;

  /// No description provided for @mediaNoMoreVideos.
  ///
  /// In en, this message translates to:
  /// **'No more videos can be added'**
  String get mediaNoMoreVideos;

  /// No description provided for @mediaUpToMore.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} more'**
  String mediaUpToMore(int count);

  /// No description provided for @mediaUpToSeconds.
  ///
  /// In en, this message translates to:
  /// **'Up to {seconds} seconds'**
  String mediaUpToSeconds(int seconds);

  /// No description provided for @mediaStateReady.
  ///
  /// In en, this message translates to:
  /// **'ready to upload'**
  String get mediaStateReady;

  /// No description provided for @mediaStateUploading.
  ///
  /// In en, this message translates to:
  /// **'uploading, {percent} percent'**
  String mediaStateUploading(int percent);

  /// No description provided for @mediaStateNotUploaded.
  ///
  /// In en, this message translates to:
  /// **'not uploaded'**
  String get mediaStateNotUploaded;

  /// No description provided for @mediaPendingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo {number}, {state}'**
  String mediaPendingPhoto(int number, String state);

  /// No description provided for @mediaPendingVideo.
  ///
  /// In en, this message translates to:
  /// **'Video {number}, {state}'**
  String mediaPendingVideo(int number, String state);

  /// No description provided for @mediaFinishing.
  ///
  /// In en, this message translates to:
  /// **'Finishing'**
  String get mediaFinishing;

  /// No description provided for @mediaNotUploaded.
  ///
  /// In en, this message translates to:
  /// **'Not uploaded'**
  String get mediaNotUploaded;

  /// No description provided for @mediaTooManyPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{A review can have up to {max} photos, so 1 was not added.} other{A review can have up to {max} photos, so {count} were not added.}}'**
  String mediaTooManyPhotos(int count, int max);

  /// No description provided for @mediaTooManyVideos.
  ///
  /// In en, this message translates to:
  /// **'{max, plural, =1{A review can have up to 1 video.} other{A review can have up to {max} videos.}}'**
  String mediaTooManyVideos(int max);

  /// No description provided for @mediaFileGone.
  ///
  /// In en, this message translates to:
  /// **'This file can\'t be read any more. Remove it and choose it again.'**
  String get mediaFileGone;

  /// No description provided for @mediaViewerPosition.
  ///
  /// In en, this message translates to:
  /// **'{index} of {total}'**
  String mediaViewerPosition(int index, int total);

  /// No description provided for @mediaPhotoBy.
  ///
  /// In en, this message translates to:
  /// **'Photo by {name}'**
  String mediaPhotoBy(String name);

  /// No description provided for @mediaVideoBy.
  ///
  /// In en, this message translates to:
  /// **'Video by {name}'**
  String mediaVideoBy(String name);

  /// No description provided for @mediaPhotoNumberBy.
  ///
  /// In en, this message translates to:
  /// **'Photo {number} by {name}'**
  String mediaPhotoNumberBy(int number, String name);

  /// No description provided for @mediaVideoNumberBy.
  ///
  /// In en, this message translates to:
  /// **'Video {number} by {name}'**
  String mediaVideoNumberBy(int number, String name);

  /// No description provided for @mediaPhotoByPosition.
  ///
  /// In en, this message translates to:
  /// **'Photo by {name}, {index} of {total}'**
  String mediaPhotoByPosition(String name, int index, int total);

  /// No description provided for @mediaVideoByPosition.
  ///
  /// In en, this message translates to:
  /// **'Video by {name}, {index} of {total}'**
  String mediaVideoByPosition(String name, int index, int total);

  /// No description provided for @mediaRatingStars.
  ///
  /// In en, this message translates to:
  /// **'{rating} out of 5 stars'**
  String mediaRatingStars(String rating);

  /// No description provided for @mediaPhotoLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'This photo couldn\'t be loaded.'**
  String get mediaPhotoLoadFailed;

  /// No description provided for @mediaVideoPlayFailed.
  ///
  /// In en, this message translates to:
  /// **'This video couldn\'t be played.'**
  String get mediaVideoPlayFailed;

  /// No description provided for @mediaPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get mediaPause;

  /// No description provided for @mediaPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get mediaPlay;

  /// No description provided for @mediaProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get mediaProcessing;

  /// No description provided for @mediaCouldNotProcess.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t process'**
  String get mediaCouldNotProcess;

  /// No description provided for @mediaThumbProcessing.
  ///
  /// In en, this message translates to:
  /// **'{label}, processing'**
  String mediaThumbProcessing(String label);

  /// No description provided for @mediaThumbFailed.
  ///
  /// In en, this message translates to:
  /// **'{label}, could not be processed'**
  String mediaThumbFailed(String label);

  /// No description provided for @mediaCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer photos & videos'**
  String get mediaCustomerTitle;

  /// No description provided for @mediaThisFile.
  ///
  /// In en, this message translates to:
  /// **'This file'**
  String get mediaThisFile;

  /// No description provided for @mediaCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access for Street Zaika in your phone\'s settings to use the camera.'**
  String get mediaCameraDenied;

  /// No description provided for @mediaPhotosDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow photo access for Street Zaika in your phone\'s settings to choose files.'**
  String get mediaPhotosDenied;

  /// No description provided for @mediaNoCamera.
  ///
  /// In en, this message translates to:
  /// **'No camera is available on this device.'**
  String get mediaNoCamera;

  /// No description provided for @mediaCameraFailed.
  ///
  /// In en, this message translates to:
  /// **'The camera couldn\'t be opened. Please try again.'**
  String get mediaCameraFailed;

  /// No description provided for @mediaPhotosFailed.
  ///
  /// In en, this message translates to:
  /// **'Your photos couldn\'t be opened. Please try again.'**
  String get mediaPhotosFailed;

  /// No description provided for @mediaUnreadable.
  ///
  /// In en, this message translates to:
  /// **'That file couldn\'t be read. Please choose another one.'**
  String get mediaUnreadable;

  /// No description provided for @mediaUnsupportedType.
  ///
  /// In en, this message translates to:
  /// **'{name} isn\'t a supported type. Choose a JPG, PNG, WebP or HEIC photo, or an MP4, MOV or WebM video.'**
  String mediaUnsupportedType(String name);

  /// No description provided for @mediaPhotoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'{name} is {size}. Photos can be up to {max}.'**
  String mediaPhotoTooLarge(String name, String size, String max);

  /// No description provided for @mediaVideoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'{name} is {size}. Videos can be up to {max}.'**
  String mediaVideoTooLarge(String name, String size, String max);

  /// No description provided for @mediaVideoTooLong.
  ///
  /// In en, this message translates to:
  /// **'{name} is {seconds} seconds long. Videos can be up to {max} seconds.'**
  String mediaVideoTooLong(String name, int seconds, int max);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
