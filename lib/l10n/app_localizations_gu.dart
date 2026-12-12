// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appName => 'Medora';

  @override
  String get navToday => 'આજે';

  @override
  String get navMedicines => 'દવાઓ';

  @override
  String get navInsights => 'માહિતી';

  @override
  String get navFamily => 'પરિવાર';

  @override
  String get navScanLabel => 'પ્રિસ્ક્રિપ્શન સ્કેન કરો';

  @override
  String greetingMorning(String name) {
    return 'સુપ્રભાત, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'નમસ્તે, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'શુભ સાંજ, $name';
  }

  @override
  String get slotMorning => 'સવાર';

  @override
  String get slotAfternoon => 'બપોર';

  @override
  String get slotEvening => 'સાંજ';

  @override
  String get slotNight => 'રાત';

  @override
  String get actionTaken => 'લીધી';

  @override
  String get actionTakeAll => 'બધી લો';

  @override
  String get actionSnooze => 'પછીથી';

  @override
  String get actionSkip => 'છોડો';

  @override
  String get actionUndo => 'પાછું લાવો';

  @override
  String get actionAddMedicine => 'દવા ઉમેરો';

  @override
  String get actionScan => 'સ્કેન';

  @override
  String get actionRefill => 'રીફિલ';

  @override
  String get actionRefillTray => 'ટ્રે ભરો';

  @override
  String get settingsTitle => 'સેટિંગ્સ';

  @override
  String get languageLabel => 'ભાષા';

  @override
  String get languageSystem => 'ફોનની ભાષા';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageGujarati => 'ગુજરાતી';

  @override
  String get medicalDisclaimerTitle => 'તબીબી સૂચના';

  @override
  String get medicalDisclaimerBody =>
      'Medora ફક્ત એક રિમાઇન્ડર સાધન છે. તે કોઈ તબીબી સલાહ આપતું નથી, કોઈ રોગનું નિદાન કરતું નથી અને કેટલી માત્રા લેવી તે કહેતું નથી. હંમેશા તમારા ડૉક્ટર અથવા ફાર્માસિસ્ટની સૂચનાનું પાલન કરો.';

  @override
  String widgetNextPrefix(String time) {
    return 'આગલી · $time';
  }

  @override
  String get widgetHiddenMedicineName => 'તમારી આગલી દવા';

  @override
  String get widgetAllCaughtUp => 'આજની બધી દવાઓ લેવાઈ ગઈ';

  @override
  String get widgetNoDoses => 'કોઈ દવા નિર્ધારિત નથી';

  @override
  String get widgetTakenLabel => 'લીધી';

  @override
  String get nearbyPharmaciesTitle => 'નજીકની ફાર્મસીઓ';

  @override
  String get nearbyPharmaciesPrivacyNote =>
      'ખુલ્લું હોય ત્યારે જ તમારા અંદાજિત વિસ્તારનો ઉપયોગ કરે છે. તમારી દવાઓના નામ ક્યારેય મોકલવામાં આવતા નથી.';

  @override
  String get myPharmacySection => 'મારી ફાર્મસી';

  @override
  String get nearbySection => 'નજીક';

  @override
  String get viewList => 'યાદી';

  @override
  String get viewMap => 'નકશો';

  @override
  String get findingPharmacies =>
      'નજીકના મેડિકલ સ્ટોર અને ફાર્મસી શોધી રહ્યા છીએ...';

  @override
  String radiusBadge(String km) {
    return '$km કિમીમાં · સૌથી નજીક પહેલાં';
  }

  @override
  String get showMore5Km => '5 કિમીમાં વધુ જુઓ';

  @override
  String get expandingSearch => '5 કિમી સુધી શોધી રહ્યા છીએ...';

  @override
  String get savedOnPhone => 'આ ફોનમાં સાચવેલી';

  @override
  String get tagSaved => 'સાચવેલ';

  @override
  String get tagOpen => 'ખુલ્લું છે';

  @override
  String get tagClosed => 'બંધ છે';

  @override
  String get tagHoursUnknown => 'સમય ઉપલબ્ધ નથી';

  @override
  String get actionCall => 'કૉલ';

  @override
  String get actionDirections => 'દિશા';

  @override
  String get actionOpenMaps => 'મેપ્સ ખોલો';

  @override
  String get actionTryAgain => 'ફરી પ્રયાસ કરો';

  @override
  String get actionClose => 'બંધ કરો';

  @override
  String get actionBack => 'પાછા';

  @override
  String get actionRecenter => 'નકશો કેન્દ્રિત કરો';

  @override
  String get actionFullMap => 'પૂરો નકશો';

  @override
  String noPhoneListed(String name) {
    return '$name માટે ફોન નંબર ઉપલબ્ધ નથી';
  }

  @override
  String get notConfiguredTitle => 'આ બિલ્ડમાં નજીકની શોધ સેટ નથી';

  @override
  String get notConfiguredBody =>
      'સ્થાનિક મેડિકલ સ્ટોર જોવા માટે Google Places API કી સેટ કરો, અથવા સીધા મેપ્સ ખોલો.';

  @override
  String get locationPermTitle => 'લોકેશન પરવાનગી જરૂરી છે';

  @override
  String get locationPermPermanent =>
      'Medora માટે લોકેશન બંધ છે. નજીકની ફાર્મસી જોવા માટે \"એપ વાપરતી વખતે\" પરવાનગી આપો.';

  @override
  String get locationPermPrompt =>
      'નજીકના મેડિકલ સ્ટોર શોધવા અંદાજિત લોકેશનની પરવાનગી આપો. દવાઓના નામ ફોન બહાર જતા નથી.';

  @override
  String get actionOpenAppSettings => 'એપ સેટિંગ્સ ખોલો';

  @override
  String get actionAllowLocation => 'લોકેશન પરવાનગી આપો';

  @override
  String get locationOffTitle => 'લોકેશન બંધ છે';

  @override
  String get locationOffBody =>
      'ફોનની લોકેશન સેવા ચાલુ કરો અને ફરી પ્રયાસ કરો.';

  @override
  String get actionLocationSettings => 'લોકેશન સેટિંગ્સ';

  @override
  String get searchErrorTitle => 'ફાર્મસી શોધ સુધી પહોંચી શકાયું નહીં';

  @override
  String get searchErrorBody =>
      'તમારું ઇન્ટરનેટ અથવા API સેટઅપ તપાસો અને ફરી પ્રયાસ કરો. તમારી સાચવેલી ફાર્મસી ઑફલાઇન પણ કામ કરે છે.';

  @override
  String get empty2KmTitle => '2 કિમીમાં કોઈ ફાર્મસી મળી નથી';

  @override
  String get empty2KmBody =>
      'તમારા અંદાજિત વિસ્તારમાં 5 કિમી સુધી શોધ વિસ્તારો, અથવા Google Maps ખોલો.';

  @override
  String get empty5KmTitle => '5 કિમીમાં કોઈ ફાર્મસી મળી નથી';

  @override
  String get empty5KmBody =>
      'અમે 5 કિમીમાં મેડિકલ સ્ટોર અને ફાર્મસી શોધી. સીધા Google Maps માં શોધવાનો પ્રયાસ કરો.';

  @override
  String get mapUserMarkerTitle => 'તમારો અંદાજિત વિસ્તાર';

  @override
  String get mapNoCoordinatesNote =>
      'કેટલીક દુકાનોના નકશા કોઓર્ડિનેટ નથી અને તે માત્ર યાદીમાં દેખાય છે.';

  @override
  String get mapUnavailableTitle => 'ઇન્ટરેક્ટિવ નકશો ઉપલબ્ધ નથી';

  @override
  String get mapUnavailableBody =>
      'Google Maps શરૂ થઈ શક્યું નથી અથવા આ બિલ્ડમાં Maps SDK કી સેટ નથી. યાદી જુઓ અથવા Google Maps ખોલો.';

  @override
  String get findNearbyRowTitle => 'નજીકની ફાર્મસી શોધો';

  @override
  String get findNearbyRowSubtitle => 'યાદી અથવા નકશા પર મેડિકલ સ્ટોર શોધો';

  @override
  String get distanceApproxSuffix => 'આશરે';

  @override
  String get osmFallbackNote =>
      'Google Places કી સેટ નથી — નજીકના મફત OpenStreetMap પરિણામો બતાવવામાં આવી રહ્યા છે.';

  @override
  String get settingsPeople => 'લોકો';

  @override
  String get settingsReminders => 'રિમાઇન્ડર';

  @override
  String get settingsRefills => 'રીફિલ અને ફાર્મસી';

  @override
  String get settingsPrivacy => 'ગોપનીયતા અને સુરક્ષા';

  @override
  String get settingsBackup => 'બેકઅપ અને ડેટા';

  @override
  String get settingsAppearance => 'દેખાવ';

  @override
  String get settingsHelp => 'મદદ અને માહિતી';

  @override
  String get settingsYourName => 'તમારું નામ';

  @override
  String get guestTitle => 'તમે Medora ને ગેસ્ટ તરીકે વાપરી રહ્યા છો';

  @override
  String get guestBody =>
      'બધું એકાઉન્ટ વગર કામ કરે છે. ફક્ત પરિવારને જોડવા માટે જ સાઇન ઇન કરો.';

  @override
  String get signInWithGoogle => 'Google વડે સાઇન ઇન કરો';

  @override
  String get signingIn => 'સાઇન ઇન થઈ રહ્યું છે...';

  @override
  String get signedInTag => 'સાઇન ઇન';

  @override
  String get remindersMayBeLate => 'રિમાઇન્ડર મોડાં આવી શકે છે';

  @override
  String get alertNotifsOff => 'Medora માટે સૂચનાઓ બંધ છે.';

  @override
  String get alertExactOff => 'Medora માટે \"અલાર્મ અને રિમાઇન્ડર\" બંધ છે.';

  @override
  String get alertBatterySaving =>
      'આ ફોન પર બેટરી બચત રિમાઇન્ડરમાં વિલંબ કરી શકે છે.';

  @override
  String get actionFix => 'ઠીક કરો';

  @override
  String get actionDismiss => 'કાઢી નાખો';

  @override
  String get personMe => 'હું';

  @override
  String get namesHiddenLock => 'લોક સ્ક્રીન પર નામ છુપાયેલા છે';

  @override
  String get namesShownLock => 'લોક સ્ક્રીન પર નામ દેખાય છે';

  @override
  String get appLockOnSummary => 'એપ લોક ચાલુ';

  @override
  String lastBackupSummary(String date) {
    return 'છેલ્લો બેકઅપ: $date';
  }

  @override
  String get neverLabel => 'ક્યારેય નહીં';

  @override
  String appearanceSummaryText(String theme, String timeFormat) {
    return '$theme થીમ · $timeFormat સમય';
  }

  @override
  String get refillsAlertsOff => 'ચેતવણી બંધ';

  @override
  String get refillsAlertsOn => 'ચેતવણી ચાલુ';

  @override
  String refillsAlertsAt(String days) {
    return '$days દિવસ પહેલા ચેતવણી';
  }

  @override
  String refillsAlertsAtPair(int first, int second) {
    return '$first અને $second દિવસ પહેલા ચેતવણી';
  }

  @override
  String get refillsAlertsAtOneDay => '1 દિવસ પહેલા ચેતવણી';

  @override
  String get themeTitle => 'થીમ';

  @override
  String get themeSystem => 'સિસ્ટમ';

  @override
  String get themeLight => 'લાઇટ';

  @override
  String get themeDark => 'ડાર્ક';

  @override
  String get timeFormatTitle => 'સમય ફોર્મેટ';

  @override
  String get timeFormatSystem => 'સિસ્ટમ';

  @override
  String get timeFormat12h => '12-કલાક';

  @override
  String get timeFormat24h => '24-કલાક';

  @override
  String get languageShortSystem => 'સિસ્ટમ';

  @override
  String get languageShortEnglish => 'English';

  @override
  String get languageShortHindi => 'हिन्दी';

  @override
  String get languageShortGujarati => 'ગુજરાતી';

  @override
  String get largerTextTitle => 'મોટા અક્ષરો';

  @override
  String get lidSoundTitle => 'ઢાંકણનો અવાજ';

  @override
  String get reduceMotionTitle => 'ઓછું એનિમેશન';

  @override
  String get addPersonButton => '+ વ્યક્તિ ઉમેરો';

  @override
  String get slotTimesHelp =>
      'સ્લોટ સમય નવી દવાઓ માટે છે. બદલવાથી જૂની દવાઓ બદલાતી નથી.';

  @override
  String get advancedTitle => 'એડવાન્સ્ડ';

  @override
  String get advancedSubtitle => 'ફરી યાદ, અવાજ, દિવસની શરૂઆત, ટાઇમ ઝોન';

  @override
  String get countMissedAfter => 'ચૂકી ગયેલ ગણવાનો સમય';

  @override
  String get dayStartsAt => 'તમારો દિવસ શરૂ થાય છે';

  @override
  String get dayStartsSubtitle => 'મધ્યરાત્રિ પછીની માત્રા આગલા દિવસની ગણાશે';

  @override
  String get remindAgainTitle => 'ફરી યાદ અપાવો';

  @override
  String get remindAgainSubtitle => 'જવાબ ન આપો તો. જવાબ આપતા જ બંધ થાય છે.';

  @override
  String get waitBetweenReminders => 'રિમાઇન્ડર વચ્ચે રાહ જુઓ';

  @override
  String get reminderSoundTitle => 'રિમાઇન્ડર અવાજ';

  @override
  String get soundChime => 'ચાઇમ';

  @override
  String get soundBell => 'ઘંટડી';

  @override
  String get soundSoft => 'સોફ્ટ';

  @override
  String get vibrateTitle => 'વાઇબ્રેટ';

  @override
  String get tzChangeTitle => 'ટાઇમ ઝોન બદલાય તો';

  @override
  String get tzAsk => 'મને પૂછો';

  @override
  String get tzFollow => 'ફોન મુજબ';

  @override
  String get tzHome => 'ઘરનો સમય રાખો';

  @override
  String get batteryReliableTitle => 'રિમાઇન્ડર વિશ્વસનીય રાખો';

  @override
  String get batteryReliableSubtitle =>
      'Xiaomi, Oppo, Samsung માટે બેટરી સેટિંગ્સ';

  @override
  String get dndTitle => 'ડુ નોટ ડિસ્ટર્બ';

  @override
  String get dndSubtitle => 'રિમાઇન્ડર કેવી રીતે કામ કરે છે';

  @override
  String get hideAdvanced => 'એડવાન્સ્ડ છુપાવો';

  @override
  String minutesShort(int min) {
    return '$min મિનિટ';
  }

  @override
  String get offLabel => 'બંધ';

  @override
  String get refillAlertsTitle => 'રીફિલ ચેતવણી';

  @override
  String get warnMeDaysLabel => 'આટલા દિવસ બાકી હોય ત્યારે ચેતવણી આપો:';

  @override
  String get keepAtLeastOne => 'ઓછામાં ઓછું એક રાખો';

  @override
  String get tellMeAt => 'આ સમયે જણાવો';

  @override
  String get myPharmacyTitle => 'મારી ફાર્મસી';

  @override
  String get notSavedYet => 'હજી સાચવેલ નથી';

  @override
  String get hideNamesLockTitle => 'લોક સ્ક્રીન પર નામ છુપાવો';

  @override
  String get appLockTitle => 'એપ લોક';

  @override
  String get appLockNeedScreenLock =>
      'પહેલા આ ફોન પર સ્ક્રીન લોક અથવા બાયોમેટ્રિક સેટ કરો.';

  @override
  String get lockDelayTitle => 'છોડ્યા પછી લોક વિલંબ';

  @override
  String get lockDelayImmediate => 'તરત જ';

  @override
  String get lockDelay1Min => '1 મિનિટ';

  @override
  String get lockDelay5Min => '5 મિનિટ';

  @override
  String get privacyFooterNote =>
      'એક એપ લોક ફોનના બધા સભ્યોને લાગુ પડે છે. નામ છુપાયેલા હોય ત્યારે લોક સ્ક્રીન \"Medora: દવાનો સમય\" બતાવે છે.';

  @override
  String backupLead(String date) {
    return 'કોઈ એકાઉન્ટ કે ક્લાઉડ કોપી નથી. છેલ્લો બેકઅપ: $date';
  }

  @override
  String get backUpNow => 'હમણાં બેકઅપ લો';

  @override
  String get restoreAction => 'રીસ્ટોર કરો';

  @override
  String get deletedMedicinesTitle => 'કાઢેલી દવાઓ';

  @override
  String get exportMyDataTitle => 'મારો ડેટા એક્સપોર્ટ કરો';

  @override
  String get deleteAllDataTitle => 'આ ફોનનો બધો ડેટા કાઢી નાખો';

  @override
  String get helpFaqTitle => 'મદદ અને FAQ';

  @override
  String get reportProblemTitle => 'સમસ્યાની જાણ કરો';

  @override
  String get sendFeedbackTitle => 'પ્રતિસાદ મોકલો';

  @override
  String get rateMedoraTitle => 'Medora ને રેટ કરો';

  @override
  String get shareAppTitle => 'એપ શેર કરો';

  @override
  String get aboutMedoraTitle => 'Medora વિશે';

  @override
  String get privacyPolicyTitle => 'ગોપનીયતા નીતિ';

  @override
  String get termsOfUseTitle => 'ઉપયોગની શરતો';

  @override
  String get openSourceLicencesTitle => 'ઓપન-સોર્સ લાયસન્સ';

  @override
  String get replayWelcomeTitle => 'સ્વાગત ફરી જુઓ';

  @override
  String versionShort(String version) {
    return 'વર્ઝન $version';
  }

  @override
  String get easyModeTitle => 'સરળ મોડ';

  @override
  String get easyModeOnLabel => 'ચાલુ';

  @override
  String get easyModeOffLabel => 'બંધ';

  @override
  String get easyModeIntroTitle => 'કોઈના માટે Medora સરળ બનાવો';

  @override
  String get easyModeIntroBody =>
      'સરળ મોડ એક મોટી સ્ક્રીન બતાવે છે: અત્યારે શું લેવું, અને એક મોટું બટન. મોટા અક્ષરો, કોઈ મેનૂ નહીં, અને તમને કોલ કરવા મદદ બટન. તમે બધું એકવાર સેટ કરો.';

  @override
  String get easyModeSetupButton => 'સરળ મોડ સેટ કરો';

  @override
  String get easyModeIsOnCardTitle => 'સરળ મોડ ચાલુ છે';

  @override
  String easyModeHelperSummary(String name, String phone) {
    return 'મદદનીશ: $name · $phone';
  }

  @override
  String get easyModeHelperNotSet => 'મદદનીશ: સેટ નથી';

  @override
  String get easyChangeHelperContact => 'મદદનીશ સંપર્ક બદલો';

  @override
  String get easyTestFullScreenReminder => 'ટેસ્ટ રિમાઇન્ડર મોકલો';

  @override
  String get easyBackToEasyMode => 'સરળ મોડ પર પાછા જાઓ';

  @override
  String get easyTurnOffTitle => 'સરળ મોડ બંધ કરવો છે?';

  @override
  String get easyTurnOffBody =>
      'આખી એપ અને બધા મેનૂ પાછા આવશે. તમે ગમે ત્યારે સરળ મોડ ફરી ચાલુ કરી શકો છો.';

  @override
  String get easyTurnOffButton => 'સરળ મોડ બંધ કરો';

  @override
  String get easyTurnOffConfirm => 'બંધ કરો';

  @override
  String get easyAutoReadAloudTitle => 'રિમાઇન્ડર આપમેળે વાંચી સંભળાવો';

  @override
  String get easyWizardStep1Title => 'આ ફોન કોણ વાપરશે?';

  @override
  String get easyWizardStep1Body =>
      'સરળ મોડ એક મોટી સ્ક્રીન અને એક મોટું બટન બતાવે છે. તમે, મદદનીશ, બધું સેટ કરો છો.';

  @override
  String get easyWizardWhoMe => 'હું';

  @override
  String get easyWizardWhoMeDesc => 'આખી એપ, બધી સુવિધાઓ સાથે';

  @override
  String get easyWizardWhoSimple => 'જેમને સરળ રીત જોઈએ છે';

  @override
  String get easyWizardWhoSimpleDesc => 'સરળ મોડ: મોટા બટનો, એક કામ';

  @override
  String get easyWizardStep2Title => 'મદદ માટે તેઓ કોને કોલ કરે?';

  @override
  String get easyWizardStep2Body =>
      'આ વ્યક્તિ મદદ ટેબ અને દરેક રિમાઇન્ડર પર દેખાય છે.';

  @override
  String get easyWizardHelperNameHint => 'નામ, જેમ કે પ્રિયા';

  @override
  String get easyWizardHelperNameLabel => 'મદદનીશનું નામ';

  @override
  String get easyWizardHelperPhoneHint => 'ફોન નંબર';

  @override
  String get easyWizardHelperPhoneLabel => 'મદદનીશનો ફોન';

  @override
  String get easyWizardMissedAlertTitle => 'ગોળીઓ ચૂકી જવાય તો તેમને જણાવો';

  @override
  String get easyWizardMissedAlertSub => 'બંને ફોન પર ફેમિલી મોડ જરૂરી છે';

  @override
  String get easyWizardStep3Title => 'મદદનીશ પિન સેટ કરો';

  @override
  String get easyWizardStep3Body =>
      'ચાર અંકો. ફક્ત તમે તેનો ઉપયોગ સેટિંગ બદલવા કે સરળ મોડ બંધ કરવા કરો છો.';

  @override
  String get easyWizardPinHint => '4 અંકો';

  @override
  String get easyWizardPinLabel => 'મદદનીશ પિન';

  @override
  String get easyWizardPinResetNote =>
      'જો ભૂલી જવાય, તો ફોનના પોતાના લોકથી રીસેટ કરી શકાય છે.';

  @override
  String get easyWizardStep4Title => 'રિમાઇન્ડર કામ કરે છે કે નહીં તપાસો';

  @override
  String get easyWizardStep4Body => 'જ્યારે તમે તેમની સાથે હોવ ત્યારે આ તપાસો.';

  @override
  String get easyWizardCheckNotifs => 'સૂચનાઓ';

  @override
  String get easyWizardCheckAlarms => 'એલાર્મ અને રિમાઇન્ડર';

  @override
  String get easyWizardCheckBattery => 'બેટરી સેવિંગ';

  @override
  String get easyWizardStatusAllowed => 'મંજૂર';

  @override
  String get easyWizardStatusOff => 'બંધ';

  @override
  String get easyWizardStatusUnrestricted => 'મર્યાદા વિના';

  @override
  String get easyWizardStatusRestricted => 'મર્યાદિત';

  @override
  String get easyWizardTestReminderButton => 'હમણાં ટેસ્ટ રિમાઇન્ડર મોકલો';

  @override
  String get easyWizardTestReminderHint =>
      'તેમને એકવાર \"મેં લીધી\" દબાવવા કહો, જેથી તેઓ જાણે શું કરવું.';

  @override
  String get easyWizardContinue => 'આગળ વધો';

  @override
  String get easyWizardTurnOn => 'સરળ મોડ ચાલુ કરો';

  @override
  String get easyWizardCancel => 'રદ કરો';

  @override
  String get easyWizardErrHelperName => 'મદદનીશનું નામ લખો';

  @override
  String get easyWizardErrHelperPhone => 'સાચો ફોન નંબર લખો';

  @override
  String get easyWizardErrPin => 'પિનમાં 4 અંકો હોવા જોઈએ';

  @override
  String get easyNavToday => 'આજ';

  @override
  String get easyNavHelp => 'મદદ';

  @override
  String get easyGreetingMorning => 'સુપ્રભાત';

  @override
  String get easyGreetingAfternoon => 'નમસ્તે';

  @override
  String get easyGreetingEvening => 'શુભ સાંજ';

  @override
  String get easyTakeNow => 'અત્યારે લો';

  @override
  String easyNextAt(String time) {
    return 'આગલી $time વાગ્યે';
  }

  @override
  String get easyITookIt => 'મેં લીધી';

  @override
  String easyWillRemindAt(String time) {
    return 'હું $time વાગ્યે યાદ અપાવીશ.';
  }

  @override
  String get easyTakenWellDone => 'લીધી. ખૂબ સરસ!';

  @override
  String get easyOopsUndo => 'ભૂલથી દબાયું, પાછું લો';

  @override
  String easyMissedTitle(String time) {
    return 'કદાચ તમારી $time ની ગોળીઓ ચૂકી ગઈ છે';
  }

  @override
  String get easyMissedQuestion => 'શું તમે તે લીધી હતી?';

  @override
  String get easyYesITookThem => 'હા, મેં લીધી';

  @override
  String get easyNoSkipThem => 'ના, છોડી દો';

  @override
  String easyNotSureCall(String name) {
    return 'ખાતરી નથી? $name ને કોલ કરો.';
  }

  @override
  String get easyAllDoneToday => 'આજની બધી દવાઓ થઈ ગઈ';

  @override
  String get easyTodayListHeading => 'આજ';

  @override
  String get easyTimelineLater => 'પછી';

  @override
  String get easyTimelineDone => 'થઈ ગયું';

  @override
  String get easyTimelineMissed => 'ચૂકી ગયેલી';

  @override
  String get easyHelpTitle => 'મદદ જોઈએ છે?';

  @override
  String easyHelpCallSub(String name) {
    return '$name ને કોલ કરો.';
  }

  @override
  String easyCallHelperButton(String name) {
    return '$name ને કોલ કરો';
  }

  @override
  String get easyReadAloudButton => 'આજની ગોળીઓ સાંભળો';

  @override
  String get easyForHelpersLink => 'મદદનીશો માટે';

  @override
  String get easyHelpYourFamily => 'તમારા પરિવાર';

  @override
  String get easyPinSheetTitle => 'મદદનીશ પિન';

  @override
  String get easyPinSheetBody => 'મદદનીશ સેટિંગ ખોલવા 4-અંકનો પિન નાખો.';

  @override
  String get easyPinOpenButton => 'ખોલો';

  @override
  String easyPinWrongError(int left) {
    return 'આ પિન સાચો નથી ($left પ્રયત્નો બાકી)';
  }

  @override
  String easyPinLockedError(int seconds) {
    return 'ઘણા ખોટા પ્રયત્નો. $seconds સેકન્ડ રાહ જુઓ.';
  }

  @override
  String get easyPinForgotLink => 'પિન ભૂલી ગયા? ફોન લોકથી ખોલો';

  @override
  String get easyPinResetTitle => 'નવો મદદનીશ પિન સેટ કરો';

  @override
  String get easyPinResetBody => 'નવો 4-અંકનો મદદનીશ પિન પસંદ કરો.';

  @override
  String get easyPinSaveNew => 'નવો પિન સાચવો';

  @override
  String get easyPinDeviceLockMissing =>
      'પહેલા સિસ્ટમ સેટિંગમાં ફોનનો સ્ક્રીન લોક સેટ કરો.';

  @override
  String easyReminderSlotTitle(String slot) {
    return 'તમારી $slot ની ગોળીઓનો સમય થયો છે';
  }

  @override
  String get easyReminderSlotMorning => 'સવાર';

  @override
  String get easyReminderSlotAfternoon => 'બપોર';

  @override
  String get easyReminderSlotEvening => 'સાંજ';

  @override
  String get easyReminderSlotNight => 'રાત';

  @override
  String get easyRemindMe10Min => '10 મિનિટમાં ફરી યાદ અપાવો';

  @override
  String get easyReadAloudShort => 'સાંભળો';

  @override
  String get easyStopReading => 'રોકો';

  @override
  String get easyReadingNow => 'વાંચી સંભળાવે છે...';

  @override
  String get easyTtsAllDone => 'આજે લેવા માટે કોઈ ગોળી બાકી નથી.';

  @override
  String easyTtsNextPills(String time, String items) {
    return 'આગલી, $time વાગ્યે: $items';
  }

  @override
  String easyCallUnavailable(String phone) {
    return '$phone માટે ફોન ડાયલર ખૂલી શક્યો નહીં';
  }

  @override
  String get easyReminderSnoozedNote => 'હું 10 મિનિટમાં ફરી યાદ અપાવીશ.';

  @override
  String get scanAskBeforeUploadTitle => 'દર વખતે મને પૂછો';

  @override
  String get scanAskBeforeUploadSubtitle =>
      'ક્રોપ કરેલ પ્રિસ્ક્રિપ્શન ફોટો મોકલતા પહેલાં પૂછો';

  @override
  String get scanSheetTitle => 'પ્રિસ્ક્રિપ્શન સ્કેન કરો';

  @override
  String get scanCloseLabel => 'સ્કેન શીટ બંધ કરો';

  @override
  String get scanCaptureTips =>
      'ટિપ્સ: કાગળ સીધો રાખો, સારો પ્રકાશ હોય, પડછાયો ન પડે, સ્થિર પકડો. એક સમયે એક દવાની લાઇન ક્રોપ કરો અને નામ દૂર કરો.';

  @override
  String get scanPrivacyOnDevice =>
      'ફક્ત આ ફોન પર જ પ્રોસેસ થાય છે. કંઈ પણ અપલોડ કે સેવ થતું નથી.';

  @override
  String get scanCameraDenied =>
      'કેમેરાની મંજૂરી નકારી છે. સેટિંગમાં મંજૂરી આપો અથવા નામ લખો.';

  @override
  String get scanCameraUnavailable =>
      'અહીં કેમેરા પ્રીવ્યૂ ઉપલબ્ધ નથી. નમૂનો પસંદ કરો અથવા નામ લખો.';

  @override
  String get scanStartingCamera => 'કેમેરા શરૂ થઈ રહ્યો છે...';

  @override
  String get scanRetryCamera => 'કેમેરા ફરી ચલાવો';

  @override
  String get scanCaptureAndCrop => 'ફોટો લો અને ક્રોપ કરો';

  @override
  String get scanTryPrinted => 'પ્રિન્ટેડ પટ્ટી';

  @override
  String get scanTryHandwritten => 'હસ્તલિખિત';

  @override
  String get scanTypeInstead => 'તેને બદલે લખો';

  @override
  String get scanCropTitle => 'ક્રોપ અને સીધું કરો';

  @override
  String get scanCropHint =>
      'એક સમયે એક દવાની લાઇન ક્રોપ કરો અને દર્દી કે ડૉક્ટરના નામ દૂર કરો.';

  @override
  String get scanEnhanceToggle => 'ગ્રેસ્કેલ અને સ્પષ્ટ અક્ષરો';

  @override
  String get scanReadCropped => 'ક્રોપ કરેલો ભાગ વાંચો';

  @override
  String get scanTriageTitle => 'આ હસ્તલિખિત લાગે છે';

  @override
  String scanTriageBody(int matched, int total) {
    return 'તમારી દવાઓની યાદી સાથે $total માંથી ફક્ત $matched શબ્દો મેળ ખાતા હતા. ફોન પર હસ્તાક્ષર વાંચવું વિશ્વસનીય નથી, તેથી પસંદ કરો:';
  }

  @override
  String get scanTriageReadAiTitle => 'AI થી વાંચો';

  @override
  String get scanTriageReadAiSub =>
      'વાંચવા માટે ક્રોપ કરેલ ફોટો ઇન્ટરનેટ પર મોકલાય છે, પછી તમે દરેક લાઇન તપાસો છો. દર વખતે તમારી મંજૂરી જરૂરી છે.';

  @override
  String get scanTriageReadAiButton => 'AI થી વાંચો';

  @override
  String get scanTriageTypeTitle => 'હું જાતે લખીશ';

  @override
  String get scanTriageTypeSub =>
      'દવાઓની યાદીમાં ઝડપી શોધ. ફોનમાંથી કંઈ બહાર જતું નથી.';

  @override
  String get scanTriageTypeButton => 'હું જાતે લખીશ';

  @override
  String get scanConsentTitle => 'શું આ ફોટો વાંચવા માટે મોકલીએ?';

  @override
  String get scanConsentBullet1 => 'ફક્ત તમે પસંદ કરેલ ક્રોપ ફોટો જ મોકલાય છે.';

  @override
  String get scanConsentBullet2 =>
      'તે સેવ થતો નથી અને તેની સાથે સ્થાન કે ફોનની વિગતો જતી નથી.';

  @override
  String get scanConsentBullet3 => 'ખાતરી કરો કે નામ ક્રોપ કરીને દૂર કર્યા છે.';

  @override
  String get scanConsentBullet4 =>
      'ઉમેરતા પહેલાં તમે દરેક પરિણામ જાતે તપાસો છો.';

  @override
  String get scanConsentSend => 'ફોટો મોકલો';

  @override
  String get scanConsentDontSend => 'મોકલશો નહીં';

  @override
  String get scanAiUnavailableTitle => 'AI વાંચન હજી ઉપલબ્ધ નથી';

  @override
  String get scanAiUnavailableBody =>
      'ઓનલાઈન હસ્તાક્ષર વાંચન આગળના અપડેટમાં આવશે. તમારા ફોનમાંથી કંઈ મોકલાયું નથી. સુરક્ષિત રીતે દવા ઉમેરવા જાતે લખો.';

  @override
  String get scanTypeTitle => 'દવા લખો';

  @override
  String get scanTypeSub => 'નામ લખવાનું શરૂ કરો. તમારી યાદી સૂચનો બતાવે છે.';

  @override
  String get scanTypeSearchHint => 'દા.ત. Dolo';

  @override
  String scanUseAsTyped(String name) {
    return '\"$name\" લખ્યા મુજબ વાપરો';
  }

  @override
  String get scanPasteLinesToggle =>
      'અથવા આખા પ્રિસ્ક્રિપ્શનની લાઇનો પેસ્ટ કરો';

  @override
  String get scanReadPrescription => 'પ્રિસ્ક્રિપ્શન વાંચો';

  @override
  String get scanReviewTitle => 'દરેક દવા તપાસો';

  @override
  String get scanReviewNoMeds => 'કોઈ દવા મળી નહીં';

  @override
  String get scanReviewEmptyBody =>
      'આ સ્કેનમાંથી દવાઓ વાંચી શકાઈ નહીં. નજીકથી સ્કેન કરો અથવા નામ લખો.';

  @override
  String get scanReviewWarning =>
      'હસ્તાક્ષર ખોટા વંચાઈ શકે છે. દરેક લાઇન તમારા પ્રિસ્ક્રિપ્શન સાથે સરખાવો અથવા ફાર્માસિસ્ટને પૂછો. તમે \"મેં આ તપાસ્યું\" ટિક ન કરો ત્યાં સુધી કંઈ ઉમેરાતું નથી.';

  @override
  String get scanStatusLooksRight => 'બરાબર લાગે છે';

  @override
  String get scanStatusCheckThis => 'આ તપાસો';

  @override
  String get scanStatusCouldntRead => 'વાંચી શકાયું નહીં';

  @override
  String get scanStatusTypedByYou => 'તમે લખેલું';

  @override
  String get scanTypeTheName => 'નામ લખો';

  @override
  String get scanICheckedThis => 'મેં આ તપાસ્યું';

  @override
  String get scanTickLinesPrompt => 'તપાસેલી લાઇનો ટિક કરો';

  @override
  String scanAddNMedicines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count દવાઓ ઉમેરો',
      one: '1 દવા ઉમેરો',
    );
    return '$_temp0';
  }

  @override
  String get scanPlusTypeOne => '+ એક લખો';

  @override
  String get scanScanAgain => 'ફરી સ્કેન કરો';
}
