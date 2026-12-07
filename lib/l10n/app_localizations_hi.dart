// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'MediRem';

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
      'MediRem केवल एक रिमाइंडर टूल है। यह कोई चिकित्सीय सलाह नहीं देता, न ही किसी बीमारी की पहचान करता है और न ही दवा की खुराक तय करता है। हमेशा अपने डॉक्टर या फ़ार्मासिस्ट के निर्देशों का पालन करें।';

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
}
