import 'package:intl/intl.dart';

abstract final class AppDateUtils {
  static final _dayKey = DateFormat('yyyy-MM-dd');
  static final _weekdayShort = DateFormat('EEE');
  static final _dayNum = DateFormat('d');

  static DateTime today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static String toDateKey(DateTime date) =>
      _dayKey.format(DateTime(date.year, date.month, date.day));

  static DateTime fromDateKey(String key) => _dayKey.parse(key);

  static bool isToday(DateTime date) => toDateKey(date) == toDateKey(today());

  static bool isPast(DateTime date) => date.isBefore(today());

  static int weekdayIndex(DateTime date) => date.weekday - 1; // Mon=0 … Sun=6

  static List<DateTime> lastNDays(int n, {DateTime? end}) {
    final anchor = end ?? today();
    return List.generate(n, (i) => anchor.subtract(Duration(days: n - 1 - i)));
  }

  static String gridHeader(DateTime date) {
    if (isToday(date)) return 'TODAY';
    return '${_weekdayShort.format(date).toUpperCase()} ${_dayNum.format(date)}';
  }

  static String greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String? timePeriod(String? reminderTime) {
    if (reminderTime == null || reminderTime.isEmpty) return null;
    final parts = reminderTime.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]) ?? 0;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }
}
