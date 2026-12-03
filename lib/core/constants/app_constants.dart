/// Core application constants.
class AppConstants {
  AppConstants._();

  /// Centralized application display name.
  /// Keep here so renaming later updates all app surfaces.
  static const String appDisplayName = 'MediRem';

  /// Reverse domain application id.
  static const String applicationId = 'com.vir.medirem';

  /// Support email for Report a problem & Send feedback (Spec 3.18).
  /// Override at build time via `--dart-define=MEDIREM_SUPPORT_EMAIL=...`.
  static const String supportEmail = String.fromEnvironment(
    'MEDIREM_SUPPORT_EMAIL',
    defaultValue: 'support@medirem.example',
  );
}
