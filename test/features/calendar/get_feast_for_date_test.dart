// Tests for CatholicFeasts.getFeastForDate() — single-day lookups.
//
// The moveable-feast projector (PR1) made getFeastsForMonth year-aware.
// PR2 makes getFeastForDate date-year-aware as well, so a caller passing
// a specific date gets the right feast for that year, including moveable
// feasts that don't appear in the static table.

import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/features/calendar/data/catholic_feasts.dart';

void main() {
  group('getFeastForDate — fixed (static-table) feasts', () {
    test('returns Christmas on Dec 25 regardless of year', () {
      for (final year in [2024, 2025, 2026, 2030]) {
        final feast = CatholicFeasts.getFeastForDate(DateTime(year, 12, 25));
        expect(feast, isNotNull, reason: 'Dec 25 $year should be Christmas');
        expect(feast!.name, contains('Natal'));
        expect(feast.isHolyDayOfObligation, isTrue);
      }
    });

    test('returns Epiphany on Jan 6', () {
      final feast = CatholicFeasts.getFeastForDate(DateTime(2026, 1, 6));
      expect(feast, isNotNull);
      expect(feast!.name, contains('Epifania'));
    });

    test('returns null on a date with no feast in any year', () {
      // 2024-03-25 was Anunciação day, but in 2025 Anunciação falls on
      // March 25 too (it's fixed in the new calendar), so we use a date
      // that's reliably empty: 2026-04-30. The 30th in 2026 has only the
      // moveable feast fallback, which won't produce a CatholicFeast on
      // that date unless Pascoa is on it. Easter 2026 = April 5, so
      // Apr 30 has a saint (Santa Catarina de Siena) — instead pick
      // a known-empty date.
      // 2026-04-18 is empty by construction.
      final empty = CatholicFeasts.getFeastForDate(DateTime(2026, 4, 18));
      expect(empty, isNull);
    });
  });

  group('getFeastForDate — moveable feasts per year', () {
    test('Páscoa do Senhor resolves to April 5 in 2026', () {
      final easter = CatholicFeasts.getFeastForDate(DateTime(2026, 4, 5));
      expect(easter, isNotNull);
      expect(easter!.name, 'Páscoa do Senhor');
      expect(easter.isHolyDayOfObligation, isTrue);
    });

    test('Páscoa do Senhor resolves to April 17 in 2022', () {
      // Pre-refactor this would have returned null because the static
      // table no longer carries a hardcoded April 5 Páscoa.
      final easter = CatholicFeasts.getFeastForDate(DateTime(2022, 4, 17));
      expect(easter, isNotNull);
      expect(easter!.name, 'Páscoa do Senhor');
    });

    test('Páscoa do Senhor resolves to March 31 in 2024', () {
      final easter = CatholicFeasts.getFeastForDate(DateTime(2024, 3, 31));
      expect(easter, isNotNull);
      expect(easter!.name, 'Páscoa do Senhor');
    });

    test('Quarta-feira de Cinzas resolves to Feb 18 in 2026', () {
      final ash = CatholicFeasts.getFeastForDate(DateTime(2026, 2, 18));
      expect(ash, isNotNull);
      expect(ash!.name, 'Quarta-feira de Cinzas');
      expect(ash.isFullAbstinence, isTrue);
    });

    test('Quarta-feira de Cinzas resolves to Feb 14 in 2024', () {
      final ash = CatholicFeasts.getFeastForDate(DateTime(2024, 2, 14));
      expect(ash, isNotNull);
      expect(ash!.name, 'Quarta-feira de Cinzas');
    });

    test('Ascensão do Senhor resolves to May 14 in 2026', () {
      final asc = CatholicFeasts.getFeastForDate(DateTime(2026, 5, 14));
      expect(asc, isNotNull);
      expect(asc!.name, 'Ascensão do Senhor');
      expect(asc.isHolyDayOfObligation, isTrue);
    });

    test('Ascensão do Senhor resolves to May 9 in 2024', () {
      final asc = CatholicFeasts.getFeastForDate(DateTime(2024, 5, 9));
      expect(asc, isNotNull);
      expect(asc!.name, 'Ascensão do Senhor');
    });

    test('Pentecostes resolves to May 24 in 2026', () {
      final pent = CatholicFeasts.getFeastForDate(DateTime(2026, 5, 24));
      expect(pent, isNotNull);
      expect(pent!.name, 'Pentecostes');
    });

    test('Corpus Christi resolves to June 4 in 2026', () {
      final cc = CatholicFeasts.getFeastForDate(DateTime(2026, 6, 4));
      expect(cc, isNotNull);
      expect(cc!.name, 'Corpus Christi');
    });

    test('Cristo Rei resolves to Oct 25 in 2026', () {
      final ct = CatholicFeasts.getFeastForDate(DateTime(2026, 10, 25));
      expect(ct, isNotNull);
      expect(ct!.name, 'Cristo Rei');
    });

    test('Palm Sunday resolves correctly across years', () {
      // 2026 Easter = Apr 5, so Palm Sunday = Mar 29 2026.
      final palm2026 = CatholicFeasts.getFeastForDate(DateTime(2026, 3, 29));
      expect(palm2026, isNotNull);
      expect(palm2026!.name, 'Domingo de Ramos');

      // 2024 Easter = Mar 31, so Palm Sunday = Mar 24 2024.
      final palm2024 = CatholicFeasts.getFeastForDate(DateTime(2024, 3, 24));
      expect(palm2024, isNotNull);
      expect(palm2024!.name, 'Domingo de Ramos');
    });
  });

  group('getFeastForDate — fixed feasts stay fixed across years', () {
    test('São José stays on March 19 in years where it does not collide with a moveable Solemnity', () {
      // 2024 Easter = March 31, so March 19 is the 2nd Sunday of Lent
      // (Sunday of Lent wins); 2025 is similar (Easter = April 20);
      // but in 2026 Easter = April 5, and in 2027 Easter = March 28,
      // so March 19 in those years is not a Lent Sunday.
      for (final year in [2026, 2029, 2030]) {
        final feast = CatholicFeasts.getFeastForDate(DateTime(year, 3, 19));
        expect(feast, isNotNull, reason: 'Mar 19 $year should be São José');
        expect(feast!.name, contains('José'));
      }
    });

    test('Sagrada Família stays on January', () {
      // Jan 11 in modern calendar (in old calendar it was different)
      // — but our static table says Jan 11.
      final feast = CatholicFeasts.getFeastForDate(DateTime(2026, 1, 11));
      expect(feast, isNotNull);
      expect(feast!.name, contains('Sagrada Família'));
    });
  });

  group('getFeastForDate — collision handling', () {
    test('returns null on dates between known feasts', () {
      // 2026-04-18 has no feast in any source.
      final empty = CatholicFeasts.getFeastForDate(DateTime(2026, 4, 18));
      expect(empty, isNull);
    });

    test('moveable feast wins over static saint on the same date', () {
      // Liturgical precedence: a Solemnity (moveable) takes priority
      // over an optional saint memorial (static). Apr 5 in 2026 is
      // both Páscoa (moveable Solemnity) and São Vicente Ferrer
      // (static memorial); only one can be returned, and Páscoa wins.
      final apr5 = CatholicFeasts.getFeastForDate(DateTime(2026, 4, 5));
      expect(apr5, isNotNull);
      expect(apr5!.name, 'Páscoa do Senhor');
    });

    test('static saint wins when no moveable feast is scheduled', () {
      // A non-moveable day where only the static table has an entry.
      final jose = CatholicFeasts.getFeastForDate(DateTime(2026, 3, 19));
      expect(jose, isNotNull);
      expect(jose!.name, contains('José'));
    });
  });

  group('getFeastForYmd — convenience accessor', () {
    test('matches getFeastForDate(DateTime(y, m, d))', () {
      final via1 = CatholicFeasts.getFeastForDate(DateTime(2026, 5, 14));
      final via2 = CatholicFeasts.getFeastForYmd(2026, 5, 14);
      expect(via1, isNotNull);
      expect(via2, isNotNull);
      expect(via1!.name, via2!.name);
    });
  });
}
