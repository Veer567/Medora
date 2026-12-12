// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'Medora';

  @override
  String get navToday => 'आज';

  @override
  String get navMedicines => 'दवाइयाँ';

  @override
  String get navInsights => 'रिपोर्ट';

  @override
  String get navFamily => 'परिवार';

  @override
  String get navScanLabel => 'पर्चा स्कैन करें';

  @override
  String greetingMorning(String name) {
    return 'सुप्रभात, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'शुभ संध्या, $name';
  }

  @override
  String get slotMorning => 'सुबह';

  @override
  String get slotAfternoon => 'दोपहर';

  @override
  String get slotEvening => 'शाम';

  @override
  String get slotNight => 'रात';

  @override
  String get actionTaken => 'ली गई';

  @override
  String get actionTakeAll => 'सभी लें';

  @override
  String get actionSnooze => 'बाद में';

  @override
  String get actionSkip => 'छोड़ें';

  @override
  String get actionUndo => 'वापस करें';

  @override
  String get actionAddMedicine => 'दवाई जोड़ें';

  @override
  String get actionScan => 'स्कैन';

  @override
  String get actionRefill => 'रीफ़िल';

  @override
  String get actionRefillTray => 'ट्रे भरें';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get languageLabel => 'भाषा';

  @override
  String get languageSystem => 'फ़ोन की भाषा';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageGujarati => 'ગુજરાતી';

  @override
  String get medicalDisclaimerTitle => 'चिकित्सा सूचना';

  @override
  String get medicalDisclaimerBody =>
      'Medora केवल एक रिमाइंडर टूल है। यह कोई चिकित्सीय सलाह नहीं देता, न ही किसी बीमारी की पहचान करता है और न ही दवा की खुराक तय करता है। हमेशा अपने डॉक्टर या फ़ार्मासिस्ट के निर्देशों का पालन करें।';

  @override
  String widgetNextPrefix(String time) {
    return 'अगली · $time';
  }

  @override
  String get widgetHiddenMedicineName => 'आपकी अगली दवाई';

  @override
  String get widgetAllCaughtUp => 'आज की सभी दवाइयाँ हो गईं';

  @override
  String get widgetNoDoses => 'कोई दवाई तय नहीं है';

  @override
  String get widgetTakenLabel => 'ली गई';

  @override
  String get nearbyPharmaciesTitle => 'नज़दीकी फ़ार्मेसी';

  @override
  String get nearbyPharmaciesPrivacyNote =>
      'यह केवल खुले होने पर आपका अनुमानित क्षेत्र उपयोग करता है। आपकी दवाइयों के नाम कभी नहीं भेजे जाते।';

  @override
  String get myPharmacySection => 'मेरी फ़ार्मेसी';

  @override
  String get nearbySection => 'नज़दीकी';

  @override
  String get viewList => 'सूची';

  @override
  String get viewMap => 'नक़्शा';

  @override
  String get findingPharmacies =>
      'नज़दीकी मेडिकल स्टोर और फ़ार्मेसी खोज रहे हैं...';

  @override
  String radiusBadge(String km) {
    return '$km किमी के अंदर · सबसे नज़दीक पहले';
  }

  @override
  String get showMore5Km => '5 किमी के अंदर और देखें';

  @override
  String get expandingSearch => '5 किमी तक खोज रहे हैं...';

  @override
  String get savedOnPhone => 'इस फ़ोन पर सहेजी गई';

  @override
  String get tagSaved => 'सहेजी गई';

  @override
  String get tagOpen => 'खुली है';

  @override
  String get tagClosed => 'बंद है';

  @override
  String get tagHoursUnknown => 'समय उपलब्ध नहीं';

  @override
  String get actionCall => 'कॉल';

  @override
  String get actionDirections => 'रास्ता';

  @override
  String get actionOpenMaps => 'मैप्स खोलें';

  @override
  String get actionTryAgain => 'फिर कोशिश करें';

  @override
  String get actionClose => 'बंद करें';

  @override
  String get actionBack => 'वापस';

  @override
  String get actionRecenter => 'नक़्शा केंद्रित करें';

  @override
  String get actionFullMap => 'पूरा नक़्शा';

  @override
  String noPhoneListed(String name) {
    return '$name के लिए फ़ोन नंबर उपलब्ध नहीं है';
  }

  @override
  String get notConfiguredTitle => 'इस बिल्ड में नज़दीकी खोज सेट नहीं है';

  @override
  String get notConfiguredBody =>
      'स्थानीय मेडिकल स्टोर देखने के लिए Google Places API कुंजी जोड़ें, या सीधे मैप्स खोलें।';

  @override
  String get locationPermTitle => 'लोकेशन अनुमति आवश्यक है';

  @override
  String get locationPermPermanent =>
      'Medora के लिए लोकेशन बंद है। नज़दीकी फ़ार्मेसी देखने के लिए \"ऐप उपयोग करते समय\" अनुमति दें।';

  @override
  String get locationPermPrompt =>
      'नज़दीकी मेडिकल स्टोर खोजने के लिए अनुमानित लोकेशन की अनुमति दें। दवाइयों के नाम फ़ोन से बाहर नहीं जाते।';

  @override
  String get actionOpenAppSettings => 'ऐप सेटिंग्स खोलें';

  @override
  String get actionAllowLocation => 'लोकेशन अनुमति दें';

  @override
  String get locationOffTitle => 'लोकेशन बंद है';

  @override
  String get locationOffBody =>
      'फ़ोन की लोकेशन सेवा चालू करें और फिर कोशिश करें।';

  @override
  String get actionLocationSettings => 'लोकेशन सेटिंग्स';

  @override
  String get searchErrorTitle => 'फ़ार्मेसी खोज से संपर्क नहीं हो सका';

  @override
  String get searchErrorBody =>
      'अपना इंटरनेट या API सेटअप जांचें और फिर कोशिश करें। आपकी सहेजी हुई फ़ार्मेसी ऑफ़लाइन भी काम करती है।';

  @override
  String get empty2KmTitle => '2 किमी के अंदर कोई फ़ार्मेसी नहीं मिली';

  @override
  String get empty2KmBody =>
      'अपने अनुमानित क्षेत्र के 5 किमी तक खोज बढ़ाएं, या Google Maps खोलें।';

  @override
  String get empty5KmTitle => '5 किमी के अंदर कोई फ़ार्मेसी नहीं मिली';

  @override
  String get empty5KmBody =>
      'हमने 5 किमी में मेडिकल स्टोर और फ़ार्मेसी खोजीं। सीधे Google Maps में खोजने की कोशिश करें।';

  @override
  String get mapUserMarkerTitle => 'आपका अनुमानित क्षेत्र';

  @override
  String get mapNoCoordinatesNote =>
      'कुछ दुकानों के मैप निर्देशांक नहीं हैं और वे केवल सूची में दिखती हैं।';

  @override
  String get mapUnavailableTitle => 'इंटरैक्टिव नक़्शा उपलब्ध नहीं है';

  @override
  String get mapUnavailableBody =>
      'Google Maps शुरू नहीं हो सका या इस बिल्ड में Maps SDK कुंजी सेट नहीं है। सूची देखें या Google Maps खोलें।';

  @override
  String get findNearbyRowTitle => 'नज़दीकी फ़ार्मेसी खोजें';

  @override
  String get findNearbyRowSubtitle => 'सूची या नक़्शे पर मेडिकल स्टोर खोजें';

  @override
  String get distanceApproxSuffix => 'लगभग';

  @override
  String get osmFallbackNote =>
      'Google Places कुंजी सेट नहीं है — पास के मुफ़्त OpenStreetMap परिणाम दिखाए जा रहे हैं।';

  @override
  String get settingsPeople => 'लोग';

  @override
  String get settingsReminders => 'रिमाइंडर';

  @override
  String get settingsRefills => 'रीफ़िल और फ़ार्मेसी';

  @override
  String get settingsPrivacy => 'गोपनीयता और सुरक्षा';

  @override
  String get settingsBackup => 'बैकअप और डेटा';

  @override
  String get settingsAppearance => 'दिखावट';

  @override
  String get settingsHelp => 'सहायता और परिचय';

  @override
  String get settingsYourName => 'आपका नाम';

  @override
  String get guestTitle => 'आप Medora का उपयोग गेस्ट के रूप में कर रहे हैं';

  @override
  String get guestBody =>
      'सब कुछ बिना खाते के काम करता है। परिवार को जोड़ने के लिए ही साइन इन करें।';

  @override
  String get signInWithGoogle => 'Google से साइन इन करें';

  @override
  String get signingIn => 'साइन इन हो रहा है...';

  @override
  String get signedInTag => 'साइन इन';

  @override
  String get remindersMayBeLate => 'रिमाइंडर देर से आ सकते हैं';

  @override
  String get alertNotifsOff => 'Medora के लिए सूचनाएं बंद हैं।';

  @override
  String get alertExactOff => 'Medora के लिए \"अलार्म और रिमाइंडर\" बंद है।';

  @override
  String get alertBatterySaving =>
      'इस फ़ोन पर बैटरी बचत से रिमाइंडर में देरी हो सकती है।';

  @override
  String get actionFix => 'ठीक करें';

  @override
  String get actionDismiss => 'हटाएं';

  @override
  String get personMe => 'मैं';

  @override
  String get namesHiddenLock => 'लॉक स्क्रीन पर नाम छिपे हैं';

  @override
  String get namesShownLock => 'लॉक स्क्रीन पर नाम दिखते हैं';

  @override
  String get appLockOnSummary => 'ऐप लॉक चालू';

  @override
  String lastBackupSummary(String date) {
    return 'अंतिम बैकअप: $date';
  }

  @override
  String get neverLabel => 'कभी नहीं';

  @override
  String appearanceSummaryText(String theme, String timeFormat) {
    return '$theme थीम · $timeFormat समय';
  }

  @override
  String get refillsAlertsOff => 'अलर्ट बंद';

  @override
  String get refillsAlertsOn => 'अलर्ट चालू';

  @override
  String refillsAlertsAt(String days) {
    return '$days दिन पहले अलर्ट';
  }

  @override
  String refillsAlertsAtPair(int first, int second) {
    return '$first और $second दिन पहले अलर्ट';
  }

  @override
  String get refillsAlertsAtOneDay => '1 दिन पहले अलर्ट';

  @override
  String get themeTitle => 'थीम';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get timeFormatTitle => 'समय प्रारूप';

  @override
  String get timeFormatSystem => 'सिस्टम';

  @override
  String get timeFormat12h => '12-घंटे';

  @override
  String get timeFormat24h => '24-घंटे';

  @override
  String get languageShortSystem => 'सिस्टम';

  @override
  String get languageShortEnglish => 'English';

  @override
  String get languageShortHindi => 'हिन्दी';

  @override
  String get languageShortGujarati => 'ગુજરાતી';

  @override
  String get largerTextTitle => 'बड़ा टेक्स्ट';

  @override
  String get lidSoundTitle => 'ढक्कन की आवाज़';

  @override
  String get reduceMotionTitle => 'कम एनीमेशन';

  @override
  String get addPersonButton => '+ व्यक्ति जोड़ें';

  @override
  String get slotTimesHelp =>
      'स्लॉट समय नई दवाइयों के लिए हैं। इन्हें बदलने से पुरानी दवाइयां नहीं बदलतीं।';

  @override
  String get advancedTitle => 'उन्नत';

  @override
  String get advancedSubtitle => 'दोहराव, ध्वनि, दिन की शुरुआत, समय क्षेत्र';

  @override
  String get countMissedAfter => 'छूटी हुई मानने का समय';

  @override
  String get dayStartsAt => 'आपका दिन शुरू होता है';

  @override
  String get dayStartsSubtitle =>
      'आधी रात के बाद की खुराक पिछले दिन में गिनी जाएगी';

  @override
  String get remindAgainTitle => 'फिर याद दिलाएं';

  @override
  String get remindAgainSubtitle =>
      'जवाब न देने पर। जवाब देते ही बंद हो जाता है।';

  @override
  String get waitBetweenReminders => 'रिमाइंडर के बीच प्रतीक्षा';

  @override
  String get reminderSoundTitle => 'रिमाइंडर ध्वनि';

  @override
  String get soundChime => 'चाइम';

  @override
  String get soundBell => 'घंटी';

  @override
  String get soundSoft => 'सॉफ़्ट';

  @override
  String get vibrateTitle => 'वाइब्रेट';

  @override
  String get tzChangeTitle => 'समय क्षेत्र बदलने पर';

  @override
  String get tzAsk => 'मुझसे पूछें';

  @override
  String get tzFollow => 'फ़ोन अनुसार';

  @override
  String get tzHome => 'घर का समय रखें';

  @override
  String get batteryReliableTitle => 'रिमाइंडर विश्वसनीय रखें';

  @override
  String get batteryReliableSubtitle =>
      'Xiaomi, Oppo, Samsung के लिए बैटरी सेटिंग्स';

  @override
  String get dndTitle => 'डू नॉट डिस्टर्ब';

  @override
  String get dndSubtitle => 'रिमाइंडर कैसे काम करते हैं';

  @override
  String get hideAdvanced => 'उन्नत छिपाएं';

  @override
  String minutesShort(int min) {
    return '$min मिनट';
  }

  @override
  String get offLabel => 'बंद';

  @override
  String get refillAlertsTitle => 'रीफ़िल अलर्ट';

  @override
  String get warnMeDaysLabel => 'इतने दिन बचने पर चेतावनी दें:';

  @override
  String get keepAtLeastOne => 'कम से कम एक रखें';

  @override
  String get tellMeAt => 'इस समय बताएं';

  @override
  String get myPharmacyTitle => 'मेरी फ़ार्मेसी';

  @override
  String get notSavedYet => 'अभी सहेजा नहीं गया';

  @override
  String get hideNamesLockTitle => 'लॉक स्क्रीन पर नाम छिपाएं';

  @override
  String get appLockTitle => 'ऐप लॉक';

  @override
  String get appLockNeedScreenLock =>
      'पहले इस फ़ोन पर स्क्रीन लॉक या बायोमेट्रिक सेट करें।';

  @override
  String get lockDelayTitle => 'छोड़ने के बाद लॉक देरी';

  @override
  String get lockDelayImmediate => 'तुरंत';

  @override
  String get lockDelay1Min => '1 मिनट';

  @override
  String get lockDelay5Min => '5 मिनट';

  @override
  String get privacyFooterNote =>
      'एक ऐप लॉक फ़ोन के सभी उपयोगकर्ताओं पर लागू होता है। नाम छिपे होने पर लॉक स्क्रीन \"Medora: दवा का समय\" दिखाती है।';

  @override
  String backupLead(String date) {
    return 'कोई खाता या क्लाउड कॉपी नहीं। अंतिम बैकअप: $date';
  }

  @override
  String get backUpNow => 'अभी बैकअप लें';

  @override
  String get restoreAction => 'रीस्टोर करें';

  @override
  String get deletedMedicinesTitle => 'हटाई गई दवाइयां';

  @override
  String get exportMyDataTitle => 'मेरा डेटा एक्सपोर्ट करें';

  @override
  String get deleteAllDataTitle => 'इस फ़ोन का सारा डेटा हटाएं';

  @override
  String get helpFaqTitle => 'सहायता और FAQ';

  @override
  String get reportProblemTitle => 'समस्या रिपोर्ट करें';

  @override
  String get sendFeedbackTitle => 'प्रतिक्रिया भेजें';

  @override
  String get rateMedoraTitle => 'Medora को रेट करें';

  @override
  String get shareAppTitle => 'ऐप साझा करें';

  @override
  String get aboutMedoraTitle => 'Medora के बारे में';

  @override
  String get privacyPolicyTitle => 'गोपनीयता नीति';

  @override
  String get termsOfUseTitle => 'उपयोग की शर्तें';

  @override
  String get openSourceLicencesTitle => 'ओपन-सोर्स लाइसेंस';

  @override
  String get replayWelcomeTitle => 'स्वागत दोबारा देखें';

  @override
  String versionShort(String version) {
    return 'संस्करण $version';
  }

  @override
  String get easyModeTitle => 'आसान मोड';

  @override
  String get easyModeOnLabel => 'चालू';

  @override
  String get easyModeOffLabel => 'बंद';

  @override
  String get easyModeIntroTitle => 'किसी के लिए Medora को सरल बनाएं';

  @override
  String get easyModeIntroBody =>
      'आसान मोड एक बड़ी स्क्रीन दिखाता है: अभी क्या लेना है, और एक बड़ा बटन। बड़ा टेक्स्ट, कोई मेन्यू नहीं, और आपको कॉल करने के लिए सहायता बटन। आप सब कुछ एक बार सेट करते हैं।';

  @override
  String get easyModeSetupButton => 'आसान मोड सेट करें';

  @override
  String get easyModeIsOnCardTitle => 'आसान मोड चालू है';

  @override
  String easyModeHelperSummary(String name, String phone) {
    return 'सहायक: $name · $phone';
  }

  @override
  String get easyModeHelperNotSet => 'सहायक: सेट नहीं है';

  @override
  String get easyChangeHelperContact => 'सहायक संपर्क बदलें';

  @override
  String get easyTestFullScreenReminder => 'टेस्ट रिमाइंडर भेजें';

  @override
  String get easyBackToEasyMode => 'आसान मोड पर वापस जाएं';

  @override
  String get easyTurnOffTitle => 'आसान मोड बंद करें?';

  @override
  String get easyTurnOffBody =>
      'पूरा ऐप और सभी मेन्यू वापस आ जाएंगे। आप कभी भी आसान मोड फिर चालू कर सकते हैं।';

  @override
  String get easyTurnOffButton => 'आसान मोड बंद करें';

  @override
  String get easyTurnOffConfirm => 'बंद करें';

  @override
  String get easyAutoReadAloudTitle => 'रिमाइंडर अपने-आप बोलकर सुनाएं';

  @override
  String get easyWizardStep1Title => 'इस फ़ोन का उपयोग कौन करेगा?';

  @override
  String get easyWizardStep1Body =>
      'आसान मोड एक बड़ी स्क्रीन और एक बड़ा बटन दिखाता है। आप, सहायक, सब कुछ सेट करते हैं।';

  @override
  String get easyWizardWhoMe => 'मैं';

  @override
  String get easyWizardWhoMeDesc => 'पूरा ऐप, सभी सुविधाओं के साथ';

  @override
  String get easyWizardWhoSimple => 'जिन्हें सरल तरीका चाहिए';

  @override
  String get easyWizardWhoSimpleDesc => 'आसान मोड: बड़े बटन, एक काम';

  @override
  String get easyWizardStep2Title => 'मदद के लिए वे किसे कॉल करें?';

  @override
  String get easyWizardStep2Body =>
      'यह व्यक्ति सहायता टैब और हर रिमाइंडर पर दिखता है।';

  @override
  String get easyWizardHelperNameHint => 'नाम, जैसे प्रिया';

  @override
  String get easyWizardHelperNameLabel => 'सहायक का नाम';

  @override
  String get easyWizardHelperPhoneHint => 'फ़ोन नंबर';

  @override
  String get easyWizardHelperPhoneLabel => 'सहायक का फ़ोन';

  @override
  String get easyWizardMissedAlertTitle => 'गोलियां छूटने पर उन्हें बताएं';

  @override
  String get easyWizardMissedAlertSub => 'दोनों फ़ोन पर फ़ैमिली मोड ज़रूरी है';

  @override
  String get easyWizardStep3Title => 'सहायक पिन सेट करें';

  @override
  String get easyWizardStep3Body =>
      'चार अंक। केवल आप इसका उपयोग सेटिंग बदलने या आसान मोड बंद करने के लिए करेंगे।';

  @override
  String get easyWizardPinHint => '4 अंक';

  @override
  String get easyWizardPinLabel => 'सहायक पिन';

  @override
  String get easyWizardPinResetNote =>
      'भूल जाने पर इसे फ़ोन के लॉक स्क्रीन से रीसेट किया जा सकता है।';

  @override
  String get easyWizardStep4Title => 'जांचें कि रिमाइंडर काम करते हैं';

  @override
  String get easyWizardStep4Body => 'जब आप उनके साथ हों तो इन्हें जांचें।';

  @override
  String get easyWizardCheckNotifs => 'सूचनाएं';

  @override
  String get easyWizardCheckAlarms => 'अलार्म और रिमाइंडर';

  @override
  String get easyWizardCheckBattery => 'बैटरी सेविंग';

  @override
  String get easyWizardStatusAllowed => 'अनुमति प्राप्त';

  @override
  String get easyWizardStatusOff => 'बंद';

  @override
  String get easyWizardStatusUnrestricted => 'बिना रोक-टोक';

  @override
  String get easyWizardStatusRestricted => 'सीमित';

  @override
  String get easyWizardTestReminderButton => 'अभी टेस्ट रिमाइंडर भेजें';

  @override
  String get easyWizardTestReminderHint =>
      'उनसे एक बार \"मैंने ले ली\" दबाने को कहें, ताकि वे जान सकें क्या करना है।';

  @override
  String get easyWizardContinue => 'आगे बढ़ें';

  @override
  String get easyWizardTurnOn => 'आसान मोड चालू करें';

  @override
  String get easyWizardCancel => 'रद्द करें';

  @override
  String get easyWizardErrHelperName => 'सहायक का नाम लिखें';

  @override
  String get easyWizardErrHelperPhone => 'सही फ़ोन नंबर लिखें';

  @override
  String get easyWizardErrPin => 'पिन में 4 अंक होने चाहिए';

  @override
  String get easyNavToday => 'आज';

  @override
  String get easyNavHelp => 'मदद';

  @override
  String get easyGreetingMorning => 'सुप्रभात';

  @override
  String get easyGreetingAfternoon => 'नमस्कार';

  @override
  String get easyGreetingEvening => 'शुभ संध्या';

  @override
  String get easyTakeNow => 'अभी लें';

  @override
  String easyNextAt(String time) {
    return 'अगली $time बजे';
  }

  @override
  String get easyITookIt => 'मैंने ले ली';

  @override
  String easyWillRemindAt(String time) {
    return 'मैं $time बजे याद दिलाऊंगा।';
  }

  @override
  String get easyTakenWellDone => 'ले ली। बहुत बढ़िया!';

  @override
  String get easyOopsUndo => 'गलती से दबा, वापस लें';

  @override
  String easyMissedTitle(String time) {
    return 'शायद आपकी $time की गोलियां छूट गई हैं';
  }

  @override
  String get easyMissedQuestion => 'क्या आपने उन्हें लिया?';

  @override
  String get easyYesITookThem => 'हां, मैंने ले लीं';

  @override
  String get easyNoSkipThem => 'नहीं, छोड़ दें';

  @override
  String easyNotSureCall(String name) {
    return 'पक्का नहीं? $name को कॉल करें।';
  }

  @override
  String get easyAllDoneToday => 'आज की सभी दवाइयां हो गईं';

  @override
  String get easyTodayListHeading => 'आज';

  @override
  String get easyTimelineLater => 'बाद में';

  @override
  String get easyTimelineDone => 'हो गया';

  @override
  String get easyTimelineMissed => 'छूटी हुई';

  @override
  String get easyHelpTitle => 'मदद चाहिए?';

  @override
  String easyHelpCallSub(String name) {
    return '$name को कॉल करें।';
  }

  @override
  String easyCallHelperButton(String name) {
    return '$name को कॉल करें';
  }

  @override
  String get easyReadAloudButton => 'आज की गोलियां बोलकर सुनें';

  @override
  String get easyForHelpersLink => 'सहायकों के लिए';

  @override
  String get easyHelpYourFamily => 'अपने परिवार';

  @override
  String get easyPinSheetTitle => 'सहायक पिन';

  @override
  String get easyPinSheetBody =>
      'सहायक सेटिंग खोलने के लिए 4-अंक का पिन डालें।';

  @override
  String get easyPinOpenButton => 'खोलें';

  @override
  String easyPinWrongError(int left) {
    return 'यह पिन सही नहीं है ($left प्रयास बाकी)';
  }

  @override
  String easyPinLockedError(int seconds) {
    return 'कई गलत प्रयास। $seconds सेकंड प्रतीक्षा करें।';
  }

  @override
  String get easyPinForgotLink => 'पिन भूल गए? फ़ोन लॉक से खोलें';

  @override
  String get easyPinResetTitle => 'नया सहायक पिन सेट करें';

  @override
  String get easyPinResetBody => 'नया 4-अंक का सहायक पिन चुनें।';

  @override
  String get easyPinSaveNew => 'नया पिन सहेजें';

  @override
  String get easyPinDeviceLockMissing =>
      'पहले सिस्टम सेटिंग में फ़ोन का स्क्रीन लॉक सेट करें।';

  @override
  String easyReminderSlotTitle(String slot) {
    return 'आपकी $slot की गोलियों का समय हो गया है';
  }

  @override
  String get easyReminderSlotMorning => 'सुबह';

  @override
  String get easyReminderSlotAfternoon => 'दोपहर';

  @override
  String get easyReminderSlotEvening => 'शाम';

  @override
  String get easyReminderSlotNight => 'रात';

  @override
  String get easyRemindMe10Min => '10 मिनट में फिर याद दिलाएं';

  @override
  String get easyReadAloudShort => 'बोलकर सुनें';

  @override
  String get easyStopReading => 'रोकें';

  @override
  String get easyReadingNow => 'बोलकर सुनाया जा रहा है...';

  @override
  String get easyTtsAllDone => 'आज लेने के लिए कोई और गोली बाकी नहीं है।';

  @override
  String easyTtsNextPills(String time, String items) {
    return 'अगली, $time बजे: $items';
  }

  @override
  String easyCallUnavailable(String phone) {
    return '$phone के लिए फ़ोन डायलर नहीं खुल सका';
  }

  @override
  String get easyReminderSnoozedNote => 'मैं 10 मिनट में फिर याद दिलाऊंगा।';

  @override
  String get scanAskBeforeUploadTitle => 'हर बार मुझसे पूछें';

  @override
  String get scanAskBeforeUploadSubtitle =>
      'क्रॉप की गई पर्ची की फ़ोटो भेजने से पहले पूछें';

  @override
  String get scanSheetTitle => 'पर्ची स्कैन करें';

  @override
  String get scanCloseLabel => 'स्कैन शीट बंद करें';

  @override
  String get scanCaptureTips =>
      'सुझाव: कागज़ सीधा रखें, अच्छी रोशनी हो, छाया न पड़े, स्थिर पकड़ें। एक बार में एक दवाई की लाइन क्रॉप करें और नाम हटा दें।';

  @override
  String get scanPrivacyOnDevice =>
      'केवल इसी फ़ोन पर प्रोसेस होता है। कुछ भी अपलोड या सेव नहीं किया जाता।';

  @override
  String get scanCameraDenied =>
      'कैमरा अनुमति अस्वीकृत है। सेटिंग में अनुमति दें या नाम लिखें।';

  @override
  String get scanCameraUnavailable =>
      'यहाँ कैमरा प्रीव्यू उपलब्ध नहीं है। नमूना चुनें या नाम लिखें।';

  @override
  String get scanStartingCamera => 'कैमरा शुरू हो रहा है...';

  @override
  String get scanRetryCamera => 'कैमरा फिर से चलाएं';

  @override
  String get scanCaptureAndCrop => 'फ़ोटो लें और क्रॉप करें';

  @override
  String get scanTryPrinted => 'प्रिंटेड पट्टी';

  @override
  String get scanTryHandwritten => 'हस्तलिखित';

  @override
  String get scanTypeInstead => 'इसके बजाय लिखें';

  @override
  String get scanCropTitle => 'क्रॉप और सीधा करें';

  @override
  String get scanCropHint =>
      'एक बार में एक दवाई की लाइन क्रॉप करें और मरीज़ या डॉक्टर के नाम हटा दें।';

  @override
  String get scanEnhanceToggle => 'ग्रेस्केल और साफ़ टेक्स्ट';

  @override
  String get scanReadCropped => 'क्रॉप किया हिस्सा पढ़ें';

  @override
  String get scanTriageTitle => 'यह हस्तलिखित लगता है';

  @override
  String scanTriageBody(int matched, int total) {
    return 'आपकी दवाई सूची से $total में से केवल $matched शब्द मेल खाए। फ़ोन पर लिखावट पढ़ना भरोसेमंद नहीं है, इसलिए चुनें:';
  }

  @override
  String get scanTriageReadAiTitle => 'AI से पढ़वाएं';

  @override
  String get scanTriageReadAiSub =>
      'पढ़ने के लिए क्रॉप की गई फ़ोटो इंटरनेट पर भेजी जाती है, फिर आप हर लाइन जांचते हैं। हर बार आपकी अनुमति चाहिए।';

  @override
  String get scanTriageReadAiButton => 'AI से पढ़ें';

  @override
  String get scanTriageTypeTitle => 'मैं खुद लिखूंगा';

  @override
  String get scanTriageTypeSub =>
      'दवाई सूची में तेज़ खोज। फ़ोन से कुछ भी बाहर नहीं जाता।';

  @override
  String get scanTriageTypeButton => 'मैं खुद लिखूंगा';

  @override
  String get scanConsentTitle => 'क्या यह फ़ोटो पढ़ने के लिए भेजें?';

  @override
  String get scanConsentBullet1 =>
      'केवल आपकी चुनी हुई क्रॉप फ़ोटो भेजी जाती है।';

  @override
  String get scanConsentBullet2 =>
      'यह सेव नहीं होती और इसके साथ स्थान या फ़ोन विवरण नहीं जाता।';

  @override
  String get scanConsentBullet3 =>
      'सुनिश्चित करें कि नाम क्रॉप करके हटा दिए गए हैं।';

  @override
  String get scanConsentBullet4 =>
      'जोड़ने से पहले आप हर परिणाम स्वयं जांचते हैं।';

  @override
  String get scanConsentSend => 'फ़ोटो भेजें';

  @override
  String get scanConsentDontSend => 'न भेजें';

  @override
  String get scanAiUnavailableTitle => 'AI पढ़ना अभी उपलब्ध नहीं है';

  @override
  String get scanAiUnavailableBody =>
      'ऑनलाइन हस्तलेखन पढ़ना अगले अपडेट में आएगा। आपके फ़ोन से कुछ भी नहीं भेजा गया। सुरक्षित रूप से दवाई जोड़ने के लिए खुद लिखें।';

  @override
  String get scanTypeTitle => 'दवाई लिखें';

  @override
  String get scanTypeSub => 'नाम लिखना शुरू करें। आपकी सूची सुझाव दिखाती है।';

  @override
  String get scanTypeSearchHint => 'उदाहरण के लिए Dolo';

  @override
  String scanUseAsTyped(String name) {
    return '\"$name\" जैसा लिखा है वैसा उपयोग करें';
  }

  @override
  String get scanPasteLinesToggle => 'या पूरी पर्ची की लाइनें पेस्ट करें';

  @override
  String get scanReadPrescription => 'पर्ची पढ़ें';

  @override
  String get scanReviewTitle => 'हर दवाई जांचें';

  @override
  String get scanReviewNoMeds => 'कोई दवाई नहीं मिली';

  @override
  String get scanReviewEmptyBody =>
      'इस स्कैन से दवाइयां नहीं पढ़ी जा सकीं। पास से स्कैन करें या नाम लिखें।';

  @override
  String get scanReviewWarning =>
      'लिखावट गलत पढ़ी जा सकती है। हर लाइन अपनी पर्ची से मिलाएं या फ़ार्मासिस्ट से पूछें। जब तक आप \"मैंने यह जांचा\" पर टिक नहीं करते, कुछ नहीं जुड़ता।';

  @override
  String get scanStatusLooksRight => 'सही लगता है';

  @override
  String get scanStatusCheckThis => 'इसे जांचें';

  @override
  String get scanStatusCouldntRead => 'पढ़ा नहीं गया';

  @override
  String get scanStatusTypedByYou => 'आपने लिखा';

  @override
  String get scanTypeTheName => 'नाम लिखें';

  @override
  String get scanICheckedThis => 'मैंने यह जांचा';

  @override
  String get scanTickLinesPrompt => 'जांची गई लाइनों पर टिक करें';

  @override
  String scanAddNMedicines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दवाइयां जोड़ें',
      one: '1 दवाई जोड़ें',
    );
    return '$_temp0';
  }

  @override
  String get scanPlusTypeOne => '+ एक लिखें';

  @override
  String get scanScanAgain => 'फिर स्कैन करें';
}
