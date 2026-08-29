// Tests for HabitRepository — the SharedPreferences-backed habit store.
// Uses shared_preferences' built-in mock so no real disk I/O happens.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:habitos/features/habits/data/habit_repository.dart';
import 'package:habitos/features/habits/domain/habit.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('HabitRepository', () {
    test('returns empty list when no habits have been saved', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = HabitRepository(prefs);

      expect(repo.getHabits(), isEmpty);
    });

    test('round-trips habits through saveHabits / getHabits', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = HabitRepository(prefs);
      final habits = [
        Habit(
          id: 'a',
          name: 'A',
          defaultTime: '08:00',
          completedDates: [DateTime.utc(2026, 7, 14)],
        ),
        const Habit(
          id: 'b',
          name: 'B',
          defaultTime: '20:00',
          completedDates: [],
        ),
      ];

      await repo.saveHabits(habits);
      final loaded = repo.getHabits();

      expect(loaded, hasLength(2));
      expect(loaded[0].id, 'a');
      expect(loaded[0].completedDates, [DateTime.utc(2026, 7, 14)]);
      expect(loaded[1].id, 'b');
      expect(loaded[1].completedDates, isEmpty);
    });

    test('tolerates malformed JSON by returning empty', () async {
      SharedPreferences.setMockInitialValues({
        'habits_data': 'this is not valid JSON {{{',
      });
      final prefs = await SharedPreferences.getInstance();
      final repo = HabitRepository(prefs);

      expect(repo.getHabits(), isEmpty);
    });
  });
}
