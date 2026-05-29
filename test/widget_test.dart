import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/models/habit.dart';

void main() {
  test('Habit schedules on correct weekdays', () {
    final habit = Habit(
      id: '1',
      name: 'Test',
      icon: '✅',
      color: '#7F77DD',
      frequency: [0, 2, 4],
      createdAt: DateTime(2024, 1, 1),
    );
    expect(habit.isScheduledOn(DateTime(2024, 1, 1)), true);
    expect(habit.isScheduledOn(DateTime(2024, 1, 2)), false);
  });
}
