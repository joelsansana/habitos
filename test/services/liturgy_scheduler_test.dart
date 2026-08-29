import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/services/liturgy_scheduler.dart';

void main() {
  group('liturgySlotsForDate', () {
    test('returns empty when every trigger is disabled', () {
      // Even with quiet hours on, no triggers means no slots.
      final prefs = const LiturgyPrefs().copyWith(
        massTimeEnabled: false,
        santoDoDiaEnabled: false,
        angelusEnabled: false,
        officeHoursEnabled: false,
      );
      final slots = liturgySlotsForDate(
        date: DateTime(2026, 7, 15), // Wednesday.
        prefs: prefs,
      );
      expect(slots, isEmpty);
    });

    test('Santo do Dia emits exactly one (pre + at) pair daily', () {
      // Disable quiet hours (default 22:00–07:00 doesn't suppress 08:00,
      // but the pre at 07:50 is inside the window).
      final slots = liturgySlotsForDate(
        date: DateTime(2026, 7, 15),
        prefs: const LiturgyPrefs().copyWith(
          quietHoursStart: 0,
          quietHoursEnd: 0,
          massTimeEnabled: false,
          angelusEnabled: false,
          officeHoursEnabled: false,
        ),
        todaySantoName: 'São Boaventura',
      );
      expect(slots, hasLength(2));
      // pre at 07:50 (08:00 - 10 min) and at 08:00.
      expect(slots[0].isPre, true);
      expect(slots[0].minutesOfDay, 7 * 60 + 50);
      expect(slots[1].isPre, false);
      expect(slots[1].minutesOfDay, 8 * 60);
      expect(slots[1].body, contains('Boaventura'));
    });

    test('Angelus emits three (pre + at) pairs at 06:00 / 12:00 / 18:00', () {
      // Disable quiet hours so 06:00 survives (default 22:00–07:00 wraps
      // midnight and would suppress the 06:00 pair).
      final slots = liturgySlotsForDate(
        date: DateTime(2026, 7, 15),
        prefs: const LiturgyPrefs().copyWith(
          quietHoursStart: 0,
          quietHoursEnd: 0,
          massTimeEnabled: false,
          santoDoDiaEnabled: false,
          officeHoursEnabled: false,
        ),
      );
      // 3 pairs × 2 = 6 slots.
      expect(slots, hasLength(6));
      // First slot: pre of 06:00 = 05:50.
      expect(slots.first.minutesOfDay, 5 * 60 + 50);
      expect(slots.last.minutesOfDay, 18 * 60);
    });

    test('Mass time only emits a slot on its weekday', () {
      // Note DateTime.weekday: 1=Mon, …, 6=Sat, 7=Sun.
      final prefs = const LiturgyPrefs().copyWith(
        // Disable default quiet hours so 08:00 isn't inside 22:00–07:00.
        quietHoursStart: 0,
        quietHoursEnd: 0,
        angelusEnabled: false,
        santoDoDiaEnabled: false,
        officeHoursEnabled: false,
        massSchedules: const [
          MassScheduleEntry(
              weekday: 3, hour: 8, minute: 0, label: 'Missa da manhã'),
          MassScheduleEntry(
              weekday: 7, hour: 10, minute: 0, label: 'Missa dominical'),
          MassScheduleEntry(
              weekday: 6, hour: 19, minute: 0, label: 'Vigília do Sábado'),
        ],
      );
      // Wed 2026-07-15 → only the 08:00 Missa-da-manhã entry (1 mass × 2).
      final wed =
          liturgySlotsForDate(date: DateTime(2026, 7, 15), prefs: prefs);
      expect(wed.where((s) => s.kind == 'mass'), hasLength(2));
      // Sat 2026-07-18 → only the 19:00 Vigília entry (1 mass × 2).
      final sat =
          liturgySlotsForDate(date: DateTime(2026, 7, 18), prefs: prefs);
      expect(sat.where((s) => s.kind == 'mass'), hasLength(2));
      // Sun 2026-07-19 → only the 10:00 Missa-dominical entry (1 mass × 2).
      final sun =
          liturgySlotsForDate(date: DateTime(2026, 7, 19), prefs: prefs);
      expect(sun.where((s) => s.kind == 'mass'), hasLength(2));
      // Mon 2026-07-13 → no Mass in schedule → empty.
      final mon =
          liturgySlotsForDate(date: DateTime(2026, 7, 13), prefs: prefs);
      expect(mon.where((s) => s.kind == 'mass'), isEmpty);
    });

    test('Office hours emit five pairs around dawn, morning, midday, afternoon, evening', () {
      final slots = liturgySlotsForDate(
        date: DateTime(2026, 7, 15),
        prefs: const LiturgyPrefs().copyWith(
          // Disable quiet hours because 06:30 (Lauds) is inside default.
          quietHoursStart: 0,
          quietHoursEnd: 0,
          massTimeEnabled: false,
          santoDoDiaEnabled: false,
          angelusEnabled: false,
        ),
      );
      expect(slots, hasLength(10)); // 5 hours × 2.
      final canonical = slots
          .where((s) => !s.isPre)
          .map((s) => s.minutesOfDay)
          .toList()
        ..sort();
      expect(canonical, [
        6 * 60 + 30, // Lauds
        9 * 60, // Tertia
        12 * 60 + 30, // Sexta
        15 * 60, // Nona
        18 * 60 + 30, // Vésperas
      ]);
    });
  });

  group('quiet hours', () {
    test('default 22:00–07:00 suppresses Angelus at 06:00, keeps 18:00', () {
      final slots = liturgySlotsForDate(
        date: DateTime(2026, 7, 15),
        prefs: const LiturgyPrefs().copyWith(
          massTimeEnabled: false,
          santoDoDiaEnabled: false,
          officeHoursEnabled: false,
        ),
      );
      // Default quiet hours 22:00–07:00 wraps midnight. Slots inside the
      // window are dropped:
      //   - 05:50 pre of 06:00 → dropped
      //   - 06:00 at → dropped
      //   - 11:50 pre of 12:00 → kept
      //   - 12:00 at → kept
      //   - 17:50 pre of 18:00 → kept
      //   - 18:00 at → kept
      expect(slots, hasLength(4));
      for (final s in slots) {
        expect(s.minutesOfDay, greaterThanOrEqualTo(11 * 60 + 50));
      }
    });

    test('disabled quiet hours keep every slot', () {
      // start == end means "no quiet window".
      final slots = liturgySlotsForDate(
        date: DateTime(2026, 7, 15),
        prefs: const LiturgyPrefs().copyWith(
          quietHoursStart: 0,
          quietHoursEnd: 0,
          massTimeEnabled: false,
          santoDoDiaEnabled: false,
          officeHoursEnabled: false,
        ),
      );
      expect(slots, hasLength(6));
    });

    test('non-wrapping quiet window (e.g. 12:00–14:00) suppresses only midday slots', () {
      final slots = liturgySlotsForDate(
        date: DateTime(2026, 7, 15),
        prefs: const LiturgyPrefs().copyWith(
          quietHoursStart: 12 * 60,
          quietHoursEnd: 14 * 60,
          // Disable non-Angelus triggers so we can isolate Angelus
          // behaviour against the quiet window.
          massTimeEnabled: false,
          santoDoDiaEnabled: false,
          officeHoursEnabled: false,
        ),
      );
      // 06:00 and 18:00 (and their pre-rolls at 05:50 / 17:50) survive;
      // 12:00 itself is suppressed by the quiet window. The pre-roll at
      // 11:50 lies *outside* the [12:00, 14:00) window so it survives.
      expect(slots.where((s) => s.minutesOfDay == 12 * 60), isEmpty);
      expect(slots.where((s) => s.minutesOfDay == 11 * 60 + 50),
          isNotEmpty,
          reason:
              '11:50 is outside [12:00, 14:00), so the pre of 12:00 fires');
      expect(slots.where((s) => s.minutesOfDay == 6 * 60), isNotEmpty);
      expect(slots.where((s) => s.minutesOfDay == 18 * 60), isNotEmpty);
      // Five slots: 05:50 (pre-06), 06:00 (at), 11:50 (pre-12, outside
      // quiet), 17:50 (pre-18), 18:00 (at).
      expect(slots, hasLength(5));
    });
  });

  group('preRollMinutes', () {
    test('pre-fire time = canonical − preRollMinutes', () {
      final slots = liturgySlotsForDate(
        date: DateTime(2026, 7, 15),
        prefs: const LiturgyPrefs().copyWith(
          preRollMinutes: 15,
          angelusEnabled: false,
          officeHoursEnabled: false,
          massTimeEnabled: false,
        ),
      );
      // Santo do Dia: canonical 08:00, pre 07:45.
      final pre = slots.firstWhere((s) => s.isPre);
      expect(pre.minutesOfDay, 7 * 60 + 45);
    });
  });

  group('formatting helpers', () {
    test('weekdayShortPt returns 7 entries Mon..Sun', () {
      const expected = {
        1: 'Seg',
        2: 'Ter',
        3: 'Qua',
        4: 'Qui',
        5: 'Sex',
        6: 'Sáb',
        7: 'Dom',
      };
      for (final entry in expected.entries) {
        expect(weekdayShortPt(entry.key), entry.value);
      }
    });

    test('formatMinutesOfDayPT pads hours and minutes', () {
      expect(formatMinutesOfDayPT(0), '00:00');
      expect(formatMinutesOfDayPT(8 * 60), '08:00');
      expect(formatMinutesOfDayPT(18 * 60 + 30), '18:30');
    });

    test('massLabelForDate returns null when no Mass scheduled', () {
      const prefs = LiturgyPrefs();
      expect(
        massLabelForDate(DateTime(2026, 7, 15), prefs),
        isNull,
      );
    });
  });

  group('LiturgyPrefs.copyWith', () {
    test('every field overridable independently', () {
      const orig = LiturgyPrefs();
      final c = orig.copyWith(massTimeEnabled: false, preRollMinutes: 5);
      expect(c.massTimeEnabled, false);
      expect(c.preRollMinutes, 5);
      // Untouched fields inherit.
      expect(c.angelusEnabled, orig.angelusEnabled);
      expect(c.quietHoursStart, orig.quietHoursStart);
      expect(c.quietHoursEnd, orig.quietHoursEnd);
    });
  });

  group('MassScheduleEntry JSON round-trip', () {
    test('serializes and parses faithfully', () {
      const e = MassScheduleEntry(
        weekday: 3,
        hour: 8,
        minute: 0,
        label: 'Missa da manhã',
      );
      final j = e.toJson();
      final parsed = MassScheduleEntry.fromJson(j);
      expect(parsed.weekday, e.weekday);
      expect(parsed.hour, e.hour);
      expect(parsed.minute, e.minute);
      expect(parsed.label, e.label);
    });
  });

  group('titles are distinct per stage', () {
    // Regression test for the bug where both the pre-fire (10 min before)
    // and the at-fire notifications shared the same title — so the
    // canonical-time notification incorrectly said "em 10 minutos".
    test('Santo do Dia pre-fire title mentions "em", at-fire does not', () {
      final slots = liturgySlotsForDate(
        date: DateTime(2026, 7, 15),
        prefs: const LiturgyPrefs().copyWith(
          quietHoursStart: 0,
          quietHoursEnd: 0,
          massTimeEnabled: false,
          angelusEnabled: false,
          officeHoursEnabled: false,
        ),
        todaySantoName: 'São Boaventura',
      );
      final pre = slots.firstWhere((s) => s.isPre);
      final at = slots.firstWhere((s) => !s.isPre);
      expect(pre.title, contains('em'));
      expect(pre.title, isNot(equals(at.title)));
      expect(at.title, isNot(contains('em 10')));
    });

    test('Angelus titles differ between pre and at', () {
      final slots = liturgySlotsForDate(
        date: DateTime(2026, 7, 15),
        prefs: const LiturgyPrefs().copyWith(
          quietHoursStart: 0,
          quietHoursEnd: 0,
          massTimeEnabled: false,
          santoDoDiaEnabled: false,
          officeHoursEnabled: false,
        ),
      );
      // 3 pairs = 6 slots
      final preTitles = slots.where((s) => s.isPre).map((s) => s.title).toSet();
      final atTitles = slots.where((s) => !s.isPre).map((s) => s.title).toSet();
      expect(preTitles.length, 1);
      expect(atTitles.length, 1);
      expect(preTitles.first, isNot(equals(atTitles.first)));
    });

    test('preRollMinutes is interpolated into pre-fire title', () {
      final slots = liturgySlotsForDate(
        date: DateTime(2026, 7, 15),
        prefs: const LiturgyPrefs().copyWith(
          quietHoursStart: 0,
          quietHoursEnd: 0,
          preRollMinutes: 15,
          massTimeEnabled: false,
          angelusEnabled: false,
          officeHoursEnabled: false,
        ),
      );
      final pre = slots.firstWhere((s) => s.isPre);
      expect(pre.title, contains('15'));
    });
  });
}
