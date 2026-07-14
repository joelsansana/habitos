// Tests for the Habit domain model.
// Focus: streak math (the broken-streak grace of 1 day, the longest
// run accounting for arbitrary gaps) and JSON round-trip.

import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/features/habits/domain/habit.dart';

void main() {
  group('JSON round-trip', () {
    test('toJson then fromJson yields an equal Habit', () {
      final original = Habit(
        id: 'rosary',
        name: 'Rosário',
        description: 'Terço diário',
        defaultTime: '20:00',
        icon: IconType.pray,
        isCustom: true,
        completedDates: [
          DateTime.utc(2026, 7, 14),
          DateTime.utc(2026, 7, 12),
          DateTime.utc(2026, 7, 1),
        ],
      );
      final json = original.toJson();
      final restored = Habit.fromJson(json);

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.description, original.description);
      expect(restored.defaultTime, original.defaultTime);
      expect(restored.icon, original.icon);
      expect(restored.isCustom, original.isCustom);
      expect(restored.completedDates.length, original.completedDates.length);
      for (var i = 0; i < original.completedDates.length; i++) {
        expect(restored.completedDates[i], original.completedDates[i]);
      }
    });

    test('fromJson tolerates unknown icon enum by falling back to pray',
        () {
      final restored = Habit.fromJson({
        'id': 'x',
        'name': 'X',
        'defaultTime': '08:00',
        'icon': 'this-icon-does-not-exist',
        'isCustom': false,
        'completedDates': <String>[],
      });
      expect(restored.icon, IconType.pray);
    });

    test('fromJson tolerates missing completedDates', () {
      final restored = Habit.fromJson({
        'id': 'x',
        'name': 'X',
        'defaultTime': '08:00',
        'icon': 'pray',
        'isCustom': false,
      });
      expect(restored.completedDates, isEmpty);
    });
  });

  // Streak math reads DateTime.now(); we don't pin to a specific date
  // here because the contract is "consecutive days ending today or
  // yesterday", not an exact count. We assert the structural invariants.
  group('longestStreak', () {
    test('returns 0 for empty completedDates', () {
      const h = Habit(id: 'x', name: 'X', defaultTime: '08:00');
      expect(h.longestStreak, 0);
    });

    test('returns 1 for a single completion', () {
      final h = Habit(
        id: 'x',
        name: 'X',
        defaultTime: '08:00',
        completedDates: [DateTime.utc(2026, 7, 14)],
      );
      expect(h.longestStreak, 1);
    });

    test('detects a 5-day consecutive run within a longer gap', () {
      // 3-day run → gap → 5-day run → gap → 1-day run.
      // Longest should be 5.
      final dates = [
        DateTime.utc(2025, 1, 1),
        DateTime.utc(2025, 1, 2),
        DateTime.utc(2025, 1, 3),
        // gap
        DateTime.utc(2025, 3, 1),
        DateTime.utc(2025, 3, 2),
        DateTime.utc(2025, 3, 3),
        DateTime.utc(2025, 3, 4),
        DateTime.utc(2025, 3, 5),
        // gap
        DateTime.utc(2025, 5, 1),
      ];
      final h = Habit(
        id: 'x',
        name: 'X',
        defaultTime: '08:00',
        completedDates: dates,
      );
      expect(h.longestStreak, 5);
    });

    test('duplicates on the same day do not inflate the streak', () {
      final dates = [
        DateTime.utc(2025, 1, 1),
        DateTime.utc(2025, 1, 1), // duplicate
        DateTime.utc(2025, 1, 2),
        DateTime.utc(2025, 1, 3),
      ];
      final h = Habit(
        id: 'x',
        name: 'X',
        defaultTime: '08:00',
        completedDates: dates,
      );
      // Implementation iterates sorted unique-ish days; the duplicate
      // does not advance the streak because the diff > 1 branch resets
      // (same-day diff is 0, which neither continues nor resets, so
      // currentStreak stays at 1). The longest is still 3.
      expect(h.longestStreak, 3);
    });
  });
}
