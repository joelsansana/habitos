// Tests for the moveable-feast projector and the composed
// getFeastsForMonth. Together these prove the calendar is correct
// for ANY year, not just 2026.

import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/features/calendar/data/catholic_feasts.dart';
import 'package:habitos/features/calendar/data/moveable_feasts.dart';

void main() {
  group('MoveableFeasts.forYear(2026)', () {
    // Anchor values for 2026: Easter = April 5.
    final year = 2026;
    final easter = DateTime(2026, 4, 5);

    test('Septuagesima is 63 days before Easter', () {
      final result = MoveableFeasts.forYear(year);
      final sept = result.firstWhere((f) => f.name == 'Septuagesima Sunday');
      expect(sept.date, DateTime(2026, 2, 1));
    });

    test('Sexagesima is 56 days before Easter', () {
      final sept = MoveableFeasts.forYear(year)
          .firstWhere((f) => f.name == 'Sexagesima Sunday');
      expect(sept.date, DateTime(2026, 2, 8));
    });

    test('Quinquagesima is 49 days before Easter', () {
      final sex = MoveableFeasts.forYear(year)
          .firstWhere((f) => f.name == 'Quinquagesima Sunday');
      expect(sex.date, DateTime(2026, 2, 15));
    });

    test('Ash Wednesday is 46 days before Easter', () {
      final ash = MoveableFeasts.forYear(year)
          .firstWhere((f) => f.name == 'Quarta-feira de Cinzas');
      // Calendar-correct assertion: DateTime(2026, 2, 18) is local midnight.
      // Comparing with easter.subtract(Duration(days: 46)) is brittle around
      // DST — the projector is right, the Duration math is off.
      expect(ash.date, DateTime(2026, 2, 18));
    });

    test('Palm Sunday is 7 days before Easter', () {
      final palm = MoveableFeasts.forYear(year)
          .firstWhere((f) => f.name == 'Domingo de Ramos');
      expect(palm.date, DateTime(2026, 3, 29));
    });

    test('Holy Thursday is 3 days before Easter and is a holy day', () {
      final thurs = MoveableFeasts.forYear(year)
          .firstWhere((f) => f.name == 'Quinta-feira Santa');
      expect(thurs.date, DateTime(2026, 4, 2));
      expect(thurs.isHolyDayOfObligation, isTrue);
    });

    test('Good Friday is 2 days before Easter, full abstinence, holy day',
        () {
      final fri = MoveableFeasts.forYear(year)
          .firstWhere((f) => f.name == 'Sexta-feira Santa');
      expect(fri.date, DateTime(2026, 4, 3));
      expect(fri.isFullAbstinence, isTrue);
      expect(fri.isHolyDayOfObligation, isTrue);
    });

    test('Easter Sunday itself is in the list and is a holy day', () {
      final pascoa = MoveableFeasts.forYear(year)
          .firstWhere((f) => f.name == 'Páscoa do Senhor');
      expect(pascoa.date, DateTime(2026, 4, 5));
      expect(pascoa.isHolyDayOfObligation, isTrue);
    });

    test('Pentecost is 49 days after Easter', () {
      final pent = MoveableFeasts.forYear(year)
          .firstWhere((f) => f.name == 'Pentecostes');
      expect(pent.date, DateTime(2026, 5, 24));
    });

    test('Ascension is 39 days after Easter', () {
      final asc = MoveableFeasts.forYear(year)
          .firstWhere((f) => f.name == 'Ascensão do Senhor');
      expect(asc.date, DateTime(2026, 5, 14));
    });

    test('Corpus Christi is 60 days after Easter', () {
      final cc = MoveableFeasts.forYear(year)
          .firstWhere((f) => f.name == 'Corpus Christi');
      expect(cc.date, DateTime(2026, 6, 4));
    });

    test('Sacred Heart of Jesus is 68 days after Easter', () {
      final sh = MoveableFeasts.forYear(year)
          .firstWhere((f) => f.name == 'Sagrado Coração de Jesus');
      expect(sh.date, DateTime(2026, 6, 12));
    });

    test('Christ the King is the last Sunday of October', () {
      final ct = MoveableFeasts.forYear(year)
          .firstWhere((f) => f.name == 'Cristo Rei');
      expect(ct.date, DateTime(2026, 10, 25));
    });
  });

  // Cross-year regression: the values must be right for years OTHER
  // than 2026 too. That's the whole point of this refactor.
  group('MoveableFeasts cross-year (2022 and 2024)', () {
    test('2022 Easter = Apr 17, Pentecost = Jun 5', () {
      final easter = MoveableFeasts.forYear(2022)
          .firstWhere((f) => f.name == 'Páscoa do Senhor');
      expect(easter.date, DateTime(2022, 4, 17));
      final pent = MoveableFeasts.forYear(2022)
          .firstWhere((f) => f.name == 'Pentecostes');
      expect(pent.date, DateTime(2022, 6, 5));
    });

    test('2024 Easter = Mar 31, Ascension = May 9', () {
      final easter = MoveableFeasts.forYear(2024)
          .firstWhere((f) => f.name == 'Páscoa do Senhor');
      expect(easter.date, DateTime(2024, 3, 31));
      final asc = MoveableFeasts.forYear(2024)
          .firstWhere((f) => f.name == 'Ascensão do Senhor');
      expect(asc.date, DateTime(2024, 5, 9));
    });
  });

  group('getFeastsForMonth composition', () {
    test('April 2026 contains Easter Sunday on day 5 (NOT 17)', () {
      final apr = CatholicFeasts.getFeastsForMonth(2026, 4);
      final pascoa = apr.where((f) => f.name == 'Páscoa do Senhor').toList();
      // Single Páscoa entry — no duplicates from a leftover static row.
      expect(pascoa, hasLength(1));
      expect(pascoa.first.day, 5);
    });

    test('April 2022 contains Easter Sunday on day 17 (NOT 5)', () {
      // This is the regression test for the year-aware projector.
      // Pre-refactor, the static table would have shown Easter on April 5.
      final apr = CatholicFeasts.getFeastsForMonth(2022, 4);
      final pascoa = apr.where((f) => f.name == 'Páscoa do Senhor').toList();
      expect(pascoa, hasLength(1));
      expect(pascoa.first.day, 17);
    });

    test('May 2024 contains Ascension on day 9 (NOT 14)', () {
      // 2024 Ascension = May 9; pre-refactor would have shown May 14 (2026).
      final may = CatholicFeasts.getFeastsForMonth(2024, 5);
      final asc = may.where((f) => f.name == 'Ascensão do Senhor').toList();
      expect(asc, hasLength(1));
      expect(asc.first.day, 9);
    });

    test('February 2026 still shows Quarta-feira de Cinzas (from projector)',
        () {
      final feb = CatholicFeasts.getFeastsForMonth(2026, 2);
      final ash = feb.where((f) => f.name == 'Quarta-feira de Cinzas');
      expect(ash, isNotEmpty);
      expect(ash.first.day, 18);
    });

    test('February 2024 Ash Wednesday lands on Feb 14 (Lent starts earlier)',
        () {
      // 2024 Easter = Mar 31; Ash Wednesday = Mar 31 - 46 days = Feb 14.
      final feb = CatholicFeasts.getFeastsForMonth(2024, 2);
      final ash = feb.where((f) => f.name == 'Quarta-feira de Cinzas');
      expect(ash, hasLength(1));
      expect(ash.first.day, 14);
    });

    test('Fixed feasts are still present after the moveable-feast purge',
        () {
      // Sanity check: saints' days weren't collateral damage.
      final dec = CatholicFeasts.getFeastsForMonth(2026, 12);
      final names = dec.map((f) => f.name).toSet();
      expect(names, contains('Natal do Senhor'));
      expect(names, contains('Imaculada Conceição de Nossa Senhora'));
      expect(names, contains('São João, Apóstolo e Evangelista'));
    });
  });
}
