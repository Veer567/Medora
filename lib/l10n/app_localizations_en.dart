// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Medora';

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
      'Medora is a reminder tool. It doesn\'t give medical advice, doesn\'t diagnose anything and never tells you what dose to take. Always follow your doctor\'s or pharmacist\'s instructions.';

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

  @override
  String get nearbyPharmaciesTitle => 'Nearby pharmacies';

  @override
  String get nearbyPharmaciesPrivacyNote =>
      'Uses your approximate area only while open. Never sends your medicine names.';

  @override
  String get myPharmacySection => 'MY PHARMACY';

  @override
  String get nearbySection => 'NEARBY';

  @override
  String get viewList => 'List';

  @override
  String get viewMap => 'Map';

  @override
  String get findingPharmacies =>
      'Finding nearby medical stores & pharmacies...';

  @override
  String radiusBadge(String km) {
    return 'Within $km km · sorted nearest first';
  }

  @override
  String get showMore5Km => 'Show more within 5 km';

  @override
  String get expandingSearch => 'Searching up to 5 km...';

  @override
  String get savedOnPhone => 'Saved on this phone';

  @override
  String get tagSaved => 'Saved';

  @override
  String get tagOpen => 'Open';

  @override
  String get tagClosed => 'Closed';

  @override
  String get tagHoursUnknown => 'Hours unknown';

  @override
  String get actionCall => 'Call';

  @override
  String get actionDirections => 'Directions';

  @override
  String get actionOpenMaps => 'Open Maps';

  @override
  String get actionTryAgain => 'Try again';

  @override
  String get actionClose => 'Close';

  @override
  String get actionBack => 'Back';

  @override
  String get actionRecenter => 'Recenter map';

  @override
  String get actionFullMap => 'Full map';

  @override
  String noPhoneListed(String name) {
    return 'No phone number listed for $name';
  }

  @override
  String get notConfiguredTitle =>
      'Nearby search is not configured in this build';

  @override
  String get notConfiguredBody =>
      'Configure a restricted Google Places API key to load local medical stores, or open Google Maps directly.';

  @override
  String get locationPermTitle => 'Location permission needed';

  @override
  String get locationPermPermanent =>
      'Location is turned off in settings for Medora. Allow \"While using the app\" to see nearby pharmacies.';

  @override
  String get locationPermPrompt =>
      'Allow approximate location while using Medora to find nearby medical stores. No medicine names leave this phone.';

  @override
  String get actionOpenAppSettings => 'Open app settings';

  @override
  String get actionAllowLocation => 'Allow location';

  @override
  String get locationOffTitle => 'Location is turned off';

  @override
  String get locationOffBody =>
      'Turn on location services on your phone, then try again.';

  @override
  String get actionLocationSettings => 'Location settings';

  @override
  String get searchErrorTitle => 'Can\'t reach pharmacy search';

  @override
  String get searchErrorBody =>
      'Check your internet connection or API setup and try again. Your saved pharmacy still works offline.';

  @override
  String get empty2KmTitle => 'No pharmacies found within 2 km';

  @override
  String get empty2KmBody =>
      'Expand your search to 5 km using your approximate area, or open Google Maps.';

  @override
  String get empty5KmTitle => 'No pharmacies found within 5 km';

  @override
  String get empty5KmBody =>
      'We searched medical stores and pharmacies within 5 km of your approximate area. Try searching directly in Google Maps.';

  @override
  String get mapUserMarkerTitle => 'Your approximate area';

  @override
  String get mapNoCoordinatesNote =>
      'Some shops have no map coordinates and appear in the list only.';

  @override
  String get mapUnavailableTitle => 'Interactive map unavailable';

  @override
  String get mapUnavailableBody =>
      'Google Maps could not initialize or no Maps SDK key is configured in this build. Use List view or open Google Maps.';

  @override
  String get findNearbyRowTitle => 'Find nearby pharmacies';

  @override
  String get findNearbyRowSubtitle => 'Search medical stores on list or map';

  @override
  String get distanceApproxSuffix => 'approx.';

  @override
  String get osmFallbackNote =>
      'Google Places key not configured — showing free OpenStreetMap results nearby.';

  @override
  String get settingsPeople => 'People';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get settingsRefills => 'Refills and pharmacy';

  @override
  String get settingsPrivacy => 'Privacy and security';

  @override
  String get settingsBackup => 'Backup and data';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsHelp => 'Help and about';

  @override
  String get settingsYourName => 'Your name';

  @override
  String get guestTitle => 'You\'re using Medora as a guest';

  @override
  String get guestBody =>
      'Everything works without an account. Sign in only if you want to link family.';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get signingIn => 'Signing in...';

  @override
  String get signedInTag => 'Signed in';

  @override
  String get remindersMayBeLate => 'Reminders may be late';

  @override
  String get alertNotifsOff => 'Notifications are turned off for Medora.';

  @override
  String get alertExactOff =>
      '\"Alarms & reminders\" is turned off for Medora.';

  @override
  String get alertBatterySaving =>
      'Battery saving may delay reminders on this phone.';

  @override
  String get actionFix => 'Fix';

  @override
  String get actionDismiss => 'Dismiss';

  @override
  String get personMe => 'Me';

  @override
  String get namesHiddenLock => 'Names hidden on lock screen';

  @override
  String get namesShownLock => 'Names shown on lock screen';

  @override
  String get appLockOnSummary => 'App lock on';

  @override
  String lastBackupSummary(String date) {
    return 'Last backup: $date';
  }

  @override
  String get neverLabel => 'never';

  @override
  String appearanceSummaryText(String theme, String timeFormat) {
    return '$theme theme · $timeFormat time';
  }

  @override
  String get refillsAlertsOff => 'Alerts off';

  @override
  String get refillsAlertsOn => 'Alerts on';

  @override
  String refillsAlertsAt(String days) {
    return 'Alerts at $days days';
  }

  @override
  String refillsAlertsAtPair(int first, int second) {
    return 'Alerts at $first and $second days';
  }

  @override
  String get refillsAlertsAtOneDay => 'Alerts at 1 day';

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get timeFormatTitle => 'Time format';

  @override
  String get timeFormatSystem => 'System';

  @override
  String get timeFormat12h => '12-hour';

  @override
  String get timeFormat24h => '24-hour';

  @override
  String get languageShortSystem => 'System';

  @override
  String get languageShortEnglish => 'English';

  @override
  String get languageShortHindi => 'हिन्दी';

  @override
  String get languageShortGujarati => 'ગુજરાતી';

  @override
  String get largerTextTitle => 'Larger text';

  @override
  String get lidSoundTitle => 'Lid sound';

  @override
  String get reduceMotionTitle => 'Reduce motion';

  @override
  String get addPersonButton => '+ Add a person';

  @override
  String get slotTimesHelp =>
      'Slot times quick-start new medicines. Changing them does not move existing medicines.';

  @override
  String get advancedTitle => 'Advanced';

  @override
  String get advancedSubtitle =>
      'Repeat reminders, sound, day start, time zone';

  @override
  String get countMissedAfter => 'Count as missed after';

  @override
  String get dayStartsAt => 'Your day starts at';

  @override
  String get dayStartsSubtitle =>
      'Doses after midnight count for the day before';

  @override
  String get remindAgainTitle => 'Remind me again';

  @override
  String get remindAgainSubtitle =>
      'If you don\'t answer. Stops as soon as you do.';

  @override
  String get waitBetweenReminders => 'Wait between reminders';

  @override
  String get reminderSoundTitle => 'Reminder sound';

  @override
  String get soundChime => 'Chime';

  @override
  String get soundBell => 'Bell';

  @override
  String get soundSoft => 'Soft';

  @override
  String get vibrateTitle => 'Vibrate';

  @override
  String get tzChangeTitle => 'If my time zone changes';

  @override
  String get tzAsk => 'Ask me';

  @override
  String get tzFollow => 'Follow phone';

  @override
  String get tzHome => 'Keep home';

  @override
  String get batteryReliableTitle => 'Keep reminders reliable';

  @override
  String get batteryReliableSubtitle =>
      'Battery settings for Xiaomi, Oppo, Samsung';

  @override
  String get dndTitle => 'Do Not Disturb';

  @override
  String get dndSubtitle => 'How reminders behave';

  @override
  String get hideAdvanced => 'Hide advanced';

  @override
  String minutesShort(int min) {
    return '$min min';
  }

  @override
  String get offLabel => 'Off';

  @override
  String get refillAlertsTitle => 'Refill alerts';

  @override
  String get warnMeDaysLabel => 'Warn me when about this many days are left:';

  @override
  String get keepAtLeastOne => 'Keep at least one';

  @override
  String get tellMeAt => 'Tell me at';

  @override
  String get myPharmacyTitle => 'My pharmacy';

  @override
  String get notSavedYet => 'Not saved yet';

  @override
  String get hideNamesLockTitle => 'Hide names on the lock screen';

  @override
  String get appLockTitle => 'App lock';

  @override
  String get appLockNeedScreenLock =>
      'Set up a screen lock or biometric on this phone first.';

  @override
  String get lockDelayTitle => 'Lock delay after leaving';

  @override
  String get lockDelayImmediate => 'Immediately';

  @override
  String get lockDelay1Min => '1 min';

  @override
  String get lockDelay5Min => '5 min';

  @override
  String get privacyFooterNote =>
      'One app lock covers everyone on this phone. When names are hidden, a locked phone shows \"Medora: time for a dose\".';

  @override
  String backupLead(String date) {
    return 'No account and no cloud copy. Last backup: $date';
  }

  @override
  String get backUpNow => 'Back up now';

  @override
  String get restoreAction => 'Restore';

  @override
  String get deletedMedicinesTitle => 'Deleted medicines';

  @override
  String get exportMyDataTitle => 'Export my data';

  @override
  String get deleteAllDataTitle => 'Delete all data on this phone';

  @override
  String get helpFaqTitle => 'Help and FAQ';

  @override
  String get reportProblemTitle => 'Report a problem';

  @override
  String get sendFeedbackTitle => 'Send feedback';

  @override
  String get rateMedoraTitle => 'Rate Medora';

  @override
  String get shareAppTitle => 'Share the app';

  @override
  String get aboutMedoraTitle => 'About Medora';

  @override
  String get privacyPolicyTitle => 'Privacy policy';

  @override
  String get termsOfUseTitle => 'Terms of use';

  @override
  String get openSourceLicencesTitle => 'Open-source licences';

  @override
  String get replayWelcomeTitle => 'Replay welcome';

  @override
  String versionShort(String version) {
    return 'Version $version';
  }

  @override
  String get easyModeTitle => 'Easy mode';

  @override
  String get easyModeOnLabel => 'On';

  @override
  String get easyModeOffLabel => 'Off';

  @override
  String get easyModeIntroTitle => 'Make Medora simple for someone';

  @override
  String get easyModeIntroBody =>
      'Easy mode shows one big screen: what to take now, and one big button. Big text, no menus, and a Help button to call you. You set everything up once.';

  @override
  String get easyModeSetupButton => 'Set up Easy mode';

  @override
  String get easyModeIsOnCardTitle => 'Easy mode is on';

  @override
  String easyModeHelperSummary(String name, String phone) {
    return 'Helper: $name · $phone';
  }

  @override
  String get easyModeHelperNotSet => 'Helper: not set';

  @override
  String get easyChangeHelperContact => 'Change helper contact';

  @override
  String get easyTestFullScreenReminder => 'Send a test reminder';

  @override
  String get easyBackToEasyMode => 'Back to Easy mode';

  @override
  String get easyTurnOffTitle => 'Turn off Easy mode?';

  @override
  String get easyTurnOffBody =>
      'The full app comes back, with every menu. You can turn Easy mode on again any time.';

  @override
  String get easyTurnOffButton => 'Turn off Easy mode';

  @override
  String get easyTurnOffConfirm => 'Turn off';

  @override
  String get easyAutoReadAloudTitle => 'Read reminders aloud automatically';

  @override
  String get easyWizardStep1Title => 'Who will use this phone?';

  @override
  String get easyWizardStep1Body =>
      'Easy mode shows one big screen and one big button. You, the helper, set everything up.';

  @override
  String get easyWizardWhoMe => 'Me';

  @override
  String get easyWizardWhoMeDesc => 'The full app, with every feature';

  @override
  String get easyWizardWhoSimple => 'Someone who needs it simple';

  @override
  String get easyWizardWhoSimpleDesc => 'Easy mode: big buttons, one task';

  @override
  String get easyWizardStep2Title => 'Who should they call for help?';

  @override
  String get easyWizardStep2Body =>
      'This person appears on the Help tab and on every reminder.';

  @override
  String get easyWizardHelperNameHint => 'Name, for example Priya';

  @override
  String get easyWizardHelperNameLabel => 'Helper name';

  @override
  String get easyWizardHelperPhoneHint => 'Phone number';

  @override
  String get easyWizardHelperPhoneLabel => 'Helper phone';

  @override
  String get easyWizardMissedAlertTitle => 'Tell them if pills are missed';

  @override
  String get easyWizardMissedAlertSub => 'Needs Family mode on both phones';

  @override
  String get easyWizardStep3Title => 'Set a helper PIN';

  @override
  String get easyWizardStep3Body =>
      'Four digits. Only you use it, to change settings or leave Easy mode.';

  @override
  String get easyWizardPinHint => '4 digits';

  @override
  String get easyWizardPinLabel => 'Helper PIN';

  @override
  String get easyWizardPinResetNote =>
      'If it is lost, it can be reset with this phone\'s own lock.';

  @override
  String get easyWizardStep4Title => 'Check reminders work';

  @override
  String get easyWizardStep4Body => 'Do these while you are with them.';

  @override
  String get easyWizardCheckNotifs => 'Notifications';

  @override
  String get easyWizardCheckAlarms => 'Alarms & reminders';

  @override
  String get easyWizardCheckBattery => 'Battery saving';

  @override
  String get easyWizardStatusAllowed => 'Allowed';

  @override
  String get easyWizardStatusOff => 'Off';

  @override
  String get easyWizardStatusUnrestricted => 'Unrestricted';

  @override
  String get easyWizardStatusRestricted => 'Restricted';

  @override
  String get easyWizardTestReminderButton => 'Send a test reminder now';

  @override
  String get easyWizardTestReminderHint =>
      'Ask them to tap \"I took it\" once, so they know what to do.';

  @override
  String get easyWizardContinue => 'Continue';

  @override
  String get easyWizardTurnOn => 'Turn on Easy mode';

  @override
  String get easyWizardCancel => 'Cancel';

  @override
  String get easyWizardErrHelperName => 'Type the helper\'s name';

  @override
  String get easyWizardErrHelperPhone => 'Type a valid phone number';

  @override
  String get easyWizardErrPin => 'The PIN needs 4 digits';

  @override
  String get easyNavToday => 'Today';

  @override
  String get easyNavHelp => 'Help';

  @override
  String get easyGreetingMorning => 'Good morning';

  @override
  String get easyGreetingAfternoon => 'Good afternoon';

  @override
  String get easyGreetingEvening => 'Good evening';

  @override
  String get easyTakeNow => 'Take now';

  @override
  String easyNextAt(String time) {
    return 'Next at $time';
  }

  @override
  String get easyITookIt => 'I took it';

  @override
  String easyWillRemindAt(String time) {
    return 'I will remind you at $time.';
  }

  @override
  String get easyTakenWellDone => 'Taken. Well done!';

  @override
  String get easyOopsUndo => 'Oops, undo';

  @override
  String easyMissedTitle(String time) {
    return 'You may have missed your $time pills';
  }

  @override
  String get easyMissedQuestion => 'Did you take them?';

  @override
  String get easyYesITookThem => 'Yes, I took them';

  @override
  String get easyNoSkipThem => 'No, skip them';

  @override
  String easyNotSureCall(String name) {
    return 'Not sure? Call $name.';
  }

  @override
  String get easyAllDoneToday => 'All done for today';

  @override
  String get easyTodayListHeading => 'Today';

  @override
  String get easyTimelineLater => 'Later';

  @override
  String get easyTimelineDone => 'Done';

  @override
  String get easyTimelineMissed => 'Missed';

  @override
  String get easyHelpTitle => 'Need help?';

  @override
  String easyHelpCallSub(String name) {
    return 'Call $name.';
  }

  @override
  String easyCallHelperButton(String name) {
    return 'Call $name';
  }

  @override
  String get easyReadAloudButton => 'Read today\'s pills aloud';

  @override
  String get easyForHelpersLink => 'For helpers';

  @override
  String get easyHelpYourFamily => 'your family';

  @override
  String get easyPinSheetTitle => 'Helper PIN';

  @override
  String get easyPinSheetBody =>
      'Enter the 4-digit PIN to open helper settings.';

  @override
  String get easyPinOpenButton => 'Open';

  @override
  String easyPinWrongError(int left) {
    return 'That PIN is not right ($left tries left)';
  }

  @override
  String easyPinLockedError(int seconds) {
    return 'Too many wrong tries. Wait $seconds seconds.';
  }

  @override
  String get easyPinForgotLink => 'Forgot PIN? Unlock with phone';

  @override
  String get easyPinResetTitle => 'Set a new helper PIN';

  @override
  String get easyPinResetBody => 'Choose a new 4-digit helper PIN.';

  @override
  String get easyPinSaveNew => 'Save new PIN';

  @override
  String get easyPinDeviceLockMissing =>
      'Set up a phone screen lock in system settings first.';

  @override
  String easyReminderSlotTitle(String slot) {
    return 'Time for your $slot pills';
  }

  @override
  String get easyReminderSlotMorning => 'morning';

  @override
  String get easyReminderSlotAfternoon => 'afternoon';

  @override
  String get easyReminderSlotEvening => 'evening';

  @override
  String get easyReminderSlotNight => 'night';

  @override
  String get easyRemindMe10Min => 'Remind me in 10 minutes';

  @override
  String get easyReadAloudShort => 'Read aloud';

  @override
  String get easyStopReading => 'Stop';

  @override
  String get easyReadingNow => 'Reading aloud...';

  @override
  String get easyTtsAllDone => 'You have nothing left to take today.';

  @override
  String easyTtsNextPills(String time, String items) {
    return 'Next, at $time: $items';
  }

  @override
  String easyCallUnavailable(String phone) {
    return 'Could not open the phone dialer for $phone';
  }

  @override
  String get easyReminderSnoozedNote =>
      'I will remind you again in 10 minutes.';

  @override
  String get scanAskBeforeUploadTitle => 'Ask me every time';

  @override
  String get scanAskBeforeUploadSubtitle =>
      'Ask before sending a cropped prescription photo';

  @override
  String get scanSheetTitle => 'Scan a prescription';

  @override
  String get scanCloseLabel => 'Close scan sheet';

  @override
  String get scanCaptureTips =>
      'Tips: paper flat, good light, no shadow, hold steady. Crop to one medicine line at a time, and crop out any names.';

  @override
  String get scanPrivacyOnDevice =>
      'Processed on this device only. Nothing is uploaded or saved.';

  @override
  String get scanCameraDenied =>
      'Camera access was denied. Enable camera permission in settings or type it instead.';

  @override
  String get scanCameraUnavailable =>
      'Camera preview unavailable here. Pick a sample or type it instead.';

  @override
  String get scanStartingCamera => 'Starting camera...';

  @override
  String get scanRetryCamera => 'Retry camera';

  @override
  String get scanCaptureAndCrop => 'Capture & crop';

  @override
  String get scanTryPrinted => 'Printed strip';

  @override
  String get scanTryHandwritten => 'Handwritten';

  @override
  String get scanTypeInstead => 'Type it instead';

  @override
  String get scanCropTitle => 'Crop & flatten';

  @override
  String get scanCropHint =>
      'Crop to one medicine line at a time, and crop out any names.';

  @override
  String get scanEnhanceToggle => 'Grayscale & sharpen text';

  @override
  String get scanReadCropped => 'Read cropped photo';

  @override
  String get scanTriageTitle => 'This looks handwritten';

  @override
  String scanTriageBody(int matched, int total) {
    return 'Only $matched of $total words matched your medicine list. Reading handwriting on the phone is not reliable, so you choose:';
  }

  @override
  String get scanTriageReadAiTitle => 'Read it with AI';

  @override
  String get scanTriageReadAiSub =>
      'The cropped photo is sent over the internet to be read, then you check every line. It needs your OK each time.';

  @override
  String get scanTriageReadAiButton => 'Read with AI';

  @override
  String get scanTriageTypeTitle => 'Type it myself';

  @override
  String get scanTriageTypeSub =>
      'Quick search over your medicine list. Nothing leaves your phone.';

  @override
  String get scanTriageTypeButton => 'Type it myself';

  @override
  String get scanConsentTitle => 'Send this photo to be read?';

  @override
  String get scanConsentBullet1 => 'Only the cropped photo you chose is sent.';

  @override
  String get scanConsentBullet2 =>
      'It is not saved, and no location or phone details go with it.';

  @override
  String get scanConsentBullet3 => 'Make sure names are cropped out.';

  @override
  String get scanConsentBullet4 =>
      'You check every result before anything is added.';

  @override
  String get scanConsentSend => 'Send photo';

  @override
  String get scanConsentDontSend => 'Don\'t send';

  @override
  String get scanAiUnavailableTitle => 'AI reading is not available yet';

  @override
  String get scanAiUnavailableBody =>
      'Online handwriting reading arrives in the next update. Nothing was sent from your phone. Use Type it myself to add your medicines safely.';

  @override
  String get scanTypeTitle => 'Type the medicine';

  @override
  String get scanTypeSub =>
      'Start typing a name. Your medicine list suggests matches.';

  @override
  String get scanTypeSearchHint => 'For example Dolo';

  @override
  String scanUseAsTyped(String name) {
    return 'Use \"$name\" as typed';
  }

  @override
  String get scanPasteLinesToggle => 'Or paste full prescription lines';

  @override
  String get scanReadPrescription => 'Read prescription';

  @override
  String get scanReviewTitle => 'Check each medicine';

  @override
  String get scanReviewNoMeds => 'No medicines found';

  @override
  String get scanReviewEmptyBody =>
      'We could not match medicine lines from that scan. Try scanning closer or type the medicine name.';

  @override
  String get scanReviewWarning =>
      'Handwriting can be misread. Compare each line with your prescription, or ask your pharmacist. Nothing is added until you tick \"I checked this\".';

  @override
  String get scanStatusLooksRight => 'Looks right';

  @override
  String get scanStatusCheckThis => 'Check this';

  @override
  String get scanStatusCouldntRead => 'Couldn\'t read';

  @override
  String get scanStatusTypedByYou => 'Typed by you';

  @override
  String get scanTypeTheName => 'Type the name';

  @override
  String get scanICheckedThis => 'I checked this';

  @override
  String get scanTickLinesPrompt => 'Tick the lines you checked';

  @override
  String scanAddNMedicines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count medicines',
      one: 'Add 1 medicine',
    );
    return '$_temp0';
  }

  @override
  String get scanPlusTypeOne => '+ Type one';

  @override
  String get scanScanAgain => 'Scan again';
}
