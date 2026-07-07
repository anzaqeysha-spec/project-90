/// App-wide constants and Hive box / key names, kept in one place.
class AppConstants {
  AppConstants._();

  static const String appName = 'Project 90';
  static const String tagline = 'Win today.';

  // Hive boxes
  static const String boxLogs = 'logs_v1'; // key: int day -> Map (DayLog)
  static const String boxSettings = 'settings_v1'; // key: String -> dynamic

  // Settings keys
  static const String kThemeMode = 'theme_mode'; // 'system' | 'light' | 'dark'
  static const String kMorningReminder = 'reminder_morning'; // minutes from midnight
  static const String kWorkoutReminder = 'reminder_workout';
  static const String kNightReminder = 'reminder_night';
  static const String kNotificationsEnabled = 'notifications_enabled';
  static const String kOverrideDay = 'override_day'; // debug/testing: pin current day

  // Defaults (minutes from midnight)
  static const int defaultMorningReminder = 5 * 60 + 30; // 05:30
  static const int defaultWorkoutReminder = 16 * 60; // 16:00
  static const int defaultNightReminder = 21 * 60; // 21:00

  static const String stravaPackage = 'com.strava';
  static const String stravaScheme = 'strava://';
}
