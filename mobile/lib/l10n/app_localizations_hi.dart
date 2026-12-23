// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get authEmailLabel => 'ईमेल';

  @override
  String get authPasswordLabel => 'पासवर्ड';

  @override
  String get authFullNameLabel => 'पूरा नाम';

  @override
  String get authEnterName => 'अपना नाम डालें';

  @override
  String get authEnterEmail => 'अपना ईमेल डालें';

  @override
  String get authInvalidEmail => 'सही ईमेल पता डालें';

  @override
  String get authConfirmPassword => 'पासवर्ड दोबारा डालें';

  @override
  String get authPasswordsDontMatch => 'दोनों पासवर्ड मेल नहीं खाते';

  @override
  String get authCreateAccount => 'अकाउंट बनाएँ';

  @override
  String get authEnterCode => 'ईमेल में आया 6 अंकों का कोड डालें।';

  @override
  String get authCodeHelp =>
      'कोड 10 मिनट तक काम करता है। ईमेल नहीं मिल रहा? अपना स्पैम फ़ोल्डर देखें।';

  @override
  String get authCodeLabel => '6 अंकों का कोड';

  @override
  String get authPasteCode => 'कोड पेस्ट करें';

  @override
  String get authSending => 'भेजा जा रहा है…';

  @override
  String get authResendCode => 'कोड दोबारा भेजें';

  @override
  String authResendCodeIn(String time) {
    return '$time में कोड दोबारा भेजें';
  }

  @override
  String get passwordShow => 'पासवर्ड दिखाएँ';

  @override
  String get passwordHide => 'पासवर्ड छुपाएँ';

  @override
  String get passwordRuleLength => 'कम से कम 8 कैरेक्टर';

  @override
  String get passwordRuleLetter => 'कम से कम एक अक्षर (A–Z)';

  @override
  String get passwordRuleDigit => 'कम से कम एक अंक (0–9)';

  @override
  String get passwordTooShort => 'कम से कम 8 कैरेक्टर रखें';

  @override
  String get passwordNeedsLetterAndDigit => 'कम से कम एक अक्षर और एक अंक रखें';

  @override
  String get passwordCurrent => 'मौजूदा पासवर्ड';

  @override
  String get passwordEnterCurrent => 'अपना मौजूदा पासवर्ड डालें';

  @override
  String get passwordNew => 'नया पासवर्ड';

  @override
  String get passwordConfirmNew => 'नया पासवर्ड दोबारा डालें';

  @override
  String get passwordUpdate => 'पासवर्ड अपडेट करें';

  @override
  String get passwordChanged =>
      'पासवर्ड बदल गया। आपके बाकी डिवाइस से लॉग आउट कर दिया गया है।';

  @override
  String get passwordForgotCurrent => 'मौजूदा पासवर्ड भूल गए?';

  @override
  String get loginTitle => 'लॉग इन';

  @override
  String get loginSubtitle =>
      'फिर से स्वागत है! अपना फ़ूड ट्रेल जारी रखने के लिए लॉग इन करें।';

  @override
  String get loginSubtitleReview =>
      'अपने रिव्यू लिखने और संभालने के लिए लॉग इन करें।';

  @override
  String get loginSubtitleSaved =>
      'सेव किए स्टॉल हर डिवाइस पर पाने के लिए लॉग इन करें।';

  @override
  String get loginSubtitleSubmit =>
      'अपने सुझाए स्टॉल ट्रैक करने के लिए लॉग इन करें।';

  @override
  String get loginSubtitlePremium =>
      'इस डिवाइस पर Street Zaika प्रीमियम इस्तेमाल करने के लिए लॉग इन करें।';

  @override
  String get loginEnterPassword => 'अपना पासवर्ड डालें';

  @override
  String get loginPasswordUpdated =>
      'पासवर्ड बदल गया। नए पासवर्ड से लॉग इन करें।';

  @override
  String loginWelcomeBack(String name) {
    return 'फिर से स्वागत है, $name!';
  }

  @override
  String get loginWelcomeBackFoodie => 'फिर से स्वागत है, फ़ूडी!';

  @override
  String get loginNewHere => 'Street Zaika पर नए हैं?';

  @override
  String get registerTitle => 'अपना अकाउंट बनाएँ';

  @override
  String get registerSubtitle =>
      'स्टॉल सेव करें, रिव्यू लिखें और अपने सुझाए छुपे खज़ानों पर नज़र रखें।';

  @override
  String registerWelcome(String name) {
    return 'Street Zaika में आपका स्वागत है, $name!';
  }

  @override
  String registerLegal(String terms, String privacy) {
    return 'आगे बढ़कर आप हमारी $terms और $privacy से सहमत होते हैं।';
  }

  @override
  String get registerTerms => 'शर्तों';

  @override
  String get registerPrivacy => 'प्राइवेसी पॉलिसी';

  @override
  String get registerHaveAccount => 'पहले से अकाउंट है?';

  @override
  String get forgotTitle => 'पासवर्ड भूल गए?';

  @override
  String get forgotBody =>
      'अपने अकाउंट का ईमेल डालें। नया पासवर्ड सेट करने के लिए हम आपको 6 अंकों का कोड भेजेंगे।';

  @override
  String get forgotSendCode => 'कोड भेजें';

  @override
  String get forgotHaveCode => 'मेरे पास पहले से कोड है';

  @override
  String get resetTitle => 'नया पासवर्ड सेट करें';

  @override
  String resetEnterCode(String email) {
    return '$email पर भेजा गया 6 अंकों का कोड डालें और नया पासवर्ड चुनें।';
  }

  @override
  String resetCodeResent(String email) {
    return 'अगर $email से Street Zaika अकाउंट बना है, तो नया कोड भेजा जा रहा है।';
  }

  @override
  String get resetDoneTitle => 'पासवर्ड बदल गया';

  @override
  String get resetDoneBody =>
      'आपकी सुरक्षा के लिए हमने हर डिवाइस से आपका अकाउंट लॉग आउट कर दिया है। नए पासवर्ड से फिर से लॉग इन करें।';

  @override
  String get resetBackToLogin => 'लॉग इन पर वापस जाएँ';

  @override
  String get verifyTitle => 'अपना ईमेल वेरिफ़ाई करें';

  @override
  String verifyEnterCode(String email) {
    return '$email पर भेजा गया 6 अंकों का कोड डालें।';
  }

  @override
  String verifyNewCodeSent(String email) {
    return 'हमने $email पर नया कोड भेजा है।';
  }

  @override
  String get verifyNewCodeSentNoEmail => 'हमने आपके ईमेल पर नया कोड भेजा है।';

  @override
  String get verifyCodeSentToNewAddress =>
      'हमने आपके नए ईमेल पते पर कोड भेजा है।';

  @override
  String get verifyVerified => 'ईमेल वेरिफ़ाई हो गया। शुक्रिया!';

  @override
  String get verifyLoginTitle => 'ईमेल वेरिफ़ाई करने के लिए लॉग इन करें';

  @override
  String get verifyLoginMessage =>
      'वेरिफ़िकेशन कोड आपके Street Zaika अकाउंट से जुड़े होते हैं।';

  @override
  String get verifyAlreadyTitle => 'आपका ईमेल वेरिफ़ाइड है';

  @override
  String get verifyDone => 'हो गया';

  @override
  String get verifyButton => 'ईमेल वेरिफ़ाई करें';

  @override
  String get verifyChangeEmail => 'गलत ईमेल? बदलें';

  @override
  String get verifyLater => 'अभी नहीं, बाद में';

  @override
  String get profileTitle => 'प्रोफ़ाइल';

  @override
  String get profileYourActivity => 'आपकी एक्टिविटी';

  @override
  String get profileSuggestStallHint => 'मैप पर एक छुपा खज़ाना जोड़ें';

  @override
  String get profileSavedStalls => 'सेव किए स्टॉल';

  @override
  String get profilePreferences => 'आपकी पसंद';

  @override
  String get profileCity => 'शहर';

  @override
  String get profileSupport => 'सपोर्ट';

  @override
  String get profileShareApp => 'Street Zaika शेयर करें';

  @override
  String profileShareText(String url) {
    return 'Street Zaika पर अपने आस-पास का सबसे बढ़िया स्ट्रीट फ़ूड और छुपे खज़ाने खोजिए 🍢 $url';
  }

  @override
  String get profileRateApp => 'ऐप को रेटिंग दें';

  @override
  String get profileAbout => 'Street Zaika के बारे में';

  @override
  String get profilePrivacy => 'प्राइवेसी पॉलिसी';

  @override
  String get profileTerms => 'इस्तेमाल की शर्तें';

  @override
  String get profileLogOutTitle => 'लॉग आउट करें?';

  @override
  String get profileLogOutBody => 'आपके सेव किए स्टॉल आपके अकाउंट में रहेंगे।';

  @override
  String get profileLoggedOut => 'लॉग आउट हो गया';

  @override
  String profileMemberSince(String date) {
    return '$date से मेंबर';
  }

  @override
  String get profileStatSaved => 'सेव किए';

  @override
  String get profileStatReviews => 'रिव्यू';

  @override
  String get profileStatSuggestions => 'सुझाव';

  @override
  String get profileJoinTitle => 'Street Zaika परिवार से जुड़िए';

  @override
  String get profileJoinBody =>
      'सेव किए स्टॉल हर डिवाइस पर पाएँ, अपने नाम से रिव्यू लिखें और अपने सुझाए खज़ानों पर नज़र रखें।';

  @override
  String get profileSignUp => 'साइन अप करें';

  @override
  String get profileEmailNotVerified => 'ईमेल वेरिफ़ाई नहीं हुआ';

  @override
  String profileVerifyEmailHint(String email) {
    return '$email वेरिफ़ाई करें, ताकि आप कभी भी अपना पासवर्ड रीसेट कर सकें।';
  }

  @override
  String profileVerifyEmailHintPremium(String email) {
    return '$email वेरिफ़ाई करें, ताकि आप कभी भी पासवर्ड रीसेट कर सकें और प्रीमियम ले सकें।';
  }

  @override
  String get profilePremiumActive => 'प्रीमियम चालू है';

  @override
  String get profileGetPremium => 'प्रीमियम लें';

  @override
  String get profilePremiumAllUnlocked =>
      'हर छुपा खज़ाना और फ़ूड ट्रेल अनलॉक है';

  @override
  String profilePremiumUntil(String date) {
    return '$date तक अनलॉक';
  }

  @override
  String get profilePremiumPitch => 'हर छुपा खज़ाना और फ़ूड ट्रेल अनलॉक करें';

  @override
  String get profileEnterPasswordForEmail =>
      'ईमेल बदलने के लिए अपना मौजूदा पासवर्ड डालें';

  @override
  String get profileEmailCodeNote =>
      'नए पते को वेरिफ़ाई करने के लिए हम उस पर 6 अंकों का कोड भेजेंगे।';

  @override
  String get profilePhoneLabel => 'फ़ोन (ज़रूरी नहीं)';

  @override
  String get profileInvalidPhone => 'सही फ़ोन नंबर डालें';

  @override
  String get profileSaveChanges => 'बदलाव सेव करें';

  @override
  String get profileUpdated => 'प्रोफ़ाइल अपडेट हो गई';

  @override
  String get profileUpdatedVerify =>
      'प्रोफ़ाइल अपडेट हो गई। अब अपना नया ईमेल वेरिफ़ाई करें।';

  @override
  String get myReviewsTitle => 'मेरे रिव्यू';

  @override
  String get myReviewsEmptyTitle => 'अभी तक कोई रिव्यू नहीं';

  @override
  String get myReviewsEmptyMessage =>
      'हाल ही में कोई स्टॉल आज़माया? उसे रेटिंग देकर दूसरे खाने के शौकीनों की मदद करें।';

  @override
  String get myReviewsFindStall => 'स्टॉल खोजें';

  @override
  String get mySubmissionsTitle => 'मेरे सुझाव';

  @override
  String get mySubmissionsEmptyTitle => 'अभी तक कोई सुझाव नहीं';

  @override
  String get mySubmissionsEmptyMessage =>
      'कोई ऐसा स्टॉल जानते हैं जो मैप पर होना चाहिए? उसे सुझाएँ, हम उसे जाँच लेंगे।';

  @override
  String get mySubmissionsLive => 'मैप पर लाइव';

  @override
  String get mySubmissionsRejected => 'मंज़ूर नहीं हुआ';

  @override
  String get mySubmissionsPending => 'जाँच चल रही है';

  @override
  String mySubmissionsSuggested(String time) {
    return '$time सुझाया';
  }

  @override
  String mySubmissionsTeamNote(String note) {
    return 'हमारी टीम का नोट: $note';
  }

  @override
  String get shellHome => 'होम';

  @override
  String get shellExplore => 'एक्सप्लोर';

  @override
  String get shellMap => 'मैप';

  @override
  String get shellSaved => 'सेव किए';

  @override
  String get shellProfile => 'प्रोफ़ाइल';

  @override
  String get shellPageNotFound => 'पेज नहीं मिला';

  @override
  String get shellGoHome => 'होम पर जाएँ';

  @override
  String get splashTagline => 'आपके आस-पास का स्ट्रीट फ़ूड और छुपे खज़ाने';

  @override
  String get splashSlow =>
      'किचन गरम हो रहा है…\nपहली बार लोड होने में कुछ सेकंड लग सकते हैं।';

  @override
  String get splashCantReach => 'Street Zaika से कनेक्ट नहीं हो पा रहा';

  @override
  String get splashCouldNotLoadCities => 'शहर लोड नहीं हो पाए।';

  @override
  String get statusMaintenanceTitle => 'हम जल्द ही लौटेंगे';

  @override
  String get statusCheckAgain => 'फिर से देखें';

  @override
  String get statusUpdateTitle => 'अपडेट करने का समय';

  @override
  String get statusUpdateMessage =>
      'Street Zaika का यह वर्ज़न अब सपोर्ट नहीं होता। आगे बढ़ने के लिए कृपया अपडेट करें।';

  @override
  String get statusUpdateFromStore => 'अपने ऐप स्टोर से अपडेट करें';

  @override
  String get statusUpdateNow => 'अभी अपडेट करें';

  @override
  String get monitorUpdateTitle => 'नया वर्ज़न आ गया है';

  @override
  String monitorUpdateBody(String latest, String installed) {
    return 'Street Zaika $latest में कई सुधार हैं। आपके पास $installed है।';
  }

  @override
  String monitorUpdateFromStore(String store) {
    return 'जब आपको ठीक लगे, $store से अपडेट करें।';
  }

  @override
  String get monitorLater => 'बाद में';

  @override
  String get monitorUpdate => 'अपडेट करें';

  @override
  String get homeExploring => 'आपका शहर';

  @override
  String get homeChooseCity => 'शहर चुनें';

  @override
  String get homeHeadline => 'भूख लगी है? ढूँढिए अपना अगला';

  @override
  String get homeHeadlineHighlight => 'पसंदीदा स्ट्रीट ज़ायका।';

  @override
  String get homeSearchHint => 'कचौरी, चाय, लस्सी खोजें…';

  @override
  String get homeSearch => 'खोजें';

  @override
  String get homeCraving => 'आज क्या खाने का मन है?';

  @override
  String get homeHiddenGemsTitle => 'छुपे खज़ाने 💎';

  @override
  String get homeHiddenGemsSubtitle =>
      'लोकल लोगों के चहेते, टूरिस्ट की नज़र से दूर';

  @override
  String get homeHiddenGemsListTitle => 'छुपे खज़ाने';

  @override
  String homeMostLovedIn(String city) {
    return '$city में सबसे पसंदीदा';
  }

  @override
  String get homeMostLovedInYourCity => 'आपके शहर में सबसे पसंदीदा';

  @override
  String get homeMostLovedSubtitle =>
      'वो स्टॉल जिनके सबसे ज़्यादा रिव्यू आते हैं';

  @override
  String get homeMostLovedListTitle => 'सबसे पसंदीदा';

  @override
  String get homeFoodTrails => 'फ़ूड ट्रेल';

  @override
  String get homeFoodTrailsSubtitle => 'सबसे बढ़िया ज़ायकों की चुनी हुई सैर';

  @override
  String get homeCommunity => 'कम्युनिटी से ताज़ा';

  @override
  String get homeNoGemsTitle => 'अभी कोई छुपा खज़ाना नहीं';

  @override
  String get homeNoGemsMessage => 'इस शहर में सबसे पहले एक स्टॉल सुझाइए!';

  @override
  String get homeNearYou => 'आपके आस-पास';

  @override
  String get homeNearYouSubtitle => 'आपसे 5 km के अंदर';

  @override
  String get homeNothingNearbyTitle => 'आस-पास अभी कुछ मैप नहीं हुआ';

  @override
  String get homeNothingNearbyMessage =>
      'आपसे 5 km के अंदर हमने अभी कोई स्टॉल मैप नहीं किया है। कोई पता है? सुझाइए!';

  @override
  String get homeLocationSettings => 'सेटिंग्स';

  @override
  String get homeLocationEnable => 'चालू करें';

  @override
  String get homeNearbyPromptTitle => 'आपके आस-पास क्या पक रहा है?';

  @override
  String get homeNearbyPromptMessage =>
      'सबसे पास के स्टॉल देखने के लिए लोकेशन चालू करें।';

  @override
  String get homeNoStallsTitle => 'यहाँ अभी कोई स्टॉल नहीं';

  @override
  String get homeNoStallsMessage =>
      'हम अभी यह शहर मैप कर रहे हैं। शुरुआत के लिए एक स्टॉल सुझाएँ!';

  @override
  String homeTrailStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्टॉप',
      one: '$count स्टॉप',
    );
    return '$_temp0';
  }

  @override
  String homeTrailStopsToDiscover(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'खोजने के लिए $count स्टॉप',
      one: 'खोजने के लिए $count स्टॉप',
    );
    return '$_temp0';
  }

  @override
  String get homeTrailPremium => 'प्रीमियम फ़ूड ट्रेल';

  @override
  String get homeTrailStopsArePremium =>
      'ये स्टॉप Street Zaika प्रीमियम का हिस्सा हैं।';

  @override
  String get homeTrailStopsHeading => 'स्टॉप';

  @override
  String get homeKnowAGem => 'कोई छुपा खज़ाना पता है?';

  @override
  String get homeKnowAGemMessage =>
      'अपना पसंदीदा स्टॉल मैप पर जोड़ें और दूसरे खाने के शौकीनों को उसे ढूँढने में मदद करें।';

  @override
  String get exploreTitle => 'एक्सप्लोर';

  @override
  String exploreSubtitle(String city) {
    return '$city में हमारे मैप किए सभी स्टॉल';
  }

  @override
  String get exploreSubtitleYourCity => 'आपके शहर में हमारे मैप किए सभी स्टॉल';

  @override
  String get browserStallsTitle => 'स्टॉल';

  @override
  String get browserSortTopRated => 'टॉप रेटिंग';

  @override
  String get browserSortMostReviewed => 'सबसे ज़्यादा रिव्यू';

  @override
  String get browserSortNewest => 'सबसे नए';

  @override
  String get browserSortNearest => 'सबसे पास';

  @override
  String get browserLocationNeeded =>
      'दूरी के हिसाब से देखने के लिए लोकेशन चाहिए।';

  @override
  String get browserSearchHint => 'स्टॉल, डिश या इलाक़ा खोजें';

  @override
  String get browserClear => 'साफ़ करें';

  @override
  String get browserSearching => 'खोज रहे हैं…';

  @override
  String browserCountAllCities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सभी शहरों में $count स्टॉल',
      one: 'सभी शहरों में $count स्टॉल',
    );
    return '$_temp0';
  }

  @override
  String browserCountInCity(int count, String city) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$city में $count स्टॉल',
      one: '$city में $count स्टॉल',
    );
    return '$_temp0';
  }

  @override
  String browserCountInYourCity(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आपके शहर में $count स्टॉल',
      one: 'आपके शहर में $count स्टॉल',
    );
    return '$_temp0';
  }

  @override
  String get browserSort => 'क्रम बदलें';

  @override
  String get browserAllCities => 'सभी शहर';

  @override
  String get browserYourCity => 'आपका शहर';

  @override
  String get browserHiddenGems => 'छुपे खज़ाने';

  @override
  String get browserLocalLegends => 'मशहूर ठिकाने';

  @override
  String get browserNoStallsTitle => 'कोई स्टॉल नहीं मिला';

  @override
  String browserNoMatch(String query) {
    return '\"$query\" से कुछ नहीं मिला। कोई और डिश या इलाक़ा आज़माएँ — या हमें वो स्टॉल बताएँ जो यहाँ नहीं है।';
  }

  @override
  String get browserNoStallsMessage =>
      'कोई फ़िल्टर हटाकर देखें, या वो स्टॉल सुझाएँ जो यहाँ नहीं है।';

  @override
  String get browserSuggestStall => 'स्टॉल सुझाएँ';

  @override
  String get browserRecentSearches => 'हाल की खोजें';

  @override
  String get browserByCategory => 'कैटेगरी से देखें';

  @override
  String get mapTitle => 'मैप';

  @override
  String get mapLoadingStalls => 'स्टॉल लोड हो रहे हैं…';

  @override
  String mapStallCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'मैप पर $count स्टॉल',
      one: 'मैप पर $count स्टॉल',
    );
    return '$_temp0';
  }

  @override
  String get mapHiddenGemsOnly => 'सिर्फ़ छुपे खज़ाने';

  @override
  String get mapBackToCityCentre => 'शहर के बीच में वापस जाएँ';

  @override
  String get mapMyLocation => 'मेरी लोकेशन';

  @override
  String mapDistanceAway(String distance) {
    return '$distance दूर';
  }

  @override
  String get mapDirections => 'रास्ता';

  @override
  String get mapViewStall => 'स्टॉल देखें';

  @override
  String get savedTitle => 'सेव किए स्टॉल';

  @override
  String get savedSubtitleEmpty => 'आज़माने के लिए आपके चुने हुए स्टॉल';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आपकी लिस्ट में $count स्टॉल',
      one: 'आपकी लिस्ट में $count स्टॉल',
    );
    return '$_temp0';
  }

  @override
  String get savedLocalOnly =>
      'सिर्फ़ इस फ़ोन पर सेव हैं। सभी डिवाइस पर सुरक्षित रखने के लिए लॉग इन करें।';

  @override
  String get savedEmptyTitle => 'अभी कुछ सेव नहीं किया';

  @override
  String get savedEmptyMessage =>
      'आज़माने वाली जगहों की लिस्ट बनाने के लिए किसी भी स्टॉल पर दिल के निशान पर टैप करें।';

  @override
  String get savedExploreStalls => 'स्टॉल एक्सप्लोर करें';

  @override
  String get notificationsTitle => 'सूचनाएँ';

  @override
  String get notificationsEmptyTitle => 'आपने सब देख लिया';

  @override
  String get notificationsEmptyMessage =>
      'नए स्टॉल, फ़ूड ट्रेल और ऑफ़र की खबरें यहाँ दिखेंगी।';

  @override
  String get notificationsOpen => 'खोलें';

  @override
  String get cityPickerTitle => 'अपना शहर चुनें';

  @override
  String get cityPickerSubtitle =>
      'हम एक-एक शहर का स्ट्रीट फ़ूड मैप कर रहे हैं।';

  @override
  String cityPickerStalls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्टॉल',
      one: '$count स्टॉल',
    );
    return '$_temp0';
  }

  @override
  String get cityPickerComingSoon => 'जल्द आ रहा है';

  @override
  String cardSaved(String name) {
    return '$name सेव हो गया';
  }

  @override
  String get cardRemovedFromSaved => 'सेव किए स्टॉल से हटा दिया';

  @override
  String get cardRemoveFromSaved => 'सेव किए स्टॉल से हटाएँ';

  @override
  String get cardSave => 'सेव करें';

  @override
  String get cardUnlockWithPremium => 'प्रीमियम से अनलॉक करें';

  @override
  String get cardPremium => 'प्रीमियम';

  @override
  String get cardNew => 'नया';

  @override
  String get cardBadgeHiddenGem => 'छुपा खज़ाना';

  @override
  String get cardBadgeLocalLegend => 'मशहूर ठिकाना';

  @override
  String get cardBadgeVerified => 'वेरिफ़ाइड';

  @override
  String get widgetCouldNotLoad => 'यह लोड नहीं हो पाया';

  @override
  String widgetStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्टार',
      one: '$count स्टार',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'रद्द करें';

  @override
  String get commonClose => 'बंद करें';

  @override
  String get commonOk => 'ठीक है';

  @override
  String get commonDelete => 'डिलीट करें';

  @override
  String get commonSave => 'सेव करें';

  @override
  String get commonRetry => 'फिर से कोशिश करें';

  @override
  String get commonTryAgain => 'फिर से कोशिश करें';

  @override
  String get commonLogIn => 'लॉग इन करें';

  @override
  String get commonLogOut => 'लॉग आउट करें';

  @override
  String get commonSeeAll => 'सभी देखें';

  @override
  String get commonForgotPassword => 'पासवर्ड भूल गए?';

  @override
  String get commonYourPassword => 'आपका पासवर्ड';

  @override
  String get languagePhoneDefault => 'फ़ोन की भाषा';

  @override
  String get languageChoose => 'भाषा चुनें';

  @override
  String get languageLabel => 'भाषा';

  @override
  String get errorNetwork =>
      'Street Zaika से कनेक्ट नहीं हो पाया। अपना इंटरनेट कनेक्शन देखें।';

  @override
  String get errorTimeout =>
      'सर्वर जवाब देने में बहुत समय ले रहा है। कृपया फिर से कोशिश करें।';

  @override
  String get errorNotFound => 'आप जो ढूँढ रहे थे, वह हमें नहीं मिला।';

  @override
  String get errorServer =>
      'हमारी तरफ़ से कुछ गड़बड़ हो गई। कृपया थोड़ी देर में फिर से कोशिश करें।';

  @override
  String get errorUnauthorized => 'आगे बढ़ने के लिए कृपया लॉग इन करें।';

  @override
  String get errorUploadCancelled => 'अपलोड रद्द कर दिया गया।';

  @override
  String get errorFileTooLarge => 'यह फ़ाइल बहुत बड़ी है।';

  @override
  String get errorWaitAMinute => 'एक मिनट';

  @override
  String errorWaitSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेकंड',
      one: '$count सेकंड',
    );
    return '$_temp0';
  }

  @override
  String errorWaitMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मिनट',
      one: '$count मिनट',
    );
    return '$_temp0';
  }

  @override
  String errorRateLimited(String wait) {
    return 'बहुत ज़्यादा कोशिशें हो गईं। कृपया $wait रुककर फिर से कोशिश करें।';
  }

  @override
  String get errorInvalidCode =>
      'यह कोड सही नहीं है। Street Zaika का सबसे नया ईमेल देखें और फिर से कोशिश करें।';

  @override
  String errorInvalidCodeTriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'यह कोड सही नहीं है। आपके पास $count कोशिशें बची हैं।',
      one:
          'यह कोड सही नहीं है। नया कोड लेने से पहले आपके पास $count कोशिश बची है।',
    );
    return '$_temp0';
  }

  @override
  String get errorCodeExpired =>
      'इस कोड की समय-सीमा खत्म हो गई है। नया कोड पाने के लिए \"कोड दोबारा भेजें\" पर टैप करें।';

  @override
  String get errorTooManyAttempts =>
      'इस कोड के लिए बहुत ज़्यादा गलत कोशिशें हो गईं। नया कोड पाने के लिए \"कोड दोबारा भेजें\" पर टैप करें।';

  @override
  String get errorWeakPassword =>
      'मज़बूत पासवर्ड चुनें: कम से कम 8 अक्षर, जिनमें एक अक्षर और एक अंक हो।';

  @override
  String get errorEmailNotConfigured =>
      'अभी हम ईमेल नहीं भेज पा रहे हैं। कृपया बाद में कोशिश करें, या मदद और सपोर्ट से हमें लिखें।';

  @override
  String get errorEmailSendFailed =>
      'अभी ईमेल नहीं भेजा जा सका। कृपया थोड़ी देर में फिर से कोशिश करें।';

  @override
  String get errorEmailNotVerified => 'कृपया पहले अपना ईमेल पता वेरिफ़ाई करें।';

  @override
  String get errorEmailInUse =>
      'इस ईमेल से पहले से एक अकाउंट है। लॉग इन करें, या उसका पासवर्ड रीसेट करें।';

  @override
  String get errorInvalidCredentials =>
      'ईमेल और पासवर्ड मेल नहीं खाते। टाइपिंग की गलती देखें या पासवर्ड रीसेट करें।';

  @override
  String get errorInvalidPassword => 'आपका मौजूदा पासवर्ड सही नहीं है।';

  @override
  String get errorAccountSuspended =>
      'यह अकाउंट निलंबित कर दिया गया है। कृपया Street Zaika सपोर्ट से संपर्क करें।';

  @override
  String get errorAlreadyVerified => 'आपका ईमेल पहले से वेरिफ़ाई है।';

  @override
  String get errorPaymentsNotConfigured =>
      'अभी पेमेंट उपलब्ध नहीं है। कृपया बाद में कोशिश करें।';

  @override
  String get errorPaymentProviderError =>
      'पेमेंट सेवा में दिक्कत आ रही है। कृपया थोड़ी देर में फिर से कोशिश करें।';

  @override
  String get errorPremiumDisabled => 'अभी प्रीमियम उपलब्ध नहीं है।';

  @override
  String get errorPremiumRequired =>
      'यह प्रीमियम स्टॉल है। इसे रेटिंग देने के लिए Street Zaika प्रीमियम लें।';

  @override
  String get errorPaymentVerificationFailed =>
      'हम इस पेमेंट की पुष्टि नहीं कर पाए। अगर पैसे कट गए हैं, तो अपनी पेमेंट ID के साथ सपोर्ट से संपर्क करें।';

  @override
  String get errorUnsupportedMedia =>
      'यह फ़ाइल टाइप सपोर्ट नहीं है। JPG, PNG, WebP, HEIC, MP4, MOV या WebM इस्तेमाल करें।';

  @override
  String get errorMediaLimit =>
      'इस रिव्यू में पहले से ही ज़्यादा से ज़्यादा फ़ोटो या वीडियो हैं।';

  @override
  String get errorVideoTooLong => 'यह वीडियो बहुत लंबा है।';

  @override
  String get errorMediaNotConfigured =>
      'अभी फ़ोटो और वीडियो नहीं जोड़े जा सकते। कृपया बाद में कोशिश करें।';

  @override
  String get errorMediaUploadFailed =>
      'हम यह फ़ाइल सेव नहीं कर पाए। कृपया फिर से कोशिश करें।';

  @override
  String errorWaitBeforeResend(String wait) {
    return 'हमने अभी-अभी कोड भेजा है। दूसरा कोड माँगने से पहले कृपया $wait रुकें।';
  }

  @override
  String get helpTitle => 'मदद और सपोर्ट';

  @override
  String get helpFaqTitle => 'अक्सर पूछे जाने वाले सवाल';

  @override
  String get helpFaqFindQ => 'आप ये स्टॉल कैसे ढूँढते हैं?';

  @override
  String get helpFaqFindA =>
      'हमारी टीम सार्वजनिक जानकारी और खुद जाकर स्टॉल मैप पर जोड़ती है, और लोग छुपे खज़ाने सुझाते हैं। हर सुझाव लाइव होने से पहले एक मॉडरेटर जाँचता है। वेरिफ़ाइड बैज वाले स्टॉल Street Zaika टीम ने जाँचे हैं।';

  @override
  String get helpFaqGemQ => 'कोई स्टॉल \"छुपा खज़ाना\" कब कहलाता है?';

  @override
  String get helpFaqGemA =>
      'छुपे खज़ाने वो लोकल ठिकाने हैं जिन्हें लोग बहुत पसंद करते हैं, पर जो बड़े फ़ूड ऐप्स पर कम ही दिखते हैं — छोटे ठेले, दशकों पुरानी दुकानें और मोहल्ले के पसंदीदा ठिकाने।';

  @override
  String get helpFaqPremiumQ => 'Street Zaika प्रीमियम क्या है?';

  @override
  String get helpFaqPremiumA =>
      'एक पास, जो तय दिनों के लिए हर प्रीमियम छुपा खज़ाना — नाम, पता और रास्ता — और हर फ़ूड ट्रेल अनलॉक करता है। आप UPI से एक बार पेमेंट करते हैं; यह अपने-आप रिन्यू नहीं होता, और दोबारा खरीदने पर दिन आपके मौजूदा पास में जुड़ जाते हैं। इसके लिए वेरिफ़ाइड ईमेल वाला अकाउंट ज़रूरी है।';

  @override
  String get helpFaqPremiumLabelQ => '\"प्रीमियम\" लेबल का क्या मतलब है?';

  @override
  String get helpFaqPremiumLabelA =>
      'कुछ छुपे खज़ाने और फ़ूड ट्रेल Street Zaika प्रीमियम का हिस्सा हैं। जिन अकाउंट में प्रीमियम है, उन पर ये अपने-आप अनलॉक हो जाते हैं — बस लॉग इन करें।';

  @override
  String get helpFaqSuggestQ => 'मैंने एक स्टॉल सुझाया है। वह कब दिखेगा?';

  @override
  String get helpFaqSuggestA =>
      'आम तौर पर कुछ ही दिनों में। इसका स्टेटस आप प्रोफ़ाइल → मेरे सुझाव में देख सकते हैं।';

  @override
  String get helpFaqWrongQ => 'किसी स्टॉल की जानकारी गलत है।';

  @override
  String get helpFaqWrongA =>
      'स्टॉल खोलें, ⋮ मेन्यू पर टैप करें और \"समस्या की रिपोर्ट करें\" चुनें। हमारे मॉडरेटर इसे ठीक कर देंगे।';

  @override
  String get helpFaqAccountQ => 'क्या मुझे अकाउंट चाहिए?';

  @override
  String get helpFaqAccountGuestA =>
      'नहीं। आप बिना अकाउंट के स्टॉल देख सकते हैं, उन्हें अपने फ़ोन पर सेव कर सकते हैं और गेस्ट के तौर पर रिव्यू भी लिख सकते हैं। अकाउंट होने पर आपकी सेव लिस्ट और रिव्यू हर डिवाइस पर मिलते हैं।';

  @override
  String get helpFaqAccountA =>
      'स्टॉल देखने या फ़ोन पर सेव करने के लिए नहीं। रिव्यू लिखने के लिए एक फ़्री अकाउंट चाहिए, जिससे आपकी सेव लिस्ट भी हर डिवाइस पर मिलती है।';

  @override
  String get helpFaqVerifyQ => 'मुझे अपना ईमेल वेरिफ़ाई क्यों करना चाहिए?';

  @override
  String get helpFaqVerifyA =>
      'वेरिफ़ाई करने से पता चलता है कि ईमेल आपका ही है, ताकि पासवर्ड भूलने पर हम आपको कोड भेज सकें। 6 अंकों का कोड पाने के लिए अपनी प्रोफ़ाइल पर \"ईमेल वेरिफ़ाई नहीं हुआ\" बैनर पर टैप करें।';

  @override
  String get helpFaqVerifyPremiumA =>
      'वेरिफ़ाई करने से पता चलता है कि ईमेल आपका ही है, ताकि पासवर्ड भूलने पर हम आपको कोड भेज सकें — और प्रीमियम खरीदने के लिए भी यह ज़रूरी है। 6 अंकों का कोड पाने के लिए अपनी प्रोफ़ाइल पर \"ईमेल वेरिफ़ाई नहीं हुआ\" बैनर पर टैप करें।';

  @override
  String get helpFaqForgotQ => 'मुझे अपना पासवर्ड याद नहीं।';

  @override
  String get helpFaqForgotA =>
      'लॉग इन स्क्रीन पर \"पासवर्ड भूल गए?\" पर टैप करें और अपना ईमेल डालें। नया पासवर्ड सेट करने के लिए हम 6 अंकों का कोड भेजेंगे। आपकी सुरक्षा के लिए इससे आपका अकाउंट सभी डिवाइस से लॉग आउट हो जाता है।';

  @override
  String get helpContactTitle => 'हमसे संपर्क करें';

  @override
  String get helpReplyTime => 'हम आम तौर पर एक दिन में जवाब देते हैं।';

  @override
  String get helpYourName => 'आपका नाम';

  @override
  String get helpTopicLabel => 'विषय';

  @override
  String get helpTopicGeneral => 'आम सवाल';

  @override
  String get helpTopicAccount => 'अकाउंट और लॉग इन';

  @override
  String get helpTopicWrongInfo => 'स्टॉल की गलत जानकारी';

  @override
  String get helpTopicPartnership => 'पार्टनरशिप';

  @override
  String get helpTopicBug => 'बग रिपोर्ट';

  @override
  String get helpTopicOther => 'अन्य';

  @override
  String get helpMessageLabel => 'हम आपकी क्या मदद कर सकते हैं?';

  @override
  String get helpMessageTooShort => 'कृपया कम से कम एक वाक्य लिखें';

  @override
  String get helpSend => 'मैसेज भेजें';

  @override
  String get helpMessageSent => 'मैसेज भेज दिया गया।';

  @override
  String helpOrEmail(String email) {
    return 'या $email पर ईमेल करें';
  }

  @override
  String helpOrCall(String phone) {
    return 'या $phone पर कॉल करें';
  }

  @override
  String get aboutTitle => 'हमारे बारे में';

  @override
  String aboutVersion(String version, String build) {
    return 'वर्ज़न $version ($build)';
  }

  @override
  String get aboutIntro =>
      'Street Zaika भारत के स्ट्रीट फ़ूड का कंपास है। हम उन ठेलों, टपरियों और दशकों पुरानी दुकानों को मैप पर लाते हैं जिनके लोकल लोग दीवाने हैं — और लोगों को वो छुपे खज़ाने शेयर करने का ज़रिया देते हैं जो बड़े डिलीवरी ऐप्स तक कभी नहीं पहुँचते।';

  @override
  String get aboutListings =>
      'लिस्टिंग हमारी अपनी रिसर्च और लोगों के सुझावों से आती हैं, जिन्हें लाइव होने से पहले एक मॉडरेटर जाँचता है। वेरिफ़ाइड निशान वाले स्टॉल Street Zaika टीम ने जाँचे हैं, और हर रेटिंग और रिव्यू आप जैसे खाने के शौकीनों से आता है।';

  @override
  String get aboutWebsite => 'हमारी वेबसाइट देखें';

  @override
  String aboutOnNetwork(String network) {
    return '$network पर Street Zaika';
  }

  @override
  String get aboutMapData => 'मैप डेटा © OpenStreetMap contributors';

  @override
  String get aboutLicences => 'ओपन-सोर्स लाइसेंस';

  @override
  String get aboutMadeIn => 'जयपुर में ❤️ और ढेर सारी चाय के साथ बनाया गया';

  @override
  String get premiumTitle => 'Street Zaika प्रीमियम';

  @override
  String get premiumHeroTagline => 'हर छुपा खज़ाना और फ़ूड ट्रेल, अनलॉक।';

  @override
  String get premiumUnavailableTitle => 'अभी प्रीमियम उपलब्ध नहीं है';

  @override
  String get premiumUnavailableMessage =>
      'अभी Street Zaika का हर स्टॉल और फ़ूड ट्रेल सबके लिए खुला है।';

  @override
  String get premiumWhatsUnlocked => 'क्या-क्या अनलॉक है';

  @override
  String get premiumWhatYouGet => 'आपको क्या मिलेगा';

  @override
  String get premiumAddMoreDays => 'और दिन जोड़ें';

  @override
  String get premiumChoosePass => 'पास चुनें';

  @override
  String get premiumCantBuy =>
      'अभी प्रीमियम पास नहीं खरीदे जा सकते। कृपया थोड़ी देर बाद फिर से कोशिश करें।';

  @override
  String get premiumBuyAgainNote =>
      'दोबारा खरीदने पर दिन आपके मौजूदा पास में जुड़ जाते हैं।';

  @override
  String get premiumHistory => 'हिस्ट्री';

  @override
  String premiumHistoryEnds(String date) {
    return '$date को खत्म';
  }

  @override
  String get premiumStatusLoggedOut => 'लॉग इन नहीं हैं';

  @override
  String get premiumStatusLoggedOutSells =>
      'अपना प्रीमियम स्टेटस देखने के लिए लॉग इन करें। पेमेंट से पहले आपसे लॉग इन करने को कहा जाएगा।';

  @override
  String get premiumStatusLoggedOutBody =>
      'अपना प्रीमियम स्टेटस देखने के लिए लॉग इन करें।';

  @override
  String get premiumStatusActive => 'प्रीमियम चालू है';

  @override
  String get premiumStatusActiveBody =>
      'हर छुपा खज़ाना और फ़ूड ट्रेल अनलॉक है।';

  @override
  String premiumStatusActiveUntil(String date) {
    return '$date तक अनलॉक है।';
  }

  @override
  String get premiumStatusNone => 'आपके पास अभी प्रीमियम नहीं है';

  @override
  String get premiumStatusNoneBody =>
      'नीचे से कोई पास चुनें — पेमेंट होते ही यह शुरू हो जाएगा।';

  @override
  String get premiumStatusInactive => 'इस अकाउंट पर प्रीमियम चालू नहीं है';

  @override
  String get premiumStatusInactiveBody =>
      'आपके अकाउंट में प्रीमियम होने पर प्रीमियम कंटेंट अपने-आप अनलॉक हो जाता है।';

  @override
  String get premiumAlreadyActive =>
      'आपके अकाउंट में पहले से प्रीमियम है — सब कुछ अनलॉक है।';

  @override
  String get premiumPassGone =>
      'यह पास अब उपलब्ध नहीं है। कृपया कोई दूसरा पास चुनें।';

  @override
  String get premiumWelcomeTitle => 'प्रीमियम में आपका स्वागत है!';

  @override
  String get premiumWelcomeBody => 'अब हर छुपा खज़ाना और फ़ूड ट्रेल अनलॉक है।';

  @override
  String premiumWelcomeBodyUntil(String date) {
    return '$date तक हर छुपा खज़ाना और फ़ूड ट्रेल अनलॉक है।';
  }

  @override
  String get premiumStartExploring => 'खोजना शुरू करें';

  @override
  String premiumExtendsTo(String date) {
    return 'प्रीमियम $date तक बढ़ जाएगा';
  }

  @override
  String premiumUntil(String date) {
    return '$date तक प्रीमियम';
  }

  @override
  String get premiumPassDefaultName => 'प्रीमियम पास';

  @override
  String get premiumEventPurchased => 'पास खरीदा';

  @override
  String get premiumEventGranted => 'Street Zaika ने प्रीमियम दिया';

  @override
  String get premiumEventExtended => 'Street Zaika ने प्रीमियम बढ़ाया';

  @override
  String get premiumEventEnded => 'Street Zaika ने प्रीमियम खत्म किया';

  @override
  String get premiumEventUpdated => 'प्रीमियम अपडेट हुआ';

  @override
  String get paywallUnavailable =>
      'यह लिस्टिंग अभी उपलब्ध नहीं है। कृपया बाद में देखें।';

  @override
  String get paywallUnlocking =>
      'आपके अकाउंट में प्रीमियम है — यह कुछ ही पल में अनलॉक हो जाएगा।';

  @override
  String get paywallStoreless =>
      'यह Street Zaika प्रीमियम का हिस्सा है। आपके अकाउंट में प्रीमियम होने पर प्रीमियम छुपे खज़ाने और फ़ूड ट्रेल अपने-आप खुल जाते हैं।';

  @override
  String get paywallNotActive => 'इस अकाउंट पर प्रीमियम चालू नहीं है।';

  @override
  String get paywallUnlockTitle => 'प्रीमियम से अनलॉक करें';

  @override
  String get paywallDefaultBenefit =>
      'प्रीमियम पास से हर छुपा खज़ाना — नाम, पता और रास्ता — और हर फ़ूड ट्रेल खुल जाता है।';

  @override
  String get paywallAboutPremium => 'प्रीमियम के बारे में';

  @override
  String paymentPay(String price) {
    return '$price पे करें';
  }

  @override
  String paymentPayWithUpi(String price) {
    return 'UPI से $price पे करें';
  }

  @override
  String get paymentOneTimeNote =>
      'एक बार का पेमेंट। पास अपने-आप रिन्यू नहीं होते।';

  @override
  String get paymentOneTimeUpiNote =>
      'एक बार का UPI पेमेंट। पास अपने-आप रिन्यू नहीं होते।';

  @override
  String get paymentCancelledShort => 'पेमेंट रद्द हो गया।';

  @override
  String get paymentFailedShort =>
      'पेमेंट नहीं हो पाया। कृपया फिर से कोशिश करें।';

  @override
  String get paymentUnavailable =>
      'अभी पेमेंट उपलब्ध नहीं है। कृपया थोड़ी देर बाद फिर से कोशिश करें।';

  @override
  String get paymentStartFailed =>
      'पेमेंट शुरू नहीं हो पाया। कोई पैसा नहीं कटा — कृपया फिर से कोशिश करें।';

  @override
  String get paymentConfirmingTitle => 'आपके पेमेंट की पुष्टि हो रही है';

  @override
  String get paymentStillWaiting =>
      'हम अभी आपके पेमेंट की जानकारी का इंतज़ार कर रहे हैं। अगर आपने पेमेंट कर दिया है, तो कुछ ही मिनटों में प्रीमियम अपने-आप चालू हो जाएगा।';

  @override
  String get paymentCancelled =>
      'पेमेंट रद्द हो गया। आपसे कोई पैसा नहीं लिया गया।';

  @override
  String get paymentConnectionDropped =>
      'पेमेंट के दौरान कनेक्शन टूट गया। अगर पैसे कट गए हैं, तो कुछ ही मिनटों में प्रीमियम अपने-आप चालू हो जाएगा — वरना कृपया फिर से कोशिश करें।';

  @override
  String get paymentFailed =>
      'पेमेंट नहीं हो पाया। कोई पैसा नहीं कटा — कृपया फिर से कोशिश करें।';

  @override
  String get paymentNotConfirmed =>
      'हम इस पेमेंट की पुष्टि नहीं कर पाए। अगर पैसे कट गए हैं, तो कुछ ही मिनटों में प्रीमियम अपने-आप चालू हो जाएगा, या मदद और सपोर्ट से हमें लिखें।';

  @override
  String get paymentConfirming =>
      'पेमेंट मिल गया — हम इसकी पुष्टि कर रहे हैं। कुछ ही मिनटों में प्रीमियम अपने-आप चालू हो जाएगा।';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsAppearance => 'थीम';

  @override
  String get settingsThemeSystem => 'सिस्टम';

  @override
  String get settingsThemeLight => 'लाइट';

  @override
  String get settingsThemeDark => 'डार्क';

  @override
  String get settingsNotifications => 'सूचनाएँ';

  @override
  String get settingsPushNotifications => 'पुश सूचनाएँ';

  @override
  String get settingsPushNotificationsHint =>
      'नए स्टॉल और फ़ूड ट्रेल की खबरें। ऐप के इनबॉक्स में ये हमेशा दिखती हैं।';

  @override
  String get settingsSearch => 'खोज';

  @override
  String get settingsClearRecentSearches => 'हाल की खोजें मिटाएँ';

  @override
  String get settingsRecentSearchesCleared => 'हाल की खोजें मिटा दी गईं';

  @override
  String get settingsAccount => 'अकाउंट';

  @override
  String get settingsEditProfile => 'प्रोफ़ाइल बदलें';

  @override
  String get settingsChangePassword => 'पासवर्ड बदलें';

  @override
  String get settingsDeleteAccount => 'अकाउंट डिलीट करें';

  @override
  String get settingsDeleteAccountHint =>
      'अपना अकाउंट और सेव किए स्टॉल हमेशा के लिए हटाएँ';

  @override
  String get settingsAccountDeleted => 'आपका अकाउंट डिलीट कर दिया गया है';

  @override
  String get settingsDeleteDialogTitle => 'अपना अकाउंट डिलीट करें?';

  @override
  String get settingsDeleteDialogBody =>
      'इससे आपका अकाउंट और सेव किए स्टॉल हमेशा के लिए डिलीट हो जाएँगे। आपके रिव्यू बिना नाम के दिखते रहेंगे। इसे वापस नहीं किया जा सकता।';

  @override
  String get settingsDeleteDialogConfirmHint =>
      'पक्का करने के लिए DELETE टाइप करें';

  @override
  String get settingsDeleteWrongPassword =>
      'यह पासवर्ड सही नहीं है। आपका अकाउंट डिलीट नहीं हुआ।';

  @override
  String get onboardingTitle1 => 'ढूँढिए वो स्टॉल';

  @override
  String get onboardingHighlight1 => 'जो लोकल लोगों को पसंद हैं';

  @override
  String get onboardingBody1 =>
      'छुपे हुए स्ट्रीट-फ़ूड ठिकाने, मशहूर चाट कॉर्नर और चाय की टपरियाँ खोजिए, जो टूरिस्ट ऐप्स में नहीं मिलतीं।';

  @override
  String get onboardingTitle2 => 'अपना शहर घूमिए';

  @override
  String get onboardingHighlight2 => 'हर निवाले के साथ';

  @override
  String get onboardingBody2 =>
      'जिस चीज़ का मन हो, वो खोजिए, मैप पर देखिए क्या पास में है और एक टैप में पैदल रास्ता पाइए।';

  @override
  String get onboardingTitle3 => 'शेयर कीजिए अपने';

  @override
  String get onboardingHighlight3 => 'पसंदीदा ठिकाने';

  @override
  String get onboardingBody3 =>
      'स्टॉल को रेटिंग दीजिए, रिव्यू लिखिए और वो छुपे खज़ाने बताइए जो सिर्फ़ आप जानते हैं।';

  @override
  String get onboardingFindFoodNearMe => 'मेरे पास खाना ढूँढें';

  @override
  String get onboardingNext => 'आगे';

  @override
  String get onboardingMaybeLater => 'बाद में';

  @override
  String get onboardingSkip => 'छोड़ें';

  @override
  String get timeJustNow => 'अभी-अभी';

  @override
  String timeMinutesAgo(int count) {
    return '$count मिनट पहले';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count घंटे पहले';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count दिन पहले';
  }

  @override
  String priceFrom(String price) {
    return '$price से शुरू';
  }

  @override
  String priceUpTo(String price) {
    return '$price तक';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '$count दिन',
    );
    return '$_temp0';
  }

  @override
  String get locationServicesOff =>
      'लोकेशन सर्विस बंद है। पास के स्टॉल देखने के लिए इसे चालू करें।';

  @override
  String get locationDenied => 'लोकेशन की अनुमति नहीं मिली।';

  @override
  String get locationBlocked =>
      'Street Zaika के लिए लोकेशन ब्लॉक है। फ़ोन की सेटिंग्स से इसकी अनुमति दें।';

  @override
  String get locationUnavailable => 'अभी आपकी लोकेशन नहीं मिल पाई।';

  @override
  String get locationCouldNotGet => 'आपकी लोकेशन नहीं मिल पाई';

  @override
  String get linkOpenFailed => 'लिंक नहीं खुल पाया';

  @override
  String get mapsOpenFailed => 'मैप नहीं खुल पाया';

  @override
  String get callUnavailable => 'इस डिवाइस पर कॉल नहीं हो सकती';

  @override
  String noEmailApp(String address) {
    return 'कोई ईमेल ऐप नहीं मिला। $address पर लिखें';
  }

  @override
  String get vendorPremiumHiddenGem => 'प्रीमियम छुपा खज़ाना';

  @override
  String get vendorUnnamed => 'बिना नाम का स्टॉल';

  @override
  String vendorNearLandmark(String landmark) {
    return '$landmark के पास';
  }

  @override
  String get reviewVendorGone => 'ऐसा स्टॉल जो अब लिस्ट में नहीं है';

  @override
  String get submitTitle => 'स्टॉल सुझाएँ';

  @override
  String get submitIntro =>
      'कोई ऐसा स्टॉल जानते हैं जहाँ सबको जाना चाहिए? हमें बताइए — हर सुझाव लाइव होने से पहले हमारी टीम उसे जाँचती है।';

  @override
  String get submitNameLabel => 'स्टॉल का नाम *';

  @override
  String get submitNameHint => 'जैसे: रावत मिष्ठान भंडार';

  @override
  String get submitNameRequired => 'स्टॉल का नाम डालें';

  @override
  String get submitCityLabel => 'शहर *';

  @override
  String get submitCityRequired => 'शहर चुनें';

  @override
  String get submitCityMissing => 'स्टॉल जिस शहर में है, वह चुनें।';

  @override
  String get submitCategoryLabel => 'कैटेगरी';

  @override
  String get submitChoose => 'चुनें';

  @override
  String get submitCategoryOther => 'अन्य';

  @override
  String get submitSpecialLabel => 'इसमें ख़ास क्या है?';

  @override
  String get submitSpecialHint =>
      'क्या ऑर्डर करें, इसकी कहानी, जाने का सही समय…';

  @override
  String get submitPriceLabel => 'प्रति व्यक्ति कीमत';

  @override
  String submitPriceUnder(String price) {
    return '$price से कम';
  }

  @override
  String get submitAddressLabel => 'पता या लैंडमार्क *';

  @override
  String get submitAddressHint => 'जैसे: हवा महल गेट के पास, जौहरी बाज़ार';

  @override
  String get submitAddressRequired => 'बताएँ कि यह कहाँ मिलेगा';

  @override
  String get submitMapsLinkTitle => 'Google Maps लिंक है?';

  @override
  String get submitMapsLinkHint => 'शेयर लिंक पेस्ट करें (ज़रूरी नहीं)';

  @override
  String get submitRatingLabel => 'आपकी रेटिंग (ज़रूरी नहीं)';

  @override
  String get submitAboutYou => 'आपके बारे में (ज़रूरी नहीं)';

  @override
  String get submitYourName => 'आपका नाम';

  @override
  String get submitEmailHint => 'ईमेल, ताकि हम आपको शुक्रिया कह सकें';

  @override
  String get submitLoginToTrack => 'अपने सुझाव ट्रैक करने के लिए लॉग इन करें';

  @override
  String get submitSend => 'सुझाव भेजें';

  @override
  String submitPinnedAt(String coordinates) {
    return 'यहाँ पिन किया: $coordinates';
  }

  @override
  String get submitPinHint =>
      'सही जगह पिन करें — पिन वाले स्टॉल जल्दी मंज़ूर होते हैं।';

  @override
  String get submitImHere => 'मैं यहीं हूँ';

  @override
  String get submitAdjust => 'बदलें';

  @override
  String get submitPickOnMap => 'मैप पर चुनें';

  @override
  String get submitThanksTitle => 'शुक्रिया!';

  @override
  String get submitThanksBody =>
      'आपका सुझाव हमारी टीम के पास पहुँच गया है। जाँच के बाद यह सबके लिए मैप पर दिखेगा।';

  @override
  String get submitTrack => 'मेरे सुझाव ट्रैक करें';

  @override
  String get submitAnother => 'एक और स्टॉल सुझाएँ';

  @override
  String get submitBackHome => 'होम पर वापस जाएँ';

  @override
  String get locationPickerTitle => 'स्टॉल पिन करें';

  @override
  String get locationPickerHint =>
      'मैप को खिसकाएँ ताकि पिन ठीक स्टॉल के ऊपर आ जाए।';

  @override
  String get locationPickerMyLocation => 'मेरी लोकेशन';

  @override
  String get locationPickerConfirm => 'यही जगह चुनें';

  @override
  String get vendorDetailGone => 'यह स्टॉल अब Street Zaika पर लिस्ट नहीं है।';

  @override
  String get vendorDetailLoadFailed => 'कुछ गड़बड़ हो गई।';

  @override
  String get vendorDetailBack => 'वापस';

  @override
  String get vendorDetailShare => 'शेयर करें';

  @override
  String get vendorDetailMore => 'और विकल्प';

  @override
  String get vendorDetailReportListing => 'इस लिस्टिंग की रिपोर्ट करें';

  @override
  String get vendorDetailReportListingCta =>
      'कुछ गलत है? इस लिस्टिंग की रिपोर्ट करें';

  @override
  String get vendorDetailAddressCopied => 'पता कॉपी हो गया';

  @override
  String get vendorDetailCopyAddress => 'पता कॉपी करें';

  @override
  String get vendorDetailReportProblem => 'समस्या की रिपोर्ट करें';

  @override
  String get vendorDetailMoreNearby => 'आस-पास के और स्टॉल';

  @override
  String get vendorDetailReview => 'रिव्यू लिखें';

  @override
  String get vendorDetailGetDirections => 'रास्ता देखें';

  @override
  String get vendorDetailDirections => 'रास्ता';

  @override
  String get vendorDetailCall => 'कॉल करें';

  @override
  String vendorDetailRatingCount(int count) {
    return '$count रेटिंग';
  }

  @override
  String get vendorDetailNewBeFirst =>
      'Street Zaika पर नया है — सबसे पहले रिव्यू आप लिखिए!';

  @override
  String get vendorDetailMustTry => 'ज़रूर चखें';

  @override
  String get vendorDetailHours => 'समय';

  @override
  String vendorDetailClosedOn(String days) {
    return 'बंद: $days';
  }

  @override
  String get vendorDetailPrice => 'कीमत';

  @override
  String get vendorDetailAddress => 'पता';

  @override
  String get vendorDetailPhone => 'फ़ोन';

  @override
  String get vendorDetailWebsite => 'वेबसाइट';

  @override
  String get vendorDetailAbout => 'जानकारी';

  @override
  String get vendorDetailShowLess => 'कम दिखाएँ';

  @override
  String get vendorDetailReadMore => 'और पढ़ें';

  @override
  String get vendorDetailLocation => 'लोकेशन';

  @override
  String get vendorDetailOpenInMaps => 'मैप में खोलें';

  @override
  String get vendorDetailVideo => 'इस स्टॉल का वीडियो देखें';

  @override
  String get vendorDetailWatchOnYoutube => 'YouTube पर देखें';

  @override
  String get vendorDetailGooglePhotos => 'Google Maps पर फ़ोटो देखें';

  @override
  String get vendorDetailReviews => 'रिव्यू';

  @override
  String get vendorDetailWriteReview => 'रिव्यू लिखें';

  @override
  String get vendorDetailEditYours => 'अपना रिव्यू बदलें';

  @override
  String get vendorDetailNoReviews =>
      'अभी तक कोई रिव्यू नहीं। खाकर देखा है? सबको बताइए क्या ऑर्डर करें!';

  @override
  String get vendorDetailShowFewerReviews => 'कम रिव्यू दिखाएँ';

  @override
  String vendorDetailShowAllReviews(int count) {
    return 'सभी $count रिव्यू देखें';
  }

  @override
  String get vendorDetailLockedHeading =>
      'नाम, पता और रास्ता प्रीमियम में मिलेंगे';

  @override
  String get vendorDetailYou => 'आप';

  @override
  String get vendorSheetModeratorsNote => 'हमारे मॉडरेटर हर रिपोर्ट देखते हैं।';

  @override
  String get vendorSheetReasonSpam => 'स्पैम या विज्ञापन';

  @override
  String get vendorSheetReasonOffensive => 'आपत्तिजनक या गाली-गलौज वाला';

  @override
  String get vendorSheetReasonFakeReview => 'नकली रिव्यू';

  @override
  String get vendorSheetReasonNotAboutStall => 'इस स्टॉल के बारे में नहीं है';

  @override
  String get vendorSheetReasonClosed => 'हमेशा के लिए बंद हो गया';

  @override
  String get vendorSheetReasonWrongLocation => 'मैप पर गलत लोकेशन';

  @override
  String get vendorSheetReasonWrongDetails => 'गलत जानकारी (समय, कीमत, मेन्यू)';

  @override
  String get vendorSheetReasonDuplicate => 'डुप्लिकेट लिस्टिंग';

  @override
  String get vendorSheetReasonInappropriate => 'आपत्तिजनक कंटेंट';

  @override
  String get vendorSheetReasonOther => 'कुछ और';

  @override
  String get vendorSheetDetailsHint => 'कुछ और बताना चाहते हैं? (ज़रूरी नहीं)';

  @override
  String get vendorSheetSend => 'रिपोर्ट भेजें';

  @override
  String get vendorSheetReportThanks =>
      'बताने के लिए शुक्रिया। हमारे मॉडरेटर इसे देखेंगे।';

  @override
  String get reviewOptions => 'रिव्यू के विकल्प';

  @override
  String get reviewEdit => 'रिव्यू बदलें';

  @override
  String get reviewDelete => 'रिव्यू डिलीट करें';

  @override
  String get reviewReport => 'रिव्यू की रिपोर्ट करें';

  @override
  String get reviewReportThis => 'इस रिव्यू की रिपोर्ट करें';

  @override
  String get reviewDeleteTitle => 'अपना रिव्यू डिलीट करें?';

  @override
  String get reviewDeleteMessage =>
      'आपकी रेटिंग, कमेंट, फ़ोटो और वीडियो हमेशा के लिए हट जाएँगे।';

  @override
  String get reviewDeleted => 'आपका रिव्यू डिलीट हो गया';

  @override
  String get reviewUpdated => 'आपका रिव्यू अपडेट हो गया';

  @override
  String get reviewPosted => 'शुक्रिया! आपका रिव्यू पोस्ट हो गया';

  @override
  String get reviewRating1 => 'ख़ास नहीं';

  @override
  String get reviewRating2 => 'ठीक-ठाक';

  @override
  String get reviewRating3 => 'अच्छा';

  @override
  String get reviewRating4 => 'बहुत अच्छा';

  @override
  String get reviewRating5 => 'ज़रूर चखें!';

  @override
  String get reviewTapStars =>
      'इस स्टॉल को रेटिंग देने के लिए स्टार पर टैप करें।';

  @override
  String get reviewPremiumRequired =>
      'यह छुपा खज़ाना Street Zaika प्रीमियम का हिस्सा है।';

  @override
  String get reviewAlreadyRatedToday =>
      'आप आज इस स्टॉल को रेटिंग दे चुके हैं। कल फिर से कोशिश करें।';

  @override
  String get reviewAccountSuspended =>
      'यह अकाउंट निलंबित है, इसलिए इससे रिव्यू पोस्ट नहीं हो सकते।';

  @override
  String get reviewStopUploadingTitle => 'अपलोड रोकें?';

  @override
  String get reviewStopUploadingMessage =>
      'आपका रिव्यू पोस्ट हो चुका है। जो फ़ाइलें पूरी अपलोड नहीं हुईं, वे नहीं जुड़ेंगी।';

  @override
  String get reviewStop => 'रोकें';

  @override
  String get reviewKeepUploading => 'अपलोड जारी रखें';

  @override
  String get reviewRemovePhotoTitle => 'यह फ़ोटो हटाएँ?';

  @override
  String get reviewRemoveVideoTitle => 'यह वीडियो हटाएँ?';

  @override
  String get reviewRemoveMediaMessage =>
      'इसे आपके रिव्यू से तुरंत डिलीट कर दिया जाएगा।';

  @override
  String get reviewRemove => 'हटाएँ';

  @override
  String reviewRateTitle(String name) {
    return '$name को रेटिंग दें';
  }

  @override
  String get reviewUpdateTitle => 'अपना रिव्यू अपडेट करें';

  @override
  String get reviewHowWasIt => 'आपका अनुभव कैसा रहा?';

  @override
  String get reviewTextHint =>
      'लोग क्या ऑर्डर करें? स्वाद, साफ़-सफ़ाई और इंतज़ार कैसा है?';

  @override
  String get reviewNameHint => 'आपका नाम (ज़रूरी नहीं)';

  @override
  String get reviewLogInToTrack =>
      'अपने सारे रिव्यू एक जगह देखने के लिए लॉग इन करें';

  @override
  String reviewUploadingProgress(int current, int total) {
    return 'आपका रिव्यू पोस्ट हो गया। $total में से $current फ़ाइल अपलोड हो रही है…';
  }

  @override
  String get reviewPostedFilesMissing =>
      'आपका रिव्यू पोस्ट हो गया, लेकिन कुछ फ़ाइलें अभी उसमें नहीं जुड़ीं।';

  @override
  String get reviewPostedLogInAgain =>
      'आपका रिव्यू पोस्ट हो गया। अपनी फ़ाइलें जोड़ने के लिए फिर से लॉग इन करें और रिव्यू बदलें।';

  @override
  String get reviewUploadAgain => 'फिर से अपलोड करें';

  @override
  String get reviewFinishWithout => 'इनके बिना पूरा करें';

  @override
  String get reviewDone => 'हो गया';

  @override
  String get reviewPost => 'रिव्यू पोस्ट करें';

  @override
  String get reviewSaveChanges => 'बदलाव सेव करें';

  @override
  String get reviewLogInToAddMedia =>
      'फ़ोटो या वीडियो जोड़ने के लिए लॉग इन करें';

  @override
  String get mediaAdd => 'फ़ोटो / वीडियो जोड़ें';

  @override
  String mediaVideoCount(int count) {
    return '$count वीडियो';
  }

  @override
  String mediaCountSummary(
      int photoCount, int maxPhotos, int videoCount, int maxVideos) {
    return '$maxPhotos में से $photoCount फ़ोटो • $maxVideos में से $videoCount वीडियो';
  }

  @override
  String mediaLimitsHint(int maxPhotos, String photoSize, String videos,
      String videoSize, int seconds) {
    return 'ज़्यादा से ज़्यादा $maxPhotos फ़ोटो (हर एक $photoSize तक) और $videos ($videoSize, $seconds सेकंड)।';
  }

  @override
  String mediaRemovePhoto(int number) {
    return 'फ़ोटो $number हटाएँ';
  }

  @override
  String mediaRemoveVideo(int number) {
    return 'वीडियो $number हटाएँ';
  }

  @override
  String mediaPhotoOnYourReview(int number) {
    return 'आपके रिव्यू की फ़ोटो $number';
  }

  @override
  String mediaVideoOnYourReview(int number) {
    return 'आपके रिव्यू का वीडियो $number';
  }

  @override
  String mediaPhotoError(int number, String error) {
    return 'फ़ोटो $number: $error';
  }

  @override
  String mediaVideoError(int number, String error) {
    return 'वीडियो $number: $error';
  }

  @override
  String get mediaChoosePhotos => 'फ़ोटो चुनें';

  @override
  String get mediaChooseVideo => 'वीडियो चुनें';

  @override
  String get mediaTakePhoto => 'फ़ोटो खींचें';

  @override
  String get mediaRecordVideo => 'वीडियो रिकॉर्ड करें';

  @override
  String get mediaNoMorePhotos => 'अब और फ़ोटो नहीं जोड़ी जा सकतीं';

  @override
  String get mediaNoMoreVideos => 'अब और वीडियो नहीं जोड़े जा सकते';

  @override
  String mediaUpToMore(int count) {
    return 'ज़्यादा से ज़्यादा $count और';
  }

  @override
  String mediaUpToSeconds(int seconds) {
    return '$seconds सेकंड तक';
  }

  @override
  String get mediaStateReady => 'अपलोड के लिए तैयार';

  @override
  String mediaStateUploading(int percent) {
    return 'अपलोड हो रहा है, $percent प्रतिशत';
  }

  @override
  String get mediaStateNotUploaded => 'अपलोड नहीं हुआ';

  @override
  String mediaPendingPhoto(int number, String state) {
    return 'फ़ोटो $number, $state';
  }

  @override
  String mediaPendingVideo(int number, String state) {
    return 'वीडियो $number, $state';
  }

  @override
  String get mediaFinishing => 'पूरा हो रहा है';

  @override
  String get mediaNotUploaded => 'अपलोड नहीं हुआ';

  @override
  String mediaTooManyPhotos(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'एक रिव्यू में ज़्यादा से ज़्यादा $max फ़ोटो हो सकती हैं, इसलिए $count फ़ोटो नहीं जोड़ी गईं।',
      one:
          'एक रिव्यू में ज़्यादा से ज़्यादा $max फ़ोटो हो सकती हैं, इसलिए $count फ़ोटो नहीं जोड़ी गई।',
    );
    return '$_temp0';
  }

  @override
  String mediaTooManyVideos(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'एक रिव्यू में ज़्यादा से ज़्यादा $max वीडियो हो सकते हैं।',
      one: 'एक रिव्यू में ज़्यादा से ज़्यादा $max वीडियो हो सकता है।',
      zero: 'इस रिव्यू में वीडियो नहीं जोड़े जा सकते।',
    );
    return '$_temp0';
  }

  @override
  String get mediaFileGone =>
      'यह फ़ाइल अब पढ़ी नहीं जा सकती। इसे हटाकर फिर से चुनें।';

  @override
  String mediaViewerPosition(int index, int total) {
    return '$total में से $index';
  }

  @override
  String mediaPhotoBy(String name) {
    return '$name की फ़ोटो';
  }

  @override
  String mediaVideoBy(String name) {
    return '$name का वीडियो';
  }

  @override
  String mediaPhotoNumberBy(int number, String name) {
    return '$name की फ़ोटो $number';
  }

  @override
  String mediaVideoNumberBy(int number, String name) {
    return '$name का वीडियो $number';
  }

  @override
  String mediaPhotoByPosition(String name, int index, int total) {
    return '$name की फ़ोटो, $total में से $index';
  }

  @override
  String mediaVideoByPosition(String name, int index, int total) {
    return '$name का वीडियो, $total में से $index';
  }

  @override
  String mediaRatingStars(String rating) {
    return '5 में से $rating स्टार';
  }

  @override
  String get mediaPhotoLoadFailed => 'यह फ़ोटो लोड नहीं हो पाई।';

  @override
  String get mediaVideoPlayFailed => 'यह वीडियो चल नहीं पाया।';

  @override
  String get mediaPause => 'रोकें';

  @override
  String get mediaPlay => 'चलाएँ';

  @override
  String get mediaProcessing => 'प्रोसेस हो रहा है';

  @override
  String get mediaCouldNotProcess => 'प्रोसेस नहीं हुआ';

  @override
  String mediaThumbProcessing(String label) {
    return '$label, प्रोसेस हो रहा है';
  }

  @override
  String mediaThumbFailed(String label) {
    return '$label, प्रोसेस नहीं हो पाया';
  }

  @override
  String get mediaCustomerTitle => 'ग्राहकों की फ़ोटो और वीडियो';

  @override
  String get mediaThisFile => 'यह फ़ाइल';

  @override
  String get mediaCameraDenied =>
      'कैमरा इस्तेमाल करने के लिए फ़ोन की सेटिंग्स में Street Zaika को कैमरे की अनुमति दें।';

  @override
  String get mediaPhotosDenied =>
      'फ़ाइलें चुनने के लिए फ़ोन की सेटिंग्स में Street Zaika को फ़ोटो की अनुमति दें।';

  @override
  String get mediaNoCamera => 'इस डिवाइस पर कोई कैमरा नहीं है।';

  @override
  String get mediaCameraFailed =>
      'कैमरा नहीं खुल पाया। कृपया फिर से कोशिश करें।';

  @override
  String get mediaPhotosFailed =>
      'आपकी फ़ोटो नहीं खुल पाईं। कृपया फिर से कोशिश करें।';

  @override
  String get mediaUnreadable =>
      'वह फ़ाइल पढ़ी नहीं जा सकी। कृपया कोई दूसरी फ़ाइल चुनें।';

  @override
  String mediaUnsupportedType(String name) {
    return '$name: यह फ़ाइल टाइप सपोर्ट नहीं है। JPG, PNG, WebP या HEIC फ़ोटो, या MP4, MOV या WebM वीडियो चुनें।';
  }

  @override
  String mediaPhotoTooLarge(String name, String size, String max) {
    return '$name: इसका साइज़ $size है। फ़ोटो $max तक की हो सकती है।';
  }

  @override
  String mediaVideoTooLarge(String name, String size, String max) {
    return '$name: इसका साइज़ $size है। वीडियो $max तक का हो सकता है।';
  }

  @override
  String mediaVideoTooLong(String name, int seconds, int max) {
    return '$name: इसकी लंबाई $seconds सेकंड है। वीडियो $max सेकंड तक का हो सकता है।';
  }
}
