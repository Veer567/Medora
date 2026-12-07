// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'MediRem';

  @override
  String get navToday => 'Today';

  @override
  String get navMedicines => 'Medicines';

  @override
  String get navInsights => 'Insights';

  @override
  String get navFamily => 'Family';

  @override
  String get navScanLabel => 'Scan prescription';

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String get slotMorning => 'Morning';

  @override
  String get slotAfternoon => 'Afternoon';

  @override
  String get slotEvening => 'Evening';

  @override
  String get slotNight => 'Night';

  @override
  String get actionTaken => 'Taken';

  @override
  String get actionTakeAll => 'Take all';

  @override
  String get actionSnooze => 'Snooze';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionAddMedicine => 'Add a medicine';

  @override
  String get actionScan => 'Scan';

  @override
  String get actionRefill => 'Refill';

  @override
  String get actionRefillTray => 'Refill tray';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी (Hindi)';

  @override
  String get languageGujarati => 'ગુજરાતી (Gujarati)';

  @override
  String get medicalDisclaimerTitle => 'Medical disclaimer';

  @override
  String get medicalDisclaimerBody =>
      'MediRem is a reminder tool. It doesn\'t give medical advice, doesn\'t diagnose anything and never tells you what dose to take. Always follow your doctor\'s or pharmacist\'s instructions.';

  @override
  String widgetNextPrefix(String time) {
    return 'Next · $time';
  }

  @override
  String get widgetHiddenMedicineName => 'Your next pill';

  @override
  String get widgetAllCaughtUp => 'All caught up today';

  @override
  String get widgetNoDoses => 'No doses scheduled';

  @override
  String get widgetTakenLabel => 'Taken';
}
