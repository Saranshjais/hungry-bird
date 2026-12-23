// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authFullNameLabel => 'Full name';

  @override
  String get authEnterName => 'Enter your name';

  @override
  String get authEnterEmail => 'Enter your email';

  @override
  String get authInvalidEmail => 'Enter a valid email address';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authPasswordsDontMatch => 'Passwords don\'t match';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authEnterCode => 'Enter the 6-digit code from the email.';

  @override
  String get authCodeHelp =>
      'Codes work for 10 minutes. Can\'t find the email? Check your spam folder.';

  @override
  String get authCodeLabel => '6-digit code';

  @override
  String get authPasteCode => 'Paste code';

  @override
  String get authSending => 'Sending…';

  @override
  String get authResendCode => 'Resend code';

  @override
  String authResendCodeIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get passwordRuleLength => 'At least 8 characters';

  @override
  String get passwordRuleLetter => 'At least one letter';

  @override
  String get passwordRuleDigit => 'At least one digit';

  @override
  String get passwordTooShort => 'Use at least 8 characters';

  @override
  String get passwordNeedsLetterAndDigit =>
      'Use at least one letter and one digit';

  @override
  String get passwordCurrent => 'Current password';

  @override
  String get passwordEnterCurrent => 'Enter your current password';

  @override
  String get passwordNew => 'New password';

  @override
  String get passwordConfirmNew => 'Confirm new password';

  @override
  String get passwordUpdate => 'Update password';

  @override
  String get passwordChanged =>
      'Password changed. Your other devices have been logged out.';

  @override
  String get passwordForgotCurrent => 'Forgot your current password?';

  @override
  String get loginTitle => 'Log in';

  @override
  String get loginSubtitle =>
      'Welcome back! Log in to continue your food trail.';

  @override
  String get loginSubtitleReview => 'Log in to post and manage your reviews.';

  @override
  String get loginSubtitleSaved =>
      'Log in to keep your saved stalls on every device.';

  @override
  String get loginSubtitleSubmit => 'Log in to track the stalls you suggest.';

  @override
  String get loginSubtitlePremium =>
      'Log in to use Street Zaika Premium on this device.';

  @override
  String get loginEnterPassword => 'Enter your password';

  @override
  String get loginPasswordUpdated =>
      'Password updated. Log in with your new password.';

  @override
  String loginWelcomeBack(String name) {
    return 'Welcome back, $name!';
  }

  @override
  String get loginWelcomeBackFoodie => 'Welcome back, foodie!';

  @override
  String get loginNewHere => 'New to Street Zaika?';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle =>
      'Save stalls, write reviews and track the gems you suggest.';

  @override
  String registerWelcome(String name) {
    return 'Welcome to Street Zaika, $name!';
  }

  @override
  String registerLegal(String terms, String privacy) {
    return 'By continuing you agree to our $terms and $privacy.';
  }

  @override
  String get registerTerms => 'Terms';

  @override
  String get registerPrivacy => 'Privacy Policy';

  @override
  String get registerHaveAccount => 'Already have an account?';

  @override
  String get forgotTitle => 'Forgot your password?';

  @override
  String get forgotBody =>
      'Enter the email on your account and we\'ll send you a 6-digit code to set a new password.';

  @override
  String get forgotSendCode => 'Send code';

  @override
  String get forgotHaveCode => 'I already have a code';

  @override
  String get resetTitle => 'Set a new password';

  @override
  String resetEnterCode(String email) {
    return 'Enter the 6-digit code we sent to $email and choose a new password.';
  }

  @override
  String resetCodeResent(String email) {
    return 'If $email has a Street Zaika account, a new code is on its way.';
  }

  @override
  String get resetDoneTitle => 'Password updated';

  @override
  String get resetDoneBody =>
      'For your security we\'ve logged your account out on every device. Log in again with your new password.';

  @override
  String get resetBackToLogin => 'Back to log in';

  @override
  String get verifyTitle => 'Verify your email';

  @override
  String verifyEnterCode(String email) {
    return 'Enter the 6-digit code we sent to $email.';
  }

  @override
  String verifyNewCodeSent(String email) {
    return 'We sent a new code to $email.';
  }

  @override
  String get verifyNewCodeSentNoEmail => 'We sent a new code to your email.';

  @override
  String get verifyCodeSentToNewAddress =>
      'We sent a code to your new address.';

  @override
  String get verifyVerified => 'Email verified. Thanks!';

  @override
  String get verifyLoginTitle => 'Log in to verify your email';

  @override
  String get verifyLoginMessage =>
      'Verification codes are linked to your Street Zaika account.';

  @override
  String get verifyAlreadyTitle => 'Your email is verified';

  @override
  String get verifyDone => 'Done';

  @override
  String get verifyButton => 'Verify email';

  @override
  String get verifyChangeEmail => 'Wrong email? Change it';

  @override
  String get verifyLater => 'I\'ll do this later';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileYourActivity => 'Your activity';

  @override
  String get profileSuggestStallHint => 'Add a hidden gem to the map';

  @override
  String get profileSavedStalls => 'Saved stalls';

  @override
  String get profilePreferences => 'Preferences';

  @override
  String get profileCity => 'City';

  @override
  String get profileSupport => 'Support';

  @override
  String get profileShareApp => 'Share Street Zaika';

  @override
  String profileShareText(String url) {
    return 'Find the best street food & hidden gems near you on Street Zaika 🍢 $url';
  }

  @override
  String get profileRateApp => 'Rate the app';

  @override
  String get profileAbout => 'About Street Zaika';

  @override
  String get profilePrivacy => 'Privacy policy';

  @override
  String get profileTerms => 'Terms of use';

  @override
  String get profileLogOutTitle => 'Log out?';

  @override
  String get profileLogOutBody => 'Your saved stalls stay in your account.';

  @override
  String get profileLoggedOut => 'You\'re logged out';

  @override
  String profileMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get profileStatSaved => 'Saved';

  @override
  String get profileStatReviews => 'Reviews';

  @override
  String get profileStatSuggestions => 'Suggestions';

  @override
  String get profileJoinTitle => 'Join the Street Zaika family';

  @override
  String get profileJoinBody =>
      'Sync your saved stalls, post reviews under your name and follow the gems you suggest.';

  @override
  String get profileSignUp => 'Sign up';

  @override
  String get profileEmailNotVerified => 'Email not verified';

  @override
  String profileVerifyEmailHint(String email) {
    return 'Verify $email so you can always reset your password.';
  }

  @override
  String profileVerifyEmailHintPremium(String email) {
    return 'Verify $email so you can always reset your password and buy Premium.';
  }

  @override
  String get profilePremiumActive => 'Premium is active';

  @override
  String get profileGetPremium => 'Get Premium';

  @override
  String get profilePremiumAllUnlocked =>
      'Every hidden gem and food trail is unlocked';

  @override
  String profilePremiumUntil(String date) {
    return 'Unlocked until $date';
  }

  @override
  String get profilePremiumPitch => 'Unlock every hidden gem and food trail';

  @override
  String get profileEnterPasswordForEmail =>
      'Enter your current password to change your email';

  @override
  String get profileEmailCodeNote =>
      'We\'ll send a 6-digit code to the new address to verify it.';

  @override
  String get profilePhoneLabel => 'Phone (optional)';

  @override
  String get profileInvalidPhone => 'Enter a valid phone number';

  @override
  String get profileSaveChanges => 'Save changes';

  @override
  String get profileUpdated => 'Profile updated';

  @override
  String get profileUpdatedVerify =>
      'Profile updated. Now verify your new email.';

  @override
  String get myReviewsTitle => 'My reviews';

  @override
  String get myReviewsEmptyTitle => 'No reviews yet';

  @override
  String get myReviewsEmptyMessage =>
      'Tried a stall recently? Rate it to help fellow foodies.';

  @override
  String get myReviewsFindStall => 'Find a stall';

  @override
  String get mySubmissionsTitle => 'My suggestions';

  @override
  String get mySubmissionsEmptyTitle => 'No suggestions yet';

  @override
  String get mySubmissionsEmptyMessage =>
      'Know a stall that deserves to be on the map? Suggest it and we\'ll verify it.';

  @override
  String get mySubmissionsLive => 'Live on the map';

  @override
  String get mySubmissionsRejected => 'Not approved';

  @override
  String get mySubmissionsPending => 'Under review';

  @override
  String mySubmissionsSuggested(String time) {
    return 'Suggested $time';
  }

  @override
  String mySubmissionsTeamNote(String note) {
    return 'Note from our team: $note';
  }

  @override
  String get shellHome => 'Home';

  @override
  String get shellExplore => 'Explore';

  @override
  String get shellMap => 'Map';

  @override
  String get shellSaved => 'Saved';

  @override
  String get shellProfile => 'Profile';

  @override
  String get shellPageNotFound => 'Page not found';

  @override
  String get shellGoHome => 'Go home';

  @override
  String get splashTagline => 'Street food & hidden gems near you';

  @override
  String get splashSlow =>
      'Warming up the kitchen…\nThe first load can take a few seconds.';

  @override
  String get splashCantReach => 'Can\'t reach Street Zaika';

  @override
  String get splashCouldNotLoadCities => 'Could not load cities.';

  @override
  String get statusMaintenanceTitle => 'We\'ll be right back';

  @override
  String get statusCheckAgain => 'Check again';

  @override
  String get statusUpdateTitle => 'Time for an update';

  @override
  String get statusUpdateMessage =>
      'This version of Street Zaika is no longer supported. Please update to continue.';

  @override
  String get statusUpdateFromStore => 'Update from your app store';

  @override
  String get statusUpdateNow => 'Update now';

  @override
  String get monitorUpdateTitle => 'A new version is available';

  @override
  String monitorUpdateBody(String latest, String installed) {
    return 'Street Zaika $latest has fixes and improvements. You\'re on $installed.';
  }

  @override
  String monitorUpdateFromStore(String store) {
    return 'Update from the $store when it suits you.';
  }

  @override
  String get monitorLater => 'Later';

  @override
  String get monitorUpdate => 'Update';

  @override
  String get homeExploring => 'Exploring';

  @override
  String get homeChooseCity => 'Choose city';

  @override
  String get homeHeadline => 'Hungry? Find your next';

  @override
  String get homeHeadlineHighlight => 'favourite street bite.';

  @override
  String get homeSearchHint => 'Search kachori, chai, lassi…';

  @override
  String get homeSearch => 'Search';

  @override
  String get homeCraving => 'What are you craving?';

  @override
  String get homeHiddenGemsTitle => 'Hidden gems 💎';

  @override
  String get homeHiddenGemsSubtitle => 'Loved by locals, missed by tourists';

  @override
  String get homeHiddenGemsListTitle => 'Hidden gems';

  @override
  String homeMostLovedIn(String city) {
    return 'Most loved in $city';
  }

  @override
  String get homeMostLovedInYourCity => 'Most loved in your city';

  @override
  String get homeMostLovedSubtitle => 'The stalls everyone keeps reviewing';

  @override
  String get homeMostLovedListTitle => 'Most loved';

  @override
  String get homeFoodTrails => 'Food trails';

  @override
  String get homeFoodTrailsSubtitle => 'Curated walks through the best bites';

  @override
  String get homeCommunity => 'Fresh from the community';

  @override
  String get homeNoGemsTitle => 'No hidden gems yet';

  @override
  String get homeNoGemsMessage => 'Be the first to suggest one in this city!';

  @override
  String get homeNearYou => 'Near you';

  @override
  String get homeNearYouSubtitle => 'Within 5 km of where you are';

  @override
  String get homeNothingNearbyTitle => 'Nothing mapped nearby yet';

  @override
  String get homeNothingNearbyMessage =>
      'We haven\'t mapped stalls within 5 km of you. Know one? Suggest it!';

  @override
  String get homeLocationSettings => 'Settings';

  @override
  String get homeLocationEnable => 'Enable';

  @override
  String get homeNearbyPromptTitle => 'What\'s cooking near you?';

  @override
  String get homeNearbyPromptMessage =>
      'Turn on location to see the closest stalls.';

  @override
  String get homeNoStallsTitle => 'No stalls here yet';

  @override
  String get homeNoStallsMessage =>
      'We\'re still mapping this city. Suggest a stall to get it started!';

  @override
  String homeTrailStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$_temp0';
  }

  @override
  String homeTrailStopsToDiscover(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops to discover',
      one: '1 stop to discover',
    );
    return '$_temp0';
  }

  @override
  String get homeTrailPremium => 'Premium food trail';

  @override
  String get homeTrailStopsArePremium =>
      'The stops are part of Street Zaika Premium.';

  @override
  String get homeTrailStopsHeading => 'Stops';

  @override
  String get homeKnowAGem => 'Know a hidden gem?';

  @override
  String get homeKnowAGemMessage =>
      'Add your favourite stall to the map and help fellow foodies find it.';

  @override
  String get exploreTitle => 'Explore';

  @override
  String exploreSubtitle(String city) {
    return 'Every stall we\'ve mapped in $city';
  }

  @override
  String get exploreSubtitleYourCity =>
      'Every stall we\'ve mapped in your city';

  @override
  String get browserStallsTitle => 'Stalls';

  @override
  String get browserSortTopRated => 'Top rated';

  @override
  String get browserSortMostReviewed => 'Most reviewed';

  @override
  String get browserSortNewest => 'Newest';

  @override
  String get browserSortNearest => 'Nearest';

  @override
  String get browserLocationNeeded => 'Location is needed to sort by distance.';

  @override
  String get browserSearchHint => 'Search stalls, dishes or areas';

  @override
  String get browserClear => 'Clear';

  @override
  String get browserSearching => 'Searching…';

  @override
  String browserCountAllCities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stalls across all cities',
      one: '1 stall across all cities',
    );
    return '$_temp0';
  }

  @override
  String browserCountInCity(int count, String city) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stalls in $city',
      one: '1 stall in $city',
    );
    return '$_temp0';
  }

  @override
  String browserCountInYourCity(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stalls in your city',
      one: '1 stall in your city',
    );
    return '$_temp0';
  }

  @override
  String get browserSort => 'Sort';

  @override
  String get browserAllCities => 'All cities';

  @override
  String get browserYourCity => 'your city';

  @override
  String get browserHiddenGems => 'Hidden gems';

  @override
  String get browserLocalLegends => 'Local legends';

  @override
  String get browserNoStallsTitle => 'No stalls found';

  @override
  String browserNoMatch(String query) {
    return 'Nothing matches \"$query\". Try another dish or area — or tell us about a stall we\'re missing.';
  }

  @override
  String get browserNoStallsMessage =>
      'Try removing a filter, or suggest a stall we\'re missing.';

  @override
  String get browserSuggestStall => 'Suggest a stall';

  @override
  String get browserRecentSearches => 'Recent searches';

  @override
  String get browserByCategory => 'Browse by category';

  @override
  String get mapTitle => 'Map';

  @override
  String get mapLoadingStalls => 'Loading stalls…';

  @override
  String mapStallCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stalls on the map',
      one: '1 stall on the map',
    );
    return '$_temp0';
  }

  @override
  String get mapHiddenGemsOnly => 'Hidden gems only';

  @override
  String get mapBackToCityCentre => 'Back to city centre';

  @override
  String get mapMyLocation => 'My location';

  @override
  String mapDistanceAway(String distance) {
    return '$distance away';
  }

  @override
  String get mapDirections => 'Directions';

  @override
  String get mapViewStall => 'View stall';

  @override
  String get savedTitle => 'Saved';

  @override
  String get savedSubtitleEmpty => 'Your shortlist of stalls to try';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stalls on your list',
      one: '1 stall on your list',
    );
    return '$_temp0';
  }

  @override
  String get savedLocalOnly =>
      'Saved on this phone only. Log in to keep them safe across devices.';

  @override
  String get savedEmptyTitle => 'Nothing saved yet';

  @override
  String get savedEmptyMessage =>
      'Tap the heart on any stall to build your list of places to try.';

  @override
  String get savedExploreStalls => 'Explore stalls';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmptyTitle => 'You\'re all caught up';

  @override
  String get notificationsEmptyMessage =>
      'News about new stalls, food trails and offers will show up here.';

  @override
  String get notificationsOpen => 'Open';

  @override
  String get cityPickerTitle => 'Choose your city';

  @override
  String get cityPickerSubtitle => 'We\'re mapping street food city by city.';

  @override
  String cityPickerStalls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stalls',
      one: '1 stall',
    );
    return '$_temp0';
  }

  @override
  String get cityPickerComingSoon => 'Coming soon';

  @override
  String cardSaved(String name) {
    return 'Saved $name';
  }

  @override
  String get cardRemovedFromSaved => 'Removed from saved';

  @override
  String get cardRemoveFromSaved => 'Remove from saved';

  @override
  String get cardSave => 'Save';

  @override
  String get cardUnlockWithPremium => 'Unlock with Premium';

  @override
  String get cardPremium => 'Premium';

  @override
  String get cardNew => 'New';

  @override
  String get cardBadgeHiddenGem => 'Hidden Gem';

  @override
  String get cardBadgeLocalLegend => 'Local Legend';

  @override
  String get cardBadgeVerified => 'Verified';

  @override
  String get widgetCouldNotLoad => 'Couldn\'t load this';

  @override
  String widgetStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonOk => 'OK';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSave => 'Save';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String get commonLogIn => 'Log in';

  @override
  String get commonLogOut => 'Log out';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonForgotPassword => 'Forgot password?';

  @override
  String get commonYourPassword => 'Your password';

  @override
  String get languagePhoneDefault => 'Phone\'s language';

  @override
  String get languageChoose => 'Choose language';

  @override
  String get languageLabel => 'Language';

  @override
  String get errorNetwork =>
      'Could not reach Street Zaika. Check your internet connection.';

  @override
  String get errorTimeout =>
      'The server is taking too long to respond. Please try again.';

  @override
  String get errorNotFound => 'We couldn\'t find what you were looking for.';

  @override
  String get errorServer =>
      'Something went wrong on our side. Please try again shortly.';

  @override
  String get errorUnauthorized => 'Please log in to continue.';

  @override
  String get errorUploadCancelled => 'Upload cancelled.';

  @override
  String get errorFileTooLarge => 'This file is too large.';

  @override
  String get errorWaitAMinute => 'a minute';

  @override
  String errorWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String errorWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String errorRateLimited(String wait) {
    return 'Too many tries. Please wait $wait and try again.';
  }

  @override
  String get errorInvalidCode =>
      'That code isn\'t right. Check the latest email from Street Zaika and try again.';

  @override
  String errorInvalidCodeTriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'That code isn\'t right. You have $count tries left.',
      one:
          'That code isn\'t right. You have 1 try left before you need a new code.',
    );
    return '$_temp0';
  }

  @override
  String get errorCodeExpired =>
      'That code has expired. Tap \"Resend code\" to get a new one.';

  @override
  String get errorTooManyAttempts =>
      'Too many wrong tries for this code. Tap \"Resend code\" to get a new one.';

  @override
  String get errorWeakPassword =>
      'Choose a stronger password: at least 8 characters with a letter and a digit.';

  @override
  String get errorEmailNotConfigured =>
      'We can\'t send emails right now. Please try again later, or write to us from Help & support.';

  @override
  String get errorEmailSendFailed =>
      'We couldn\'t send the email just now. Please try again in a moment.';

  @override
  String get errorEmailNotVerified => 'Please verify your email address first.';

  @override
  String get errorEmailInUse =>
      'An account already uses this email. Log in instead, or reset its password.';

  @override
  String get errorInvalidCredentials =>
      'That email and password don\'t match. Check for typos or reset your password.';

  @override
  String get errorInvalidPassword => 'Your current password isn\'t right.';

  @override
  String get errorAccountSuspended =>
      'This account has been suspended. Please contact Street Zaika support.';

  @override
  String get errorAlreadyVerified => 'Your email is already verified.';

  @override
  String get errorPaymentsNotConfigured =>
      'Payments aren\'t available right now. Please try again later.';

  @override
  String get errorPaymentProviderError =>
      'The payment service is having trouble. Please try again in a moment.';

  @override
  String get errorPremiumDisabled => 'Premium isn\'t available right now.';

  @override
  String get errorPremiumRequired =>
      'This is a Premium stall. Unlock Street Zaika Premium to rate it.';

  @override
  String get errorPaymentVerificationFailed =>
      'We couldn\'t confirm this payment. If money was taken, contact support with your payment ID.';

  @override
  String get errorUnsupportedMedia =>
      'This file type isn\'t supported. Use JPG, PNG, WebP, HEIC, MP4, MOV or WebM.';

  @override
  String get errorMediaLimit =>
      'This review already has the maximum number of photos or videos.';

  @override
  String get errorVideoTooLong => 'This video is too long.';

  @override
  String get errorMediaNotConfigured =>
      'Photos and videos can\'t be added right now. Please try again later.';

  @override
  String get errorMediaUploadFailed =>
      'We couldn\'t save this file. Please try again.';

  @override
  String errorWaitBeforeResend(String wait) {
    return 'We just sent a code. Please wait $wait before asking for another one.';
  }

  @override
  String get helpTitle => 'Help & support';

  @override
  String get helpFaqTitle => 'Frequently asked';

  @override
  String get helpFaqFindQ => 'How do you find these stalls?';

  @override
  String get helpFaqFindA =>
      'Our team maps stalls from public sources and field visits, and the community suggests hidden gems. Every suggestion is checked by a moderator before it goes live. Stalls with the Verified badge have been checked by the Street Zaika team.';

  @override
  String get helpFaqGemQ => 'What makes a stall a \"Hidden Gem\"?';

  @override
  String get helpFaqGemA =>
      'Hidden gems are much-loved local spots that rarely show up on big food apps — small carts, decades-old shops and neighbourhood favourites.';

  @override
  String get helpFaqPremiumQ => 'What is Street Zaika Premium?';

  @override
  String get helpFaqPremiumA =>
      'A pass that unlocks every Premium hidden gem — name, address and directions — and every food trail for a fixed number of days. You pay once with UPI; it never renews by itself, and buying again adds the days to your current pass. You need an account with a verified email.';

  @override
  String get helpFaqPremiumLabelQ => 'What does the \"Premium\" label mean?';

  @override
  String get helpFaqPremiumLabelA =>
      'Some hidden gems and food trails are part of Street Zaika Premium. They unlock automatically on accounts that have Premium — just log in.';

  @override
  String get helpFaqSuggestQ => 'I suggested a stall. When will it appear?';

  @override
  String get helpFaqSuggestA =>
      'Usually within a few days. You can follow the status under Profile → My suggestions.';

  @override
  String get helpFaqWrongQ => 'Something about a stall is wrong.';

  @override
  String get helpFaqWrongA =>
      'Open the stall, tap the ⋮ menu and choose \"Report a problem\". Our moderators will fix it.';

  @override
  String get helpFaqAccountQ => 'Do I need an account?';

  @override
  String get helpFaqAccountGuestA =>
      'No. You can browse, save stalls on your phone and even post reviews as a guest. An account keeps your saved list and reviews across devices.';

  @override
  String get helpFaqAccountA =>
      'Not to browse or save stalls on your phone. To post a review you need a free account, which also keeps your saved list across devices.';

  @override
  String get helpFaqVerifyQ => 'Why should I verify my email?';

  @override
  String get helpFaqVerifyA =>
      'Verifying proves the address is yours, so we can send you a code if you ever forget your password. Tap the \"Email not verified\" banner on your profile to get a 6-digit code.';

  @override
  String get helpFaqVerifyPremiumA =>
      'Verifying proves the address is yours, so we can send you a code if you ever forget your password — and it\'s needed to buy Premium. Tap the \"Email not verified\" banner on your profile to get a 6-digit code.';

  @override
  String get helpFaqForgotQ => 'I forgot my password.';

  @override
  String get helpFaqForgotA =>
      'On the Log in screen tap \"Forgot password?\" and enter your email. We\'ll send a 6-digit code to set a new password. For your security this logs your account out on all devices.';

  @override
  String get helpContactTitle => 'Contact us';

  @override
  String get helpReplyTime => 'We usually reply within a day.';

  @override
  String get helpYourName => 'Your name';

  @override
  String get helpTopicLabel => 'Topic';

  @override
  String get helpTopicGeneral => 'General question';

  @override
  String get helpTopicAccount => 'Account & login';

  @override
  String get helpTopicWrongInfo => 'Wrong stall information';

  @override
  String get helpTopicPartnership => 'Partnership';

  @override
  String get helpTopicBug => 'Bug report';

  @override
  String get helpTopicOther => 'Other';

  @override
  String get helpMessageLabel => 'How can we help?';

  @override
  String get helpMessageTooShort => 'Please write at least a sentence';

  @override
  String get helpSend => 'Send message';

  @override
  String get helpMessageSent => 'Message sent.';

  @override
  String helpOrEmail(String email) {
    return 'Or email $email';
  }

  @override
  String helpOrCall(String phone) {
    return 'Or call $phone';
  }

  @override
  String get aboutTitle => 'About';

  @override
  String aboutVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get aboutIntro =>
      'Street Zaika is a street-food compass for India. We map the carts, tapris and decades-old shops that locals swear by — and give the community a way to share the hidden gems that never make it onto big delivery apps.';

  @override
  String get aboutListings =>
      'Listings come from our own research and from community suggestions, which a moderator reviews before they go live. Stalls marked Verified have been checked by the Street Zaika team, and every rating and review comes from food lovers like you.';

  @override
  String get aboutWebsite => 'Visit our website';

  @override
  String aboutOnNetwork(String network) {
    return 'Street Zaika on $network';
  }

  @override
  String get aboutMapData => 'Map data © OpenStreetMap contributors';

  @override
  String get aboutLicences => 'Open-source licences';

  @override
  String get aboutMadeIn => 'Made with ❤️ and a lot of chai in Jaipur';

  @override
  String get premiumTitle => 'Street Zaika Premium';

  @override
  String get premiumHeroTagline => 'Every hidden gem and food trail, unlocked.';

  @override
  String get premiumUnavailableTitle => 'Premium isn\'t available right now';

  @override
  String get premiumUnavailableMessage =>
      'Every stall and food trail on Street Zaika is open to everyone at the moment.';

  @override
  String get premiumWhatsUnlocked => 'What\'s unlocked';

  @override
  String get premiumWhatYouGet => 'What you get';

  @override
  String get premiumAddMoreDays => 'Add more days';

  @override
  String get premiumChoosePass => 'Choose a pass';

  @override
  String get premiumCantBuy =>
      'Premium passes can\'t be bought right now. Please try again a little later.';

  @override
  String get premiumBuyAgainNote =>
      'Buying again adds the days to your current pass.';

  @override
  String get premiumHistory => 'History';

  @override
  String premiumHistoryEnds(String date) {
    return 'ends $date';
  }

  @override
  String get premiumStatusLoggedOut => 'Not logged in';

  @override
  String get premiumStatusLoggedOutSells =>
      'Log in to see your Premium status. You\'ll be asked to log in before paying.';

  @override
  String get premiumStatusLoggedOutBody => 'Log in to see your Premium status.';

  @override
  String get premiumStatusActive => 'Premium is active';

  @override
  String get premiumStatusActiveBody =>
      'Every hidden gem and food trail is unlocked.';

  @override
  String premiumStatusActiveUntil(String date) {
    return 'Unlocked until $date.';
  }

  @override
  String get premiumStatusNone => 'You don\'t have Premium yet';

  @override
  String get premiumStatusNoneBody =>
      'Pick a pass below — it starts as soon as you pay.';

  @override
  String get premiumStatusInactive => 'Premium isn\'t active on this account';

  @override
  String get premiumStatusInactiveBody =>
      'Premium content unlocks automatically when your account has Premium.';

  @override
  String get premiumAlreadyActive =>
      'Your account already has Premium — everything is unlocked.';

  @override
  String get premiumPassGone =>
      'That pass is no longer available. Please pick another one.';

  @override
  String get premiumWelcomeTitle => 'Welcome to Premium!';

  @override
  String get premiumWelcomeBody =>
      'Every hidden gem and food trail is now unlocked.';

  @override
  String premiumWelcomeBodyUntil(String date) {
    return 'Every hidden gem and food trail is unlocked until $date.';
  }

  @override
  String get premiumStartExploring => 'Start exploring';

  @override
  String premiumExtendsTo(String date) {
    return 'Extends Premium to $date';
  }

  @override
  String premiumUntil(String date) {
    return 'Premium until $date';
  }

  @override
  String get premiumPassDefaultName => 'Premium pass';

  @override
  String get premiumEventPurchased => 'Pass purchased';

  @override
  String get premiumEventGranted => 'Premium granted by Street Zaika';

  @override
  String get premiumEventExtended => 'Premium extended by Street Zaika';

  @override
  String get premiumEventEnded => 'Premium ended by Street Zaika';

  @override
  String get premiumEventUpdated => 'Premium updated';

  @override
  String get paywallUnavailable =>
      'This listing isn\'t available right now. Please check back later.';

  @override
  String get paywallUnlocking =>
      'Your account has Premium — this unlocks in a moment.';

  @override
  String get paywallStoreless =>
      'This is part of Street Zaika Premium. Premium hidden gems and food trails open automatically when your account has Premium.';

  @override
  String get paywallNotActive => 'Premium isn\'t active on this account.';

  @override
  String get paywallUnlockTitle => 'Unlock with Premium';

  @override
  String get paywallDefaultBenefit =>
      'A Premium pass opens every hidden gem — name, address and directions — and every food trail.';

  @override
  String get paywallAboutPremium => 'About Premium';

  @override
  String paymentPay(String price) {
    return 'Pay $price';
  }

  @override
  String paymentPayWithUpi(String price) {
    return 'Pay $price with UPI';
  }

  @override
  String get paymentOneTimeNote =>
      'One-time payment. Passes don\'t renew automatically.';

  @override
  String get paymentOneTimeUpiNote =>
      'One-time UPI payment. Passes don\'t renew automatically.';

  @override
  String get paymentCancelledShort => 'Payment cancelled.';

  @override
  String get paymentFailedShort =>
      'The payment didn\'t go through. Please try again.';

  @override
  String get paymentUnavailable =>
      'Payments aren\'t available right now. Please try again a little later.';

  @override
  String get paymentStartFailed =>
      'We couldn\'t start the payment. Nothing was charged — please try again.';

  @override
  String get paymentConfirmingTitle => 'Confirming your payment';

  @override
  String get paymentStillWaiting =>
      'We\'re still waiting to hear back about your payment. If you paid, Premium switches on by itself within a few minutes.';

  @override
  String get paymentCancelled =>
      'Payment cancelled. You haven\'t been charged.';

  @override
  String get paymentConnectionDropped =>
      'The connection dropped during payment. If money left your account, Premium switches on by itself within a few minutes — otherwise please try again.';

  @override
  String get paymentFailed =>
      'The payment didn\'t go through. No money was taken — please try again.';

  @override
  String get paymentNotConfirmed =>
      'We couldn\'t confirm this payment. If money left your account, Premium switches on by itself within a few minutes, or write to us from Help & support.';

  @override
  String get paymentConfirming =>
      'Payment received — we\'re confirming it. Premium switches on by itself within a few minutes.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsPushNotifications => 'Push notifications';

  @override
  String get settingsPushNotificationsHint =>
      'Announcements about new stalls and food trails. The in-app inbox always shows them.';

  @override
  String get settingsSearch => 'Search';

  @override
  String get settingsClearRecentSearches => 'Clear recent searches';

  @override
  String get settingsRecentSearchesCleared => 'Recent searches cleared';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsEditProfile => 'Edit profile';

  @override
  String get settingsChangePassword => 'Change password';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteAccountHint =>
      'Permanently remove your account and saved stalls';

  @override
  String get settingsAccountDeleted => 'Your account has been deleted';

  @override
  String get settingsDeleteDialogTitle => 'Delete your account?';

  @override
  String get settingsDeleteDialogBody =>
      'This permanently deletes your account and saved stalls. Your reviews stay up anonymously. This can\'t be undone.';

  @override
  String get settingsDeleteDialogConfirmHint => 'Type DELETE to confirm';

  @override
  String get settingsDeleteWrongPassword =>
      'That password isn\'t right. Your account was not deleted.';

  @override
  String get onboardingTitle1 => 'Find the stalls';

  @override
  String get onboardingHighlight1 => 'locals love';

  @override
  String get onboardingBody1 =>
      'Discover hidden street-food gems, legendary chaat corners and chai tapris the tourist apps miss.';

  @override
  String get onboardingTitle2 => 'Explore your city';

  @override
  String get onboardingHighlight2 => 'one bite at a time';

  @override
  String get onboardingBody2 =>
      'Browse by craving, see what\'s near you on the map and get walking directions in a tap.';

  @override
  String get onboardingTitle3 => 'Share your';

  @override
  String get onboardingHighlight3 => 'favourite spots';

  @override
  String get onboardingBody3 =>
      'Rate stalls, write reviews and suggest the hidden gems only you know about.';

  @override
  String get onboardingFindFoodNearMe => 'Find food near me';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingMaybeLater => 'Maybe later';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get timeJustNow => 'just now';

  @override
  String timeMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count d ago';
  }

  @override
  String priceFrom(String price) {
    return 'From $price';
  }

  @override
  String priceUpTo(String price) {
    return 'Up to $price';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get locationServicesOff =>
      'Location services are turned off. Enable them to see stalls near you.';

  @override
  String get locationDenied => 'Location permission was denied.';

  @override
  String get locationBlocked =>
      'Location is blocked for Street Zaika. Allow it from your phone settings.';

  @override
  String get locationUnavailable => 'We could not get your location right now.';

  @override
  String get locationCouldNotGet => 'Could not get your location';

  @override
  String get linkOpenFailed => 'Could not open the link';

  @override
  String get mapsOpenFailed => 'Could not open maps';

  @override
  String get callUnavailable => 'Calling is not available on this device';

  @override
  String noEmailApp(String address) {
    return 'No email app found. Write to $address';
  }

  @override
  String get vendorPremiumHiddenGem => 'Premium hidden gem';

  @override
  String get vendorUnnamed => 'Unnamed stall';

  @override
  String vendorNearLandmark(String landmark) {
    return 'Near $landmark';
  }

  @override
  String get reviewVendorGone => 'A stall that\'s no longer listed';

  @override
  String get submitTitle => 'Suggest a stall';

  @override
  String get submitIntro =>
      'Know a stall everyone should try? Tell us about it — our team verifies every suggestion before it goes live.';

  @override
  String get submitNameLabel => 'Stall name *';

  @override
  String get submitNameHint => 'e.g. Rawat Mishtan Bhandar';

  @override
  String get submitNameRequired => 'Enter the stall\'s name';

  @override
  String get submitCityLabel => 'City *';

  @override
  String get submitCityRequired => 'Choose a city';

  @override
  String get submitCityMissing => 'Choose the city the stall is in.';

  @override
  String get submitCategoryLabel => 'Category';

  @override
  String get submitChoose => 'Choose';

  @override
  String get submitCategoryOther => 'Other';

  @override
  String get submitSpecialLabel => 'What makes it special?';

  @override
  String get submitSpecialHint => 'What to order, the story, best time to go…';

  @override
  String get submitPriceLabel => 'Price per person';

  @override
  String submitPriceUnder(String price) {
    return 'Under $price';
  }

  @override
  String get submitAddressLabel => 'Address or landmark *';

  @override
  String get submitAddressHint => 'e.g. Near Hawa Mahal gate, Johari Bazaar';

  @override
  String get submitAddressRequired => 'Tell us where to find it';

  @override
  String get submitMapsLinkTitle => 'Have a Google Maps link?';

  @override
  String get submitMapsLinkHint => 'Paste the share link (optional)';

  @override
  String get submitRatingLabel => 'Your rating (optional)';

  @override
  String get submitAboutYou => 'About you (optional)';

  @override
  String get submitYourName => 'Your name';

  @override
  String get submitEmailHint => 'Email, so we can thank you';

  @override
  String get submitLoginToTrack => 'Log in to track your suggestions';

  @override
  String get submitSend => 'Submit suggestion';

  @override
  String submitPinnedAt(String coordinates) {
    return 'Pinned at $coordinates';
  }

  @override
  String get submitPinHint =>
      'Pin the exact spot — stalls with a pin get approved faster.';

  @override
  String get submitImHere => 'I\'m here';

  @override
  String get submitAdjust => 'Adjust';

  @override
  String get submitPickOnMap => 'Pick on map';

  @override
  String get submitThanksTitle => 'Thank you!';

  @override
  String get submitThanksBody =>
      'Your suggestion is with our team. Once verified, it will appear on the map for everyone.';

  @override
  String get submitTrack => 'Track my suggestions';

  @override
  String get submitAnother => 'Suggest another stall';

  @override
  String get submitBackHome => 'Back to home';

  @override
  String get locationPickerTitle => 'Pin the stall';

  @override
  String get locationPickerHint =>
      'Move the map so the pin sits exactly on the stall.';

  @override
  String get locationPickerMyLocation => 'My location';

  @override
  String get locationPickerConfirm => 'Confirm this spot';

  @override
  String get vendorDetailGone =>
      'This stall is no longer listed on Street Zaika.';

  @override
  String get vendorDetailLoadFailed => 'Something went wrong.';

  @override
  String get vendorDetailBack => 'Back';

  @override
  String get vendorDetailShare => 'Share';

  @override
  String get vendorDetailMore => 'More';

  @override
  String get vendorDetailReportListing => 'Report this listing';

  @override
  String get vendorDetailReportListingCta =>
      'Something wrong? Report this listing';

  @override
  String get vendorDetailAddressCopied => 'Address copied';

  @override
  String get vendorDetailCopyAddress => 'Copy address';

  @override
  String get vendorDetailReportProblem => 'Report a problem';

  @override
  String get vendorDetailMoreNearby => 'More stalls nearby';

  @override
  String get vendorDetailReview => 'Review';

  @override
  String get vendorDetailGetDirections => 'Get directions';

  @override
  String get vendorDetailDirections => 'Directions';

  @override
  String get vendorDetailCall => 'Call';

  @override
  String vendorDetailRatingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ratings',
      one: '1 rating',
    );
    return '$_temp0';
  }

  @override
  String get vendorDetailNewBeFirst =>
      'New on Street Zaika — be the first to review!';

  @override
  String get vendorDetailMustTry => 'Must try';

  @override
  String get vendorDetailHours => 'Hours';

  @override
  String vendorDetailClosedOn(String days) {
    return 'Closed: $days';
  }

  @override
  String get vendorDetailPrice => 'Price';

  @override
  String get vendorDetailAddress => 'Address';

  @override
  String get vendorDetailPhone => 'Phone';

  @override
  String get vendorDetailWebsite => 'Website';

  @override
  String get vendorDetailAbout => 'About';

  @override
  String get vendorDetailShowLess => 'Show less';

  @override
  String get vendorDetailReadMore => 'Read more';

  @override
  String get vendorDetailLocation => 'Location';

  @override
  String get vendorDetailOpenInMaps => 'Open in Maps';

  @override
  String get vendorDetailVideo => 'Watch this stall';

  @override
  String get vendorDetailWatchOnYoutube => 'Watch on YouTube';

  @override
  String get vendorDetailGooglePhotos => 'See photos on Google Maps';

  @override
  String get vendorDetailReviews => 'Reviews';

  @override
  String get vendorDetailWriteReview => 'Write a review';

  @override
  String get vendorDetailEditYours => 'Edit yours';

  @override
  String get vendorDetailNoReviews =>
      'No reviews yet. Tried it? Tell everyone what to order!';

  @override
  String get vendorDetailShowFewerReviews => 'Show fewer reviews';

  @override
  String vendorDetailShowAllReviews(int count) {
    return 'Show all $count reviews';
  }

  @override
  String get vendorDetailLockedHeading =>
      'Name, address & directions are Premium';

  @override
  String get vendorDetailYou => 'You';

  @override
  String get vendorSheetModeratorsNote => 'Our moderators review every report.';

  @override
  String get vendorSheetReasonSpam => 'Spam or advertising';

  @override
  String get vendorSheetReasonOffensive => 'Offensive or abusive';

  @override
  String get vendorSheetReasonFakeReview => 'Fake review';

  @override
  String get vendorSheetReasonNotAboutStall => 'Not about this stall';

  @override
  String get vendorSheetReasonClosed => 'Permanently closed';

  @override
  String get vendorSheetReasonWrongLocation => 'Wrong location on map';

  @override
  String get vendorSheetReasonWrongDetails =>
      'Wrong details (hours, price, menu)';

  @override
  String get vendorSheetReasonDuplicate => 'Duplicate listing';

  @override
  String get vendorSheetReasonInappropriate => 'Inappropriate content';

  @override
  String get vendorSheetReasonOther => 'Other';

  @override
  String get vendorSheetDetailsHint =>
      'Anything else we should know? (optional)';

  @override
  String get vendorSheetSend => 'Send report';

  @override
  String get vendorSheetReportThanks =>
      'Thanks for letting us know. Our moderators will review it.';

  @override
  String get reviewOptions => 'Review options';

  @override
  String get reviewEdit => 'Edit review';

  @override
  String get reviewDelete => 'Delete review';

  @override
  String get reviewReport => 'Report review';

  @override
  String get reviewReportThis => 'Report this review';

  @override
  String get reviewDeleteTitle => 'Delete your review?';

  @override
  String get reviewDeleteMessage =>
      'Your rating, comment, photos and video will be removed for good.';

  @override
  String get reviewDeleted => 'Your review was deleted';

  @override
  String get reviewUpdated => 'Your review was updated';

  @override
  String get reviewPosted => 'Thanks! Your review is live';

  @override
  String get reviewRating1 => 'Not great';

  @override
  String get reviewRating2 => 'Okay';

  @override
  String get reviewRating3 => 'Good';

  @override
  String get reviewRating4 => 'Really good';

  @override
  String get reviewRating5 => 'Must try!';

  @override
  String get reviewTapStars => 'Tap the stars to rate this stall.';

  @override
  String get reviewPremiumRequired =>
      'This hidden gem is part of Street Zaika Premium.';

  @override
  String get reviewAlreadyRatedToday =>
      'You\'ve already rated this stall today. Try again tomorrow.';

  @override
  String get reviewAccountSuspended =>
      'This account has been suspended, so it can\'t post reviews.';

  @override
  String get reviewStopUploadingTitle => 'Stop uploading?';

  @override
  String get reviewStopUploadingMessage =>
      'Your review is already posted. Files that haven\'t finished uploading won\'t be added.';

  @override
  String get reviewStop => 'Stop';

  @override
  String get reviewKeepUploading => 'Keep uploading';

  @override
  String get reviewRemovePhotoTitle => 'Remove this photo?';

  @override
  String get reviewRemoveVideoTitle => 'Remove this video?';

  @override
  String get reviewRemoveMediaMessage =>
      'It will be deleted from your review right away.';

  @override
  String get reviewRemove => 'Remove';

  @override
  String reviewRateTitle(String name) {
    return 'Rate $name';
  }

  @override
  String get reviewUpdateTitle => 'Update your review';

  @override
  String get reviewHowWasIt => 'How was your experience?';

  @override
  String get reviewTextHint =>
      'What should people order? How\'s the taste, hygiene, wait time?';

  @override
  String get reviewNameHint => 'Your name (optional)';

  @override
  String get reviewLogInToTrack => 'Log in to keep track of your reviews';

  @override
  String reviewUploadingProgress(int current, int total) {
    return 'Your review is posted. Uploading $current of $total…';
  }

  @override
  String get reviewPostedFilesMissing =>
      'Your review is posted, but some files aren\'t on it yet.';

  @override
  String get reviewPostedLogInAgain =>
      'Your review is posted. To add your files, log in again and edit your review.';

  @override
  String get reviewUploadAgain => 'Upload again';

  @override
  String get reviewFinishWithout => 'Finish without them';

  @override
  String get reviewDone => 'Done';

  @override
  String get reviewPost => 'Post review';

  @override
  String get reviewSaveChanges => 'Save changes';

  @override
  String get reviewLogInToAddMedia => 'Log in to add photos or video';

  @override
  String get mediaAdd => 'Add photos / video';

  @override
  String mediaVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String mediaCountSummary(
      int photoCount, int maxPhotos, int videoCount, int maxVideos) {
    String _temp0 = intl.Intl.pluralLogic(
      maxVideos,
      locale: localeName,
      other: '$maxVideos videos',
      one: '1 video',
    );
    return '$photoCount of $maxPhotos photos • $videoCount of $_temp0';
  }

  @override
  String mediaLimitsHint(int maxPhotos, String photoSize, String videos,
      String videoSize, int seconds) {
    return 'Up to $maxPhotos photos ($photoSize each) and $videos ($videoSize, $seconds seconds).';
  }

  @override
  String mediaRemovePhoto(int number) {
    return 'Remove photo $number';
  }

  @override
  String mediaRemoveVideo(int number) {
    return 'Remove video $number';
  }

  @override
  String mediaPhotoOnYourReview(int number) {
    return 'Photo $number on your review';
  }

  @override
  String mediaVideoOnYourReview(int number) {
    return 'Video $number on your review';
  }

  @override
  String mediaPhotoError(int number, String error) {
    return 'Photo $number: $error';
  }

  @override
  String mediaVideoError(int number, String error) {
    return 'Video $number: $error';
  }

  @override
  String get mediaChoosePhotos => 'Choose photos';

  @override
  String get mediaChooseVideo => 'Choose a video';

  @override
  String get mediaTakePhoto => 'Take a photo';

  @override
  String get mediaRecordVideo => 'Record a video';

  @override
  String get mediaNoMorePhotos => 'No more photos can be added';

  @override
  String get mediaNoMoreVideos => 'No more videos can be added';

  @override
  String mediaUpToMore(int count) {
    return 'Up to $count more';
  }

  @override
  String mediaUpToSeconds(int seconds) {
    return 'Up to $seconds seconds';
  }

  @override
  String get mediaStateReady => 'ready to upload';

  @override
  String mediaStateUploading(int percent) {
    return 'uploading, $percent percent';
  }

  @override
  String get mediaStateNotUploaded => 'not uploaded';

  @override
  String mediaPendingPhoto(int number, String state) {
    return 'Photo $number, $state';
  }

  @override
  String mediaPendingVideo(int number, String state) {
    return 'Video $number, $state';
  }

  @override
  String get mediaFinishing => 'Finishing';

  @override
  String get mediaNotUploaded => 'Not uploaded';

  @override
  String mediaTooManyPhotos(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A review can have up to $max photos, so $count were not added.',
      one: 'A review can have up to $max photos, so 1 was not added.',
    );
    return '$_temp0';
  }

  @override
  String mediaTooManyVideos(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'A review can have up to $max videos.',
      one: 'A review can have up to 1 video.',
    );
    return '$_temp0';
  }

  @override
  String get mediaFileGone =>
      'This file can\'t be read any more. Remove it and choose it again.';

  @override
  String mediaViewerPosition(int index, int total) {
    return '$index of $total';
  }

  @override
  String mediaPhotoBy(String name) {
    return 'Photo by $name';
  }

  @override
  String mediaVideoBy(String name) {
    return 'Video by $name';
  }

  @override
  String mediaPhotoNumberBy(int number, String name) {
    return 'Photo $number by $name';
  }

  @override
  String mediaVideoNumberBy(int number, String name) {
    return 'Video $number by $name';
  }

  @override
  String mediaPhotoByPosition(String name, int index, int total) {
    return 'Photo by $name, $index of $total';
  }

  @override
  String mediaVideoByPosition(String name, int index, int total) {
    return 'Video by $name, $index of $total';
  }

  @override
  String mediaRatingStars(String rating) {
    return '$rating out of 5 stars';
  }

  @override
  String get mediaPhotoLoadFailed => 'This photo couldn\'t be loaded.';

  @override
  String get mediaVideoPlayFailed => 'This video couldn\'t be played.';

  @override
  String get mediaPause => 'Pause';

  @override
  String get mediaPlay => 'Play';

  @override
  String get mediaProcessing => 'Processing';

  @override
  String get mediaCouldNotProcess => 'Couldn\'t process';

  @override
  String mediaThumbProcessing(String label) {
    return '$label, processing';
  }

  @override
  String mediaThumbFailed(String label) {
    return '$label, could not be processed';
  }

  @override
  String get mediaCustomerTitle => 'Customer photos & videos';

  @override
  String get mediaThisFile => 'This file';

  @override
  String get mediaCameraDenied =>
      'Allow camera access for Street Zaika in your phone\'s settings to use the camera.';

  @override
  String get mediaPhotosDenied =>
      'Allow photo access for Street Zaika in your phone\'s settings to choose files.';

  @override
  String get mediaNoCamera => 'No camera is available on this device.';

  @override
  String get mediaCameraFailed =>
      'The camera couldn\'t be opened. Please try again.';

  @override
  String get mediaPhotosFailed =>
      'Your photos couldn\'t be opened. Please try again.';

  @override
  String get mediaUnreadable =>
      'That file couldn\'t be read. Please choose another one.';

  @override
  String mediaUnsupportedType(String name) {
    return '$name isn\'t a supported type. Choose a JPG, PNG, WebP or HEIC photo, or an MP4, MOV or WebM video.';
  }

  @override
  String mediaPhotoTooLarge(String name, String size, String max) {
    return '$name is $size. Photos can be up to $max.';
  }

  @override
  String mediaVideoTooLarge(String name, String size, String max) {
    return '$name is $size. Videos can be up to $max.';
  }

  @override
  String mediaVideoTooLong(String name, int seconds, int max) {
    return '$name is $seconds seconds long. Videos can be up to $max seconds.';
  }
}
