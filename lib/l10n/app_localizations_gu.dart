// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appName => 'MediRem';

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
      'MediRem ફક્ત એક રિમાઇન્ડર સાધન છે. તે કોઈ તબીબી સલાહ આપતું નથી, કોઈ રોગનું નિદાન કરતું નથી અને કેટલી માત્રા લેવી તે કહેતું નથી. હંમેશા તમારા ડૉક્ટર અથવા ફાર્માસિસ્ટની સૂચનાનું પાલન કરો.';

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
}
