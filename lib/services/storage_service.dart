import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static const habitsBoxName = 'habits';
  static const settingsBoxName = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(settingsBoxName);
    await Hive.openBox(habitsBoxName);
  }

  static Box get _habitsBox => Hive.box(habitsBoxName);
  static Box get _settingsBox => Hive.box(settingsBoxName);

  static List<Map<String, dynamic>> loadHabits() {
    final raw = _habitsBox.get('list');
    if (raw is! List) return [];
    return raw.cast<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<void> saveHabits(List<Map<String, dynamic>> habits) async {
    await _habitsBox.put('list', habits);
  }

  static String get userName => _settingsBox.get('userName', defaultValue: 'Friend') as String;

  static Future<void> setUserName(String name) async {
    await _settingsBox.put('userName', name);
  }

  static bool get notificationsEnabled =>
      _settingsBox.get('notificationsEnabled', defaultValue: true) as bool;

  static Future<void> setNotificationsEnabled(bool value) async {
    await _settingsBox.put('notificationsEnabled', value);
  }

  static int get lastCelebratedStreak =>
      _settingsBox.get('lastCelebratedStreak', defaultValue: 0) as int;

  static Future<void> setLastCelebratedStreak(int value) async {
    await _settingsBox.put('lastCelebratedStreak', value);
  }

  static int get lifetimeCompletions =>
      _settingsBox.get('lifetimeCompletions', defaultValue: 0) as int;

  static Future<void> setLifetimeCompletions(int value) async {
    await _settingsBox.put('lifetimeCompletions', value);
  }
}
