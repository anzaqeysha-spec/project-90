import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants/app_constants.dart';

/// Thin typed wrapper over the settings Hive box.
class SettingsRepository {
  Box get _box => Hive.box(AppConstants.boxSettings);

  ThemeMode get themeMode {
    final v = _box.get(AppConstants.kThemeMode, defaultValue: 'system') as String;
    return switch (v) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _box.put(AppConstants.kThemeMode, mode.name);
  }

  bool get notificationsEnabled =>
      _box.get(AppConstants.kNotificationsEnabled, defaultValue: true) as bool;
  Future<void> setNotificationsEnabled(bool v) =>
      _box.put(AppConstants.kNotificationsEnabled, v);

  int reminderMinutes(String key, int fallback) =>
      _box.get(key, defaultValue: fallback) as int;
  Future<void> setReminderMinutes(String key, int minutes) => _box.put(key, minutes);

  int? get overrideDay => _box.get(AppConstants.kOverrideDay) as int?;
  Future<void> setOverrideDay(int? day) async {
    if (day == null) {
      await _box.delete(AppConstants.kOverrideDay);
    } else {
      await _box.put(AppConstants.kOverrideDay, day);
    }
  }
}
