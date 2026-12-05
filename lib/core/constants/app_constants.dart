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

  /// Restricted Google Places API key injected at build time via
  /// `--dart-define=GOOGLE_PLACES_API_KEY=...` (Phase 8 / Spec §3.7).
  /// Empty by default so zero secrets exist in the repository.
  static const String googlePlacesApiKey = String.fromEnvironment(
    'GOOGLE_PLACES_API_KEY',
  );
}
