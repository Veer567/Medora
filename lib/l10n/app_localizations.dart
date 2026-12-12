import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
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
    Locale('gu'),
    Locale('hi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Medora'**
  String get appName;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get navMedicines;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @navFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get navFamily;

  /// No description provided for @navScanLabel.
  ///
  /// In en, this message translates to:
  /// **'Scan prescription'**
  String get navScanLabel;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String greetingEvening(String name);

  /// No description provided for @slotMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get slotMorning;

  /// No description provided for @slotAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get slotAfternoon;

  /// No description provided for @slotEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get slotEvening;

  /// No description provided for @slotNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get slotNight;

  /// No description provided for @actionTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get actionTaken;

  /// No description provided for @actionTakeAll.
  ///
  /// In en, this message translates to:
  /// **'Take all'**
  String get actionTakeAll;

  /// No description provided for @actionSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get actionSnooze;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionAddMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine'**
  String get actionAddMedicine;

  /// No description provided for @actionScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get actionScan;

  /// No description provided for @actionRefill.
  ///
  /// In en, this message translates to:
  /// **'Refill'**
  String get actionRefill;

  /// No description provided for @actionRefillTray.
  ///
  /// In en, this message translates to:
  /// **'Refill tray'**
  String get actionRefillTray;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी (Hindi)'**
  String get languageHindi;

  /// No description provided for @languageGujarati.
  ///
  /// In en, this message translates to:
  /// **'ગુજરાતી (Gujarati)'**
  String get languageGujarati;

  /// No description provided for @medicalDisclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical disclaimer'**
  String get medicalDisclaimerTitle;

  /// No description provided for @medicalDisclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'Medora is a reminder tool. It doesn\'t give medical advice, doesn\'t diagnose anything and never tells you what dose to take. Always follow your doctor\'s or pharmacist\'s instructions.'**
  String get medicalDisclaimerBody;

  /// No description provided for @widgetNextPrefix.
  ///
  /// In en, this message translates to:
  /// **'Next · {time}'**
  String widgetNextPrefix(String time);

  /// No description provided for @widgetHiddenMedicineName.
  ///
  /// In en, this message translates to:
  /// **'Your next pill'**
  String get widgetHiddenMedicineName;

  /// No description provided for @widgetAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up today'**
  String get widgetAllCaughtUp;

  /// No description provided for @widgetNoDoses.
  ///
  /// In en, this message translates to:
  /// **'No doses scheduled'**
  String get widgetNoDoses;

  /// No description provided for @widgetTakenLabel.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get widgetTakenLabel;

  /// No description provided for @nearbyPharmaciesTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby pharmacies'**
  String get nearbyPharmaciesTitle;

  /// No description provided for @nearbyPharmaciesPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Uses your approximate area only while open. Never sends your medicine names.'**
  String get nearbyPharmaciesPrivacyNote;

  /// No description provided for @myPharmacySection.
  ///
  /// In en, this message translates to:
  /// **'MY PHARMACY'**
  String get myPharmacySection;

  /// No description provided for @nearbySection.
  ///
  /// In en, this message translates to:
  /// **'NEARBY'**
  String get nearbySection;

  /// No description provided for @viewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get viewList;

  /// No description provided for @viewMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get viewMap;

  /// No description provided for @findingPharmacies.
  ///
  /// In en, this message translates to:
  /// **'Finding nearby medical stores & pharmacies...'**
  String get findingPharmacies;

  /// No description provided for @radiusBadge.
  ///
  /// In en, this message translates to:
  /// **'Within {km} km · sorted nearest first'**
  String radiusBadge(String km);

  /// No description provided for @showMore5Km.
  ///
  /// In en, this message translates to:
  /// **'Show more within 5 km'**
  String get showMore5Km;

  /// No description provided for @expandingSearch.
  ///
  /// In en, this message translates to:
  /// **'Searching up to 5 km...'**
  String get expandingSearch;

  /// No description provided for @savedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get savedOnPhone;

  /// No description provided for @tagSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get tagSaved;

  /// No description provided for @tagOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tagOpen;

  /// No description provided for @tagClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get tagClosed;

  /// No description provided for @tagHoursUnknown.
  ///
  /// In en, this message translates to:
  /// **'Hours unknown'**
  String get tagHoursUnknown;

  /// No description provided for @actionCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get actionCall;

  /// No description provided for @actionDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get actionDirections;

  /// No description provided for @actionOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Open Maps'**
  String get actionOpenMaps;

  /// No description provided for @actionTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionTryAgain;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionRecenter.
  ///
  /// In en, this message translates to:
  /// **'Recenter map'**
  String get actionRecenter;

  /// No description provided for @actionFullMap.
  ///
  /// In en, this message translates to:
  /// **'Full map'**
  String get actionFullMap;

  /// No description provided for @noPhoneListed.
  ///
  /// In en, this message translates to:
  /// **'No phone number listed for {name}'**
  String noPhoneListed(String name);

  /// No description provided for @notConfiguredTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby search is not configured in this build'**
  String get notConfiguredTitle;

  /// No description provided for @notConfiguredBody.
  ///
  /// In en, this message translates to:
  /// **'Configure a restricted Google Places API key to load local medical stores, or open Google Maps directly.'**
  String get notConfiguredBody;

  /// No description provided for @locationPermTitle.
  ///
  /// In en, this message translates to:
  /// **'Location permission needed'**
  String get locationPermTitle;

  /// No description provided for @locationPermPermanent.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off in settings for Medora. Allow \"While using the app\" to see nearby pharmacies.'**
  String get locationPermPermanent;

  /// No description provided for @locationPermPrompt.
  ///
  /// In en, this message translates to:
  /// **'Allow approximate location while using Medora to find nearby medical stores. No medicine names leave this phone.'**
  String get locationPermPrompt;

  /// No description provided for @actionOpenAppSettings.
  ///
  /// In en, this message translates to:
  /// **'Open app settings'**
  String get actionOpenAppSettings;

  /// No description provided for @actionAllowLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get actionAllowLocation;

  /// No description provided for @locationOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off'**
  String get locationOffTitle;

  /// No description provided for @locationOffBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services on your phone, then try again.'**
  String get locationOffBody;

  /// No description provided for @actionLocationSettings.
  ///
  /// In en, this message translates to:
  /// **'Location settings'**
  String get actionLocationSettings;

  /// No description provided for @searchErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach pharmacy search'**
  String get searchErrorTitle;

  /// No description provided for @searchErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection or API setup and try again. Your saved pharmacy still works offline.'**
  String get searchErrorBody;

  /// No description provided for @empty2KmTitle.
  ///
  /// In en, this message translates to:
  /// **'No pharmacies found within 2 km'**
  String get empty2KmTitle;

  /// No description provided for @empty2KmBody.
  ///
  /// In en, this message translates to:
  /// **'Expand your search to 5 km using your approximate area, or open Google Maps.'**
  String get empty2KmBody;

  /// No description provided for @empty5KmTitle.
  ///
  /// In en, this message translates to:
  /// **'No pharmacies found within 5 km'**
  String get empty5KmTitle;

  /// No description provided for @empty5KmBody.
  ///
  /// In en, this message translates to:
  /// **'We searched medical stores and pharmacies within 5 km of your approximate area. Try searching directly in Google Maps.'**
  String get empty5KmBody;

  /// No description provided for @mapUserMarkerTitle.
  ///
  /// In en, this message translates to:
  /// **'Your approximate area'**
  String get mapUserMarkerTitle;

  /// No description provided for @mapNoCoordinatesNote.
  ///
  /// In en, this message translates to:
  /// **'Some shops have no map coordinates and appear in the list only.'**
  String get mapNoCoordinatesNote;

  /// No description provided for @mapUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Interactive map unavailable'**
  String get mapUnavailableTitle;

  /// No description provided for @mapUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Google Maps could not initialize or no Maps SDK key is configured in this build. Use List view or open Google Maps.'**
  String get mapUnavailableBody;

  /// No description provided for @findNearbyRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Find nearby pharmacies'**
  String get findNearbyRowTitle;

  /// No description provided for @findNearbyRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Search medical stores on list or map'**
  String get findNearbyRowSubtitle;

  /// No description provided for @distanceApproxSuffix.
  ///
  /// In en, this message translates to:
  /// **'approx.'**
  String get distanceApproxSuffix;

  /// No description provided for @osmFallbackNote.
  ///
  /// In en, this message translates to:
  /// **'Google Places key not configured — showing free OpenStreetMap results nearby.'**
  String get osmFallbackNote;

  /// No description provided for @settingsPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get settingsPeople;

  /// No description provided for @settingsReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// No description provided for @settingsRefills.
  ///
  /// In en, this message translates to:
  /// **'Refills and pharmacy'**
  String get settingsRefills;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy and security'**
  String get settingsPrivacy;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup and data'**
  String get settingsBackup;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help and about'**
  String get settingsHelp;

  /// No description provided for @settingsYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get settingsYourName;

  /// No description provided for @guestTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re using Medora as a guest'**
  String get guestTitle;

  /// No description provided for @guestBody.
  ///
  /// In en, this message translates to:
  /// **'Everything works without an account. Sign in only if you want to link family.'**
  String get guestBody;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get signingIn;

  /// No description provided for @signedInTag.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get signedInTag;

  /// No description provided for @remindersMayBeLate.
  ///
  /// In en, this message translates to:
  /// **'Reminders may be late'**
  String get remindersMayBeLate;

  /// No description provided for @alertNotifsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for Medora.'**
  String get alertNotifsOff;

  /// No description provided for @alertExactOff.
  ///
  /// In en, this message translates to:
  /// **'\"Alarms & reminders\" is turned off for Medora.'**
  String get alertExactOff;

  /// No description provided for @alertBatterySaving.
  ///
  /// In en, this message translates to:
  /// **'Battery saving may delay reminders on this phone.'**
  String get alertBatterySaving;

  /// No description provided for @actionFix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get actionFix;

  /// No description provided for @actionDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get actionDismiss;

  /// No description provided for @personMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get personMe;

  /// No description provided for @namesHiddenLock.
  ///
  /// In en, this message translates to:
  /// **'Names hidden on lock screen'**
  String get namesHiddenLock;

  /// No description provided for @namesShownLock.
  ///
  /// In en, this message translates to:
  /// **'Names shown on lock screen'**
  String get namesShownLock;

  /// No description provided for @appLockOnSummary.
  ///
  /// In en, this message translates to:
  /// **'App lock on'**
  String get appLockOnSummary;

  /// No description provided for @lastBackupSummary.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String lastBackupSummary(String date);

  /// No description provided for @neverLabel.
  ///
  /// In en, this message translates to:
  /// **'never'**
  String get neverLabel;

  /// No description provided for @appearanceSummaryText.
  ///
  /// In en, this message translates to:
  /// **'{theme} theme · {timeFormat} time'**
  String appearanceSummaryText(String theme, String timeFormat);

  /// No description provided for @refillsAlertsOff.
  ///
  /// In en, this message translates to:
  /// **'Alerts off'**
  String get refillsAlertsOff;

  /// No description provided for @refillsAlertsOn.
  ///
  /// In en, this message translates to:
  /// **'Alerts on'**
  String get refillsAlertsOn;

  /// No description provided for @refillsAlertsAt.
  ///
  /// In en, this message translates to:
  /// **'Alerts at {days} days'**
  String refillsAlertsAt(String days);

  /// No description provided for @refillsAlertsAtPair.
  ///
  /// In en, this message translates to:
  /// **'Alerts at {first} and {second} days'**
  String refillsAlertsAtPair(int first, int second);

  /// No description provided for @refillsAlertsAtOneDay.
  ///
  /// In en, this message translates to:
  /// **'Alerts at 1 day'**
  String get refillsAlertsAtOneDay;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @timeFormatTitle.
  ///
  /// In en, this message translates to:
  /// **'Time format'**
  String get timeFormatTitle;

  /// No description provided for @timeFormatSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get timeFormatSystem;

  /// No description provided for @timeFormat12h.
  ///
  /// In en, this message translates to:
  /// **'12-hour'**
  String get timeFormat12h;

  /// No description provided for @timeFormat24h.
  ///
  /// In en, this message translates to:
  /// **'24-hour'**
  String get timeFormat24h;

  /// No description provided for @languageShortSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageShortSystem;

  /// No description provided for @languageShortEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageShortEnglish;

  /// No description provided for @languageShortHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get languageShortHindi;

  /// No description provided for @languageShortGujarati.
  ///
  /// In en, this message translates to:
  /// **'ગુજરાતી'**
  String get languageShortGujarati;

  /// No description provided for @largerTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get largerTextTitle;

  /// No description provided for @lidSoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Lid sound'**
  String get lidSoundTitle;

  /// No description provided for @reduceMotionTitle.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get reduceMotionTitle;

  /// No description provided for @addPersonButton.
  ///
  /// In en, this message translates to:
  /// **'+ Add a person'**
  String get addPersonButton;

  /// No description provided for @slotTimesHelp.
  ///
  /// In en, this message translates to:
  /// **'Slot times quick-start new medicines. Changing them does not move existing medicines.'**
  String get slotTimesHelp;

  /// No description provided for @advancedTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advancedTitle;

  /// No description provided for @advancedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Repeat reminders, sound, day start, time zone'**
  String get advancedSubtitle;

  /// No description provided for @countMissedAfter.
  ///
  /// In en, this message translates to:
  /// **'Count as missed after'**
  String get countMissedAfter;

  /// No description provided for @dayStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Your day starts at'**
  String get dayStartsAt;

  /// No description provided for @dayStartsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Doses after midnight count for the day before'**
  String get dayStartsSubtitle;

  /// No description provided for @remindAgainTitle.
  ///
  /// In en, this message translates to:
  /// **'Remind me again'**
  String get remindAgainTitle;

  /// No description provided for @remindAgainSubtitle.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t answer. Stops as soon as you do.'**
  String get remindAgainSubtitle;

  /// No description provided for @waitBetweenReminders.
  ///
  /// In en, this message translates to:
  /// **'Wait between reminders'**
  String get waitBetweenReminders;

  /// No description provided for @reminderSoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder sound'**
  String get reminderSoundTitle;

  /// No description provided for @soundChime.
  ///
  /// In en, this message translates to:
  /// **'Chime'**
  String get soundChime;

  /// No description provided for @soundBell.
  ///
  /// In en, this message translates to:
  /// **'Bell'**
  String get soundBell;

  /// No description provided for @soundSoft.
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get soundSoft;

  /// No description provided for @vibrateTitle.
  ///
  /// In en, this message translates to:
  /// **'Vibrate'**
  String get vibrateTitle;

  /// No description provided for @tzChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'If my time zone changes'**
  String get tzChangeTitle;

  /// No description provided for @tzAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask me'**
  String get tzAsk;

  /// No description provided for @tzFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow phone'**
  String get tzFollow;

  /// No description provided for @tzHome.
  ///
  /// In en, this message translates to:
  /// **'Keep home'**
  String get tzHome;

  /// No description provided for @batteryReliableTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep reminders reliable'**
  String get batteryReliableTitle;

  /// No description provided for @batteryReliableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Battery settings for Xiaomi, Oppo, Samsung'**
  String get batteryReliableSubtitle;

  /// No description provided for @dndTitle.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb'**
  String get dndTitle;

  /// No description provided for @dndSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How reminders behave'**
  String get dndSubtitle;

  /// No description provided for @hideAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Hide advanced'**
  String get hideAdvanced;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{min} min'**
  String minutesShort(int min);

  /// No description provided for @offLabel.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get offLabel;

  /// No description provided for @refillAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Refill alerts'**
  String get refillAlertsTitle;

  /// No description provided for @warnMeDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Warn me when about this many days are left:'**
  String get warnMeDaysLabel;

  /// No description provided for @keepAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one'**
  String get keepAtLeastOne;

  /// No description provided for @tellMeAt.
  ///
  /// In en, this message translates to:
  /// **'Tell me at'**
  String get tellMeAt;

  /// No description provided for @myPharmacyTitle.
  ///
  /// In en, this message translates to:
  /// **'My pharmacy'**
  String get myPharmacyTitle;

  /// No description provided for @notSavedYet.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet'**
  String get notSavedYet;

  /// No description provided for @hideNamesLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide names on the lock screen'**
  String get hideNamesLockTitle;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLockTitle;

  /// No description provided for @appLockNeedScreenLock.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock or biometric on this phone first.'**
  String get appLockNeedScreenLock;

  /// No description provided for @lockDelayTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock delay after leaving'**
  String get lockDelayTitle;

  /// No description provided for @lockDelayImmediate.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get lockDelayImmediate;

  /// No description provided for @lockDelay1Min.
  ///
  /// In en, this message translates to:
  /// **'1 min'**
  String get lockDelay1Min;

  /// No description provided for @lockDelay5Min.
  ///
  /// In en, this message translates to:
  /// **'5 min'**
  String get lockDelay5Min;

  /// No description provided for @privacyFooterNote.
  ///
  /// In en, this message translates to:
  /// **'One app lock covers everyone on this phone. When names are hidden, a locked phone shows \"Medora: time for a dose\".'**
  String get privacyFooterNote;

  /// No description provided for @backupLead.
  ///
  /// In en, this message translates to:
  /// **'No account and no cloud copy. Last backup: {date}'**
  String backupLead(String date);

  /// No description provided for @backUpNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backUpNow;

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @deletedMedicinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleted medicines'**
  String get deletedMedicinesTitle;

  /// No description provided for @exportMyDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get exportMyDataTitle;

  /// No description provided for @deleteAllDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all data on this phone'**
  String get deleteAllDataTitle;

  /// No description provided for @helpFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Help and FAQ'**
  String get helpFaqTitle;

  /// No description provided for @reportProblemTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblemTitle;

  /// No description provided for @sendFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get sendFeedbackTitle;

  /// No description provided for @rateMedoraTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate Medora'**
  String get rateMedoraTitle;

  /// No description provided for @shareAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Share the app'**
  String get shareAppTitle;

  /// No description provided for @aboutMedoraTitle.
  ///
  /// In en, this message translates to:
  /// **'About Medora'**
  String get aboutMedoraTitle;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicyTitle;

  /// No description provided for @termsOfUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUseTitle;

  /// No description provided for @openSourceLicencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get openSourceLicencesTitle;

  /// No description provided for @replayWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Replay welcome'**
  String get replayWelcomeTitle;

  /// No description provided for @versionShort.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionShort(String version);

  /// No description provided for @easyModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Easy mode'**
  String get easyModeTitle;

  /// No description provided for @easyModeOnLabel.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get easyModeOnLabel;

  /// No description provided for @easyModeOffLabel.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get easyModeOffLabel;

  /// No description provided for @easyModeIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Make Medora simple for someone'**
  String get easyModeIntroTitle;

  /// No description provided for @easyModeIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Easy mode shows one big screen: what to take now, and one big button. Big text, no menus, and a Help button to call you. You set everything up once.'**
  String get easyModeIntroBody;

  /// No description provided for @easyModeSetupButton.
  ///
  /// In en, this message translates to:
  /// **'Set up Easy mode'**
  String get easyModeSetupButton;

  /// No description provided for @easyModeIsOnCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Easy mode is on'**
  String get easyModeIsOnCardTitle;

  /// No description provided for @easyModeHelperSummary.
  ///
  /// In en, this message translates to:
  /// **'Helper: {name} · {phone}'**
  String easyModeHelperSummary(String name, String phone);

  /// No description provided for @easyModeHelperNotSet.
  ///
  /// In en, this message translates to:
  /// **'Helper: not set'**
  String get easyModeHelperNotSet;

  /// No description provided for @easyChangeHelperContact.
  ///
  /// In en, this message translates to:
  /// **'Change helper contact'**
  String get easyChangeHelperContact;

  /// No description provided for @easyTestFullScreenReminder.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder'**
  String get easyTestFullScreenReminder;

  /// No description provided for @easyBackToEasyMode.
  ///
  /// In en, this message translates to:
  /// **'Back to Easy mode'**
  String get easyBackToEasyMode;

  /// No description provided for @easyTurnOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off Easy mode?'**
  String get easyTurnOffTitle;

  /// No description provided for @easyTurnOffBody.
  ///
  /// In en, this message translates to:
  /// **'The full app comes back, with every menu. You can turn Easy mode on again any time.'**
  String get easyTurnOffBody;

  /// No description provided for @easyTurnOffButton.
  ///
  /// In en, this message translates to:
  /// **'Turn off Easy mode'**
  String get easyTurnOffButton;

  /// No description provided for @easyTurnOffConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get easyTurnOffConfirm;

  /// No description provided for @easyAutoReadAloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Read reminders aloud automatically'**
  String get easyAutoReadAloudTitle;

  /// No description provided for @easyWizardStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Who will use this phone?'**
  String get easyWizardStep1Title;

  /// No description provided for @easyWizardStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Easy mode shows one big screen and one big button. You, the helper, set everything up.'**
  String get easyWizardStep1Body;

  /// No description provided for @easyWizardWhoMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get easyWizardWhoMe;

  /// No description provided for @easyWizardWhoMeDesc.
  ///
  /// In en, this message translates to:
  /// **'The full app, with every feature'**
  String get easyWizardWhoMeDesc;

  /// No description provided for @easyWizardWhoSimple.
  ///
  /// In en, this message translates to:
  /// **'Someone who needs it simple'**
  String get easyWizardWhoSimple;

  /// No description provided for @easyWizardWhoSimpleDesc.
  ///
  /// In en, this message translates to:
  /// **'Easy mode: big buttons, one task'**
  String get easyWizardWhoSimpleDesc;

  /// No description provided for @easyWizardStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Who should they call for help?'**
  String get easyWizardStep2Title;

  /// No description provided for @easyWizardStep2Body.
  ///
  /// In en, this message translates to:
  /// **'This person appears on the Help tab and on every reminder.'**
  String get easyWizardStep2Body;

  /// No description provided for @easyWizardHelperNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name, for example Priya'**
  String get easyWizardHelperNameHint;

  /// No description provided for @easyWizardHelperNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Helper name'**
  String get easyWizardHelperNameLabel;

  /// No description provided for @easyWizardHelperPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get easyWizardHelperPhoneHint;

  /// No description provided for @easyWizardHelperPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Helper phone'**
  String get easyWizardHelperPhoneLabel;

  /// No description provided for @easyWizardMissedAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell them if pills are missed'**
  String get easyWizardMissedAlertTitle;

  /// No description provided for @easyWizardMissedAlertSub.
  ///
  /// In en, this message translates to:
  /// **'Needs Family mode on both phones'**
  String get easyWizardMissedAlertSub;

  /// No description provided for @easyWizardStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Set a helper PIN'**
  String get easyWizardStep3Title;

  /// No description provided for @easyWizardStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Four digits. Only you use it, to change settings or leave Easy mode.'**
  String get easyWizardStep3Body;

  /// No description provided for @easyWizardPinHint.
  ///
  /// In en, this message translates to:
  /// **'4 digits'**
  String get easyWizardPinHint;

  /// No description provided for @easyWizardPinLabel.
  ///
  /// In en, this message translates to:
  /// **'Helper PIN'**
  String get easyWizardPinLabel;

  /// No description provided for @easyWizardPinResetNote.
  ///
  /// In en, this message translates to:
  /// **'If it is lost, it can be reset with this phone\'s own lock.'**
  String get easyWizardPinResetNote;

  /// No description provided for @easyWizardStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Check reminders work'**
  String get easyWizardStep4Title;

  /// No description provided for @easyWizardStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Do these while you are with them.'**
  String get easyWizardStep4Body;

  /// No description provided for @easyWizardCheckNotifs.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get easyWizardCheckNotifs;

  /// No description provided for @easyWizardCheckAlarms.
  ///
  /// In en, this message translates to:
  /// **'Alarms & reminders'**
  String get easyWizardCheckAlarms;

  /// No description provided for @easyWizardCheckBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery saving'**
  String get easyWizardCheckBattery;

  /// No description provided for @easyWizardStatusAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get easyWizardStatusAllowed;

  /// No description provided for @easyWizardStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get easyWizardStatusOff;

  /// No description provided for @easyWizardStatusUnrestricted.
  ///
  /// In en, this message translates to:
  /// **'Unrestricted'**
  String get easyWizardStatusUnrestricted;

  /// No description provided for @easyWizardStatusRestricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted'**
  String get easyWizardStatusRestricted;

  /// No description provided for @easyWizardTestReminderButton.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder now'**
  String get easyWizardTestReminderButton;

  /// No description provided for @easyWizardTestReminderHint.
  ///
  /// In en, this message translates to:
  /// **'Ask them to tap \"I took it\" once, so they know what to do.'**
  String get easyWizardTestReminderHint;

  /// No description provided for @easyWizardContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get easyWizardContinue;

  /// No description provided for @easyWizardTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on Easy mode'**
  String get easyWizardTurnOn;

  /// No description provided for @easyWizardCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get easyWizardCancel;

  /// No description provided for @easyWizardErrHelperName.
  ///
  /// In en, this message translates to:
  /// **'Type the helper\'s name'**
  String get easyWizardErrHelperName;

  /// No description provided for @easyWizardErrHelperPhone.
  ///
  /// In en, this message translates to:
  /// **'Type a valid phone number'**
  String get easyWizardErrHelperPhone;

  /// No description provided for @easyWizardErrPin.
  ///
  /// In en, this message translates to:
  /// **'The PIN needs 4 digits'**
  String get easyWizardErrPin;

  /// No description provided for @easyNavToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get easyNavToday;

  /// No description provided for @easyNavHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get easyNavHelp;

  /// No description provided for @easyGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get easyGreetingMorning;

  /// No description provided for @easyGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get easyGreetingAfternoon;

  /// No description provided for @easyGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get easyGreetingEvening;

  /// No description provided for @easyTakeNow.
  ///
  /// In en, this message translates to:
  /// **'Take now'**
  String get easyTakeNow;

  /// No description provided for @easyNextAt.
  ///
  /// In en, this message translates to:
  /// **'Next at {time}'**
  String easyNextAt(String time);

  /// No description provided for @easyITookIt.
  ///
  /// In en, this message translates to:
  /// **'I took it'**
  String get easyITookIt;

  /// No description provided for @easyWillRemindAt.
  ///
  /// In en, this message translates to:
  /// **'I will remind you at {time}.'**
  String easyWillRemindAt(String time);

  /// No description provided for @easyTakenWellDone.
  ///
  /// In en, this message translates to:
  /// **'Taken. Well done!'**
  String get easyTakenWellDone;

  /// No description provided for @easyOopsUndo.
  ///
  /// In en, this message translates to:
  /// **'Oops, undo'**
  String get easyOopsUndo;

  /// No description provided for @easyMissedTitle.
  ///
  /// In en, this message translates to:
  /// **'You may have missed your {time} pills'**
  String easyMissedTitle(String time);

  /// No description provided for @easyMissedQuestion.
  ///
  /// In en, this message translates to:
  /// **'Did you take them?'**
  String get easyMissedQuestion;

  /// No description provided for @easyYesITookThem.
  ///
  /// In en, this message translates to:
  /// **'Yes, I took them'**
  String get easyYesITookThem;

  /// No description provided for @easyNoSkipThem.
  ///
  /// In en, this message translates to:
  /// **'No, skip them'**
  String get easyNoSkipThem;

  /// No description provided for @easyNotSureCall.
  ///
  /// In en, this message translates to:
  /// **'Not sure? Call {name}.'**
  String easyNotSureCall(String name);

  /// No description provided for @easyAllDoneToday.
  ///
  /// In en, this message translates to:
  /// **'All done for today'**
  String get easyAllDoneToday;

  /// No description provided for @easyTodayListHeading.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get easyTodayListHeading;

  /// No description provided for @easyTimelineLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get easyTimelineLater;

  /// No description provided for @easyTimelineDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get easyTimelineDone;

  /// No description provided for @easyTimelineMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get easyTimelineMissed;

  /// No description provided for @easyHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get easyHelpTitle;

  /// No description provided for @easyHelpCallSub.
  ///
  /// In en, this message translates to:
  /// **'Call {name}.'**
  String easyHelpCallSub(String name);

  /// No description provided for @easyCallHelperButton.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String easyCallHelperButton(String name);

  /// No description provided for @easyReadAloudButton.
  ///
  /// In en, this message translates to:
  /// **'Read today\'s pills aloud'**
  String get easyReadAloudButton;

  /// No description provided for @easyForHelpersLink.
  ///
  /// In en, this message translates to:
  /// **'For helpers'**
  String get easyForHelpersLink;

  /// No description provided for @easyHelpYourFamily.
  ///
  /// In en, this message translates to:
  /// **'your family'**
  String get easyHelpYourFamily;

  /// No description provided for @easyPinSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Helper PIN'**
  String get easyPinSheetTitle;

  /// No description provided for @easyPinSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the 4-digit PIN to open helper settings.'**
  String get easyPinSheetBody;

  /// No description provided for @easyPinOpenButton.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get easyPinOpenButton;

  /// No description provided for @easyPinWrongError.
  ///
  /// In en, this message translates to:
  /// **'That PIN is not right ({left} tries left)'**
  String easyPinWrongError(int left);

  /// No description provided for @easyPinLockedError.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong tries. Wait {seconds} seconds.'**
  String easyPinLockedError(int seconds);

  /// No description provided for @easyPinForgotLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN? Unlock with phone'**
  String get easyPinForgotLink;

  /// No description provided for @easyPinResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a new helper PIN'**
  String get easyPinResetTitle;

  /// No description provided for @easyPinResetBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a new 4-digit helper PIN.'**
  String get easyPinResetBody;

  /// No description provided for @easyPinSaveNew.
  ///
  /// In en, this message translates to:
  /// **'Save new PIN'**
  String get easyPinSaveNew;

  /// No description provided for @easyPinDeviceLockMissing.
  ///
  /// In en, this message translates to:
  /// **'Set up a phone screen lock in system settings first.'**
  String get easyPinDeviceLockMissing;

  /// No description provided for @easyReminderSlotTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for your {slot} pills'**
  String easyReminderSlotTitle(String slot);

  /// No description provided for @easyReminderSlotMorning.
  ///
  /// In en, this message translates to:
  /// **'morning'**
  String get easyReminderSlotMorning;

  /// No description provided for @easyReminderSlotAfternoon.
  ///
  /// In en, this message translates to:
  /// **'afternoon'**
  String get easyReminderSlotAfternoon;

  /// No description provided for @easyReminderSlotEvening.
  ///
  /// In en, this message translates to:
  /// **'evening'**
  String get easyReminderSlotEvening;

  /// No description provided for @easyReminderSlotNight.
  ///
  /// In en, this message translates to:
  /// **'night'**
  String get easyReminderSlotNight;

  /// No description provided for @easyRemindMe10Min.
  ///
  /// In en, this message translates to:
  /// **'Remind me in 10 minutes'**
  String get easyRemindMe10Min;

  /// No description provided for @easyReadAloudShort.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get easyReadAloudShort;

  /// No description provided for @easyStopReading.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get easyStopReading;

  /// No description provided for @easyReadingNow.
  ///
  /// In en, this message translates to:
  /// **'Reading aloud...'**
  String get easyReadingNow;

  /// No description provided for @easyTtsAllDone.
  ///
  /// In en, this message translates to:
  /// **'You have nothing left to take today.'**
  String get easyTtsAllDone;

  /// No description provided for @easyTtsNextPills.
  ///
  /// In en, this message translates to:
  /// **'Next, at {time}: {items}'**
  String easyTtsNextPills(String time, String items);

  /// No description provided for @easyCallUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open the phone dialer for {phone}'**
  String easyCallUnavailable(String phone);

  /// No description provided for @easyReminderSnoozedNote.
  ///
  /// In en, this message translates to:
  /// **'I will remind you again in 10 minutes.'**
  String get easyReminderSnoozedNote;

  /// No description provided for @scanAskBeforeUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask me every time'**
  String get scanAskBeforeUploadTitle;

  /// No description provided for @scanAskBeforeUploadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask before sending a cropped prescription photo'**
  String get scanAskBeforeUploadSubtitle;

  /// No description provided for @scanSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a prescription'**
  String get scanSheetTitle;

  /// No description provided for @scanCloseLabel.
  ///
  /// In en, this message translates to:
  /// **'Close scan sheet'**
  String get scanCloseLabel;

  /// No description provided for @scanCaptureTips.
  ///
  /// In en, this message translates to:
  /// **'Tips: paper flat, good light, no shadow, hold steady. Crop to one medicine line at a time, and crop out any names.'**
  String get scanCaptureTips;

  /// No description provided for @scanPrivacyOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Processed on this device only. Nothing is uploaded or saved.'**
  String get scanPrivacyOnDevice;

  /// No description provided for @scanCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access was denied. Enable camera permission in settings or type it instead.'**
  String get scanCameraDenied;

  /// No description provided for @scanCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera preview unavailable here. Pick a sample or type it instead.'**
  String get scanCameraUnavailable;

  /// No description provided for @scanStartingCamera.
  ///
  /// In en, this message translates to:
  /// **'Starting camera...'**
  String get scanStartingCamera;

  /// No description provided for @scanRetryCamera.
  ///
  /// In en, this message translates to:
  /// **'Retry camera'**
  String get scanRetryCamera;

  /// No description provided for @scanCaptureAndCrop.
  ///
  /// In en, this message translates to:
  /// **'Capture & crop'**
  String get scanCaptureAndCrop;

  /// No description provided for @scanTryPrinted.
  ///
  /// In en, this message translates to:
  /// **'Printed strip'**
  String get scanTryPrinted;

  /// No description provided for @scanTryHandwritten.
  ///
  /// In en, this message translates to:
  /// **'Handwritten'**
  String get scanTryHandwritten;

  /// No description provided for @scanTypeInstead.
  ///
  /// In en, this message translates to:
  /// **'Type it instead'**
  String get scanTypeInstead;

  /// No description provided for @scanCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop & flatten'**
  String get scanCropTitle;

  /// No description provided for @scanCropHint.
  ///
  /// In en, this message translates to:
  /// **'Crop to one medicine line at a time, and crop out any names.'**
  String get scanCropHint;

  /// No description provided for @scanEnhanceToggle.
  ///
  /// In en, this message translates to:
  /// **'Grayscale & sharpen text'**
  String get scanEnhanceToggle;

  /// No description provided for @scanReadCropped.
  ///
  /// In en, this message translates to:
  /// **'Read cropped photo'**
  String get scanReadCropped;

  /// No description provided for @scanTriageTitle.
  ///
  /// In en, this message translates to:
  /// **'This looks handwritten'**
  String get scanTriageTitle;

  /// No description provided for @scanTriageBody.
  ///
  /// In en, this message translates to:
  /// **'Only {matched} of {total} words matched your medicine list. Reading handwriting on the phone is not reliable, so you choose:'**
  String scanTriageBody(int matched, int total);

  /// No description provided for @scanTriageReadAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Read it with AI'**
  String get scanTriageReadAiTitle;

  /// No description provided for @scanTriageReadAiSub.
  ///
  /// In en, this message translates to:
  /// **'The cropped photo is sent over the internet to be read, then you check every line. It needs your OK each time.'**
  String get scanTriageReadAiSub;

  /// No description provided for @scanTriageReadAiButton.
  ///
  /// In en, this message translates to:
  /// **'Read with AI'**
  String get scanTriageReadAiButton;

  /// No description provided for @scanTriageTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Type it myself'**
  String get scanTriageTypeTitle;

  /// No description provided for @scanTriageTypeSub.
  ///
  /// In en, this message translates to:
  /// **'Quick search over your medicine list. Nothing leaves your phone.'**
  String get scanTriageTypeSub;

  /// No description provided for @scanTriageTypeButton.
  ///
  /// In en, this message translates to:
  /// **'Type it myself'**
  String get scanTriageTypeButton;

  /// No description provided for @scanConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Send this photo to be read?'**
  String get scanConsentTitle;

  /// No description provided for @scanConsentBullet1.
  ///
  /// In en, this message translates to:
  /// **'Only the cropped photo you chose is sent.'**
  String get scanConsentBullet1;

  /// No description provided for @scanConsentBullet2.
  ///
  /// In en, this message translates to:
  /// **'It is not saved, and no location or phone details go with it.'**
  String get scanConsentBullet2;

  /// No description provided for @scanConsentBullet3.
  ///
  /// In en, this message translates to:
  /// **'Make sure names are cropped out.'**
  String get scanConsentBullet3;

  /// No description provided for @scanConsentBullet4.
  ///
  /// In en, this message translates to:
  /// **'You check every result before anything is added.'**
  String get scanConsentBullet4;

  /// No description provided for @scanConsentSend.
  ///
  /// In en, this message translates to:
  /// **'Send photo'**
  String get scanConsentSend;

  /// No description provided for @scanConsentDontSend.
  ///
  /// In en, this message translates to:
  /// **'Don\'t send'**
  String get scanConsentDontSend;

  /// No description provided for @scanAiUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'AI reading is not available yet'**
  String get scanAiUnavailableTitle;

  /// No description provided for @scanAiUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Online handwriting reading arrives in the next update. Nothing was sent from your phone. Use Type it myself to add your medicines safely.'**
  String get scanAiUnavailableBody;

  /// No description provided for @scanTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Type the medicine'**
  String get scanTypeTitle;

  /// No description provided for @scanTypeSub.
  ///
  /// In en, this message translates to:
  /// **'Start typing a name. Your medicine list suggests matches.'**
  String get scanTypeSub;

  /// No description provided for @scanTypeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'For example Dolo'**
  String get scanTypeSearchHint;

  /// No description provided for @scanUseAsTyped.
  ///
  /// In en, this message translates to:
  /// **'Use \"{name}\" as typed'**
  String scanUseAsTyped(String name);

  /// No description provided for @scanPasteLinesToggle.
  ///
  /// In en, this message translates to:
  /// **'Or paste full prescription lines'**
  String get scanPasteLinesToggle;

  /// No description provided for @scanReadPrescription.
  ///
  /// In en, this message translates to:
  /// **'Read prescription'**
  String get scanReadPrescription;

  /// No description provided for @scanReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Check each medicine'**
  String get scanReviewTitle;

  /// No description provided for @scanReviewNoMeds.
  ///
  /// In en, this message translates to:
  /// **'No medicines found'**
  String get scanReviewNoMeds;

  /// No description provided for @scanReviewEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'We could not match medicine lines from that scan. Try scanning closer or type the medicine name.'**
  String get scanReviewEmptyBody;

  /// No description provided for @scanReviewWarning.
  ///
  /// In en, this message translates to:
  /// **'Handwriting can be misread. Compare each line with your prescription, or ask your pharmacist. Nothing is added until you tick \"I checked this\".'**
  String get scanReviewWarning;

  /// No description provided for @scanStatusLooksRight.
  ///
  /// In en, this message translates to:
  /// **'Looks right'**
  String get scanStatusLooksRight;

  /// No description provided for @scanStatusCheckThis.
  ///
  /// In en, this message translates to:
  /// **'Check this'**
  String get scanStatusCheckThis;

  /// No description provided for @scanStatusCouldntRead.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read'**
  String get scanStatusCouldntRead;

  /// No description provided for @scanStatusTypedByYou.
  ///
  /// In en, this message translates to:
  /// **'Typed by you'**
  String get scanStatusTypedByYou;

  /// No description provided for @scanTypeTheName.
  ///
  /// In en, this message translates to:
  /// **'Type the name'**
  String get scanTypeTheName;

  /// No description provided for @scanICheckedThis.
  ///
  /// In en, this message translates to:
  /// **'I checked this'**
  String get scanICheckedThis;

  /// No description provided for @scanTickLinesPrompt.
  ///
  /// In en, this message translates to:
  /// **'Tick the lines you checked'**
  String get scanTickLinesPrompt;

  /// No description provided for @scanAddNMedicines.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 medicine} other{Add {count} medicines}}'**
  String scanAddNMedicines(int count);

  /// No description provided for @scanPlusTypeOne.
  ///
  /// In en, this message translates to:
  /// **'+ Type one'**
  String get scanPlusTypeOne;

  /// No description provided for @scanScanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get scanScanAgain;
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
      <String>['en', 'gu', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
