import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override in main()');
});

enum ThemePreference { light, dark, system }

class AppSettings {
  const AppSettings({
    this.notificationsEnabled = true,
    this.defaultReminderTime = '07:00',
    this.themePreference = ThemePreference.system,
  });

  final bool notificationsEnabled;
  final String defaultReminderTime;
  final ThemePreference themePreference;

  AppSettings copyWith({
    bool? notificationsEnabled,
    String? defaultReminderTime,
    ThemePreference? themePreference,
  }) {
    return AppSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      defaultReminderTime: defaultReminderTime ?? this.defaultReminderTime,
      themePreference: themePreference ?? this.themePreference,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._prefs) : super(_load(_prefs));

  final SharedPreferences _prefs;

  static const _notificationsKey = 'notifications_enabled';
  static const _reminderKey = 'default_reminder_time';
  static const _themeKey = 'theme_preference';

  static AppSettings _load(SharedPreferences prefs) {
    final themeIdx = prefs.getInt(_themeKey) ?? ThemePreference.system.index;
    return AppSettings(
      notificationsEnabled: prefs.getBool(_notificationsKey) ?? true,
      defaultReminderTime: prefs.getString(_reminderKey) ?? '07:00',
      themePreference: ThemePreference.values[themeIdx],
    );
  }

  Future<void> setNotifications(bool enabled) async {
    await _prefs.setBool(_notificationsKey, enabled);
    state = state.copyWith(notificationsEnabled: enabled);
  }

  Future<void> setDefaultReminder(String time) async {
    await _prefs.setString(_reminderKey, time);
    state = state.copyWith(defaultReminderTime: time);
  }

  Future<void> setThemePreference(ThemePreference theme) async {
    await _prefs.setInt(_themeKey, theme.index);
    state = state.copyWith(themePreference: theme);
  }

  ThemeMode get themeMode {
    return switch (state.themePreference) {
      ThemePreference.light => ThemeMode.light,
      ThemePreference.dark => ThemeMode.dark,
      ThemePreference.system => ThemeMode.system,
    };
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref.watch(sharedPreferencesProvider));
});
