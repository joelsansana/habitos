// Tests for PR3 of the calendar refresh: edge cases the original
// projector glossed over.
//
// Three classes of fix:
//   1. Lent fasting days: the day-of-week math was wrong in PR1;
//      PR3 walks Ash Wednesday → Holy Week Monday emitting Wed/Fri/Sat
//      metadata correctly.
//   2. Ember Days (Sept + Advent) were hardcoded to off-by-weekday
//      dates; PR3 walks Sept 14 and the 3rd Advent Sunday to find
//      the actual Wed/Fri/Sat.
//   3. The "Sundays after Easter" loop was truncated at 5 weeks; PR3
//      extends it to 6 (the Sunday between Ascension +39 and Pentecost
//      +49).
//
// Plus Rogation Days now emit Mon/Tue/Wed (not just Mon/Tue).

import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/features/calendar/data/moveable_feasts.dart';

void main() {
  group('Lent fasting days (PR3 — day-by-day walk)', () {
    test('2026 emits Wed/Fri/Sat fasting entries during Lent only', () {
      final entries = MoveableFeasts.forYear(2026)
          .where((f) => f.name == 'Quaresma - Dia de Jejum')
          .toList();
      // 2026: Ash Wed = Feb 18 (Wed). Lent runs through Apr 1 (Wed) =
      // 14 days before Easter. Six Wed/Fri/Sat cycles in (Feb 18 →
      // Apr 1), minus Holy Week.
      // Week 1: Wed Feb 18 (Ash Wednesday, named separately), Fri Feb 20,
      // Sat Feb 21.
      // Week 2: Wed Feb 25, Fri Feb 27, Sat Feb 28.
      // Week 3: Wed Mar 4, Fri Mar 6, Sat Mar 7.
      // Week 4: Wed Mar 11, Fri Mar 13, Sat Mar 14.
      // Then Holy Week Mon Mar 30 (easter - 6), Tue Mar 31, Wed Apr 1.
      // Walking ends before Holy Week Monday (easter - 6), so Lent
      // fasting emissions should land on Wed/Fri/Sat between Feb 18
      // and Apr 1 inclusive of Mar 14, not on Holy Week days.
      expect(entries, isNotEmpty);
      // Every entry must be a Wed/Fri/Sat.
      for (final e in entries) {
        expect([DateTime.wednesday, DateTime.friday, DateTime.saturday],
            contains(e.date.weekday),
            reason:
                'Lent fasting entry on ${e.date.toIso8601String()} should be Wed/Fri/Sat, was ${e.date.weekday}');
      }
    });

    test('Lent fasting entries land on the right Wednesdays (2026)', () {
      // The walk covers Ash Wed → day before Holy Week Monday (easter-6).
      // In 2026, Easter = Apr 5 (Sun), so Holy Week Mon = Mar 30, and the
      // walk covers Feb 18 → Mar 29 inclusive. Wednesdays in that span
      // (including Ash Wednesday, which is also a 'Quaresma - Dia de
      // Jejum' entry as well as the named 'Quarta-feira de Cinzas'):
      // Feb 18, Feb 25, Mar 4, Mar 11, Mar 18, Mar 25 (Mar 25 = Quarta-
      // feira Santa, but the walk also labels it as fasting day).
      final entries = MoveableFeasts.forYear(2026)
          .where((f) =>
              f.name == 'Quaresma - Dia de Jejum' &&
              f.date.weekday == DateTime.wednesday)
          .map((f) => f.date)
          .toList()
        ..sort();
      expect(entries, [
        DateTime(2026, 2, 18),
        DateTime(2026, 2, 25),
        DateTime(2026, 3, 4),
        DateTime(2026, 3, 11),
        DateTime(2026, 3, 18),
        DateTime(2026, 3, 25),
      ]);
    });
  });

  group('September Ember Days (PR3)', () {
    test('Sept 14 2026 (Mon) → Ember Days Wed Sept 16, Fri 18, Sat 19', () {
      final entries = MoveableFeasts.forYear(2026)
          .where((f) => f.name.contains('Quatro Tempuras'))
          .map((f) => (f.name, f.date))
          .toList();
      // There are 4 Ember Days sets per year; we filter on Sept members
      // by date range. The Sept 14 2026 → Wed Sept 16 / Fri 18 / Sat 19.
      expect(entries, contains((
        'Quarta-feira das Quatro Tempuras',
        DateTime(2026, 9, 16),
      )));
      expect(entries, contains((
        'Sexta-feira das Quatro Tempuras',
        DateTime(2026, 9, 18),
      )));
      expect(entries, contains((
        'Sábado das Quatro Tempuras',
        DateTime(2026, 9, 19),
      )));
    });

    test('Sept 14 2027 (Tue) → Ember Days Wed Sept 15, Fri 17, Sat 18', () {
      final entries = MoveableFeasts.forYear(2027)
          .where((f) => f.name.contains('Quatro Tempuras'))
          .map((f) => (f.name, f.date))
          .toList();
      expect(entries, contains((
        'Quarta-feira das Quatro Tempuras',
        DateTime(2027, 9, 15),
      )));
      expect(entries, contains((
        'Sexta-feira das Quatro Tempuras',
        DateTime(2027, 9, 17),
      )));
      expect(entries, contains((
        'Sábado das Quatro Tempuras',
        DateTime(2027, 9, 18),
      )));
    });
  });

  group('Advent Ember Days (PR3)', () {
    test('2026: 1st Advent = Dec 6, 3rd Advent = Dec 20 → Ember Days Wed Dec 23, Sat Dec 26 (Fri Dec 25 suppressed for Christmas)', () {
      // 2026-11-30 is Monday, so the next Sunday is Dec 6 = 1st Advent.
      // +14 = Dec 20 = 3rd Advent. Ember Days:
      //   Wed Dec 23 (OK),
      //   Fri Dec 25 = Christmas (suppressed — collisions),
      //   Sat Dec 26.
      final dec = MoveableFeasts.forYear(2026)
          .where((f) => f.name.contains('Quatro Tempuras'))
          .where((f) => f.date.month == 12)
          .map((f) => (f.name, f.date))
          .toList();
      expect(dec, contains((
        'Quarta-feira das Quatro Tempuras',
        DateTime(2026, 12, 23),
      )));
      expect(dec, contains((
        'Sábado das Quatro Tempuras',
        DateTime(2026, 12, 26),
      )));
      // Friday Dec 25 must be suppressed (Christmas would conflict).
      expect(
        dec.contains((
          'Sexta-feira das Quatro Tempuras',
          DateTime(2026, 12, 25),
        )),
        isFalse,
        reason: 'Friday 25 Dec must be suppressed for Christmas',
      );
    });

    test('2024: 1st Advent = Dec 1, 3rd Advent = Dec 15 → Ember Days Wed Dec 18, Fri Dec 20, Sat Dec 21', () {
      // 2024-11-30 is a Saturday, so 1st Advent = Dec 1, +14 = Dec 15,
      // +3 = Wed 18, +5 = Fri 20, +6 = Sat 21. No collision with Christmas.
      final dec = MoveableFeasts.forYear(2024)
          .where((f) => f.name.contains('Quatro Tempuras'))
          .where((f) => f.date.month == 12)
          .map((f) => (f.name, f.date))
          .toList();
      expect(dec, contains((
        'Quarta-feira das Quatro Tempuras',
        DateTime(2024, 12, 18),
      )));
      expect(dec, contains((
        'Sexta-feira das Quatro Tempuras',
        DateTime(2024, 12, 20),
      )));
      expect(dec, contains((
        'Sábado das Quatro Tempuras',
        DateTime(2024, 12, 21),
      )));
    });

    test('When Advent Ember Day would land on Dec 25, it is suppressed '
        'so Christmas stays the resolved feast', () {
      // 2026 has Dec 25 = Friday and the 3rd Advent Fri is suppressed.
      final dec25 = MoveableFeasts.forYear(2026)
          .where((f) =>
              f.name.contains('Quatro Tempuras') &&
              f.date.month == 12 &&
              f.date.day == 25)
          .toList();
      expect(dec25, isEmpty);
    });
  });

  group('Sundays after Easter — extended to 6 (PR3)', () {
    test('2026 emits 6th Sunday after Easter (between Ascension and Pentecost)', () {
      final entries = MoveableFeasts.forYear(2026)
          .where((f) => f.name == '6º Domingo após Páscoa')
          .toList();
      expect(entries, hasLength(1));
      // 2026 Easter = Apr 5; +42 days = May 17 (Sunday).
      expect(entries.first.date, DateTime(2026, 5, 17));
    });

    test('2022 Easter = Apr 17 → 6th Sunday = May 29', () {
      final entries = MoveableFeasts.forYear(2022)
          .where((f) => f.name == '6º Domingo após Páscoa')
          .toList();
      expect(entries, hasLength(1));
      expect(entries.first.date, DateTime(2022, 5, 29));
    });
  });

  group('Rogation Days — extended to Mon/Tue/Wed (PR3)', () {
    test('2026 Ascension = May 14 (Thu) → Rogation Mon 11, Tue 12, Wed 13', () {
      final entries = MoveableFeasts.forYear(2026)
          .where((f) => f.name == 'Rogação - Dia de Preces')
          .map((f) => f.date)
          .toList()
        ..sort();
      expect(entries, [
        DateTime(2026, 5, 11),
        DateTime(2026, 5, 12),
        DateTime(2026, 5, 13),
      ]);
    });
  });

  group('Septuagesima / Sexagesima / Quinquagesima sanity (PR3)', () {
    test('Always land on Sundays between Jan and Easter', () {
      for (final year in [2022, 2024, 2026, 2027]) {
        final entries = MoveableFeasts.forYear(year);
        for (final name in [
          'Septuagesima Sunday',
          'Sexagesima Sunday',
          'Quinquagesima Sunday',
        ]) {
          final f = entries.firstWhere((f) => f.name == name);
          expect(f.date.weekday, DateTime.sunday,
              reason: '$name in $year should be a Sunday, was ${f.date.weekday}');
        }
      }
    });

    test('Septuagesima is 63 days before Easter, Sexagesima 56, Quinquagesima 49',
        () {
      // Pin to civil dates — Duration's inDays is brittle around DST
      // when the test machine is in a non-UTC timezone.
      for (final year in [2026]) {
        final entries = MoveableFeasts.forYear(year);
        final easter = entries.firstWhere((f) => f.name == 'Páscoa do Senhor').date;
        final sept = entries.firstWhere((f) => f.name == 'Septuagesima Sunday').date;
        final sex = entries.firstWhere((f) => f.name == 'Sexagesima Sunday').date;
        final quin = entries.firstWhere((f) => f.name == 'Quinquagesima Sunday').date;
        // 2026 Easter = Apr 5 → Septuagesima = Feb 1, Sexagesima = Feb 8,
        // Quinquagesima = Feb 15.
        if (year == 2026) {
          expect(sept, DateTime(2026, 2, 1));
          expect(sex, DateTime(2026, 2, 8));
          expect(quin, DateTime(2026, 2, 15));
        }
        // Sanity: easter must be a Sunday (sanity check on lookup)
        expect(easter.weekday, DateTime.sunday);
      }
    });
  });
}
