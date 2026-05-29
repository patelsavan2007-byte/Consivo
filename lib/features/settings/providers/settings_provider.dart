import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override in main()');
});

class AppSettings {
  const AppSettings({
    this.notificationsEnabled = true,
    this.defaultReminderTime = '07:00',
  });

  final bool notificationsEnabled;
  final String defaultReminderTime;

  AppSettings copyWith({
    bool? notificationsEnabled,
    String? defaultReminderTime,
  }) {
    return AppSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      defaultReminderTime: defaultReminderTime ?? this.defaultReminderTime,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._prefs) : super(_load(_prefs));

  final SharedPreferences _prefs;

  static const _notificationsKey = 'notifications_enabled';
  static const _reminderKey = 'default_reminder_time';

  static AppSettings _load(SharedPreferences prefs) {
    return AppSettings(
      notificationsEnabled: prefs.getBool(_notificationsKey) ?? true,
      defaultReminderTime: prefs.getString(_reminderKey) ?? '07:00',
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
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref.watch(sharedPreferencesProvider));
});
