/// App-wide constants.
abstract final class AppConstants {
  /// Keep in sync with `version:` in pubspec.yaml.
  static const String appVersion = '1.0.1';

  /// Keep in sync with the `+N` build number in pubspec.yaml. The update
  /// check compares it with `min_build` (backend/supabase/app_versions.sql).
  static const int appBuild = 3;

  static const double minTextScale = 0.9;
  static const double maxTextScale = 1.4;

  /// Text size on first launch (the user can change it in Settings).
  static const double defaultTextScale = 1.2;

  /// Contact for corrections (Settings → contact card).
  static const String contactPhone = '0612341376';
  static const String contactWhatsAppUrl = 'https://wa.me/252612341376';
  static const String contactEmail = 'ahmedgureey2018@gmail.com';
  static const String contactMailUrl = 'mailto:ahmedgureey2018@gmail.com';
}
