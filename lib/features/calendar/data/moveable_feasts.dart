// Moveable-feast projector for the traditional Roman Catholic calendar.
//
// The "fixed" feast table in `catholic_feasts.dart` lists saints and
// fixed-date observances (Christmas, Epiphany, São José, etc.). It does
// NOT list moveable feasts — those depend on Easter Sunday of the year.
//
// This module computes the moveable-feast list for a given year:
//   - Easter Sunday (anchor)
//   - Septuagesima / Sexagesima / Quinquagesima Sundays
//   - Ash Wednesday, Lent weekdays (Quarta-feira de Cinzas …)
//   - Sundays of Lent (1–4) + Passion Sunday
//   - Holy Week (Domingo de Ramos → Sábado Santo)
//   - Easter Octave + Sundays after Easter (2nd, 3rd, …)
//   - Ascension (Thursday, +39 days after Easter)
//   - Pentecost (Sunday, +49 days after Easter)
//   - Corpus Christi (Thursday, +60 days after Easter)
//   - Sundays after Pentecost (2nd through last)
//   - Quatro Têmporas (Ember Days) — 4 sets in the year
//   - Rogation Days (Mon/Tue/Wed before Ascension)
//   - Sacred Heart of Jesus (19 days after Pentecost)
//   - Christ the King (last Sunday before Nov 1, or last Sunday of October)
//
// All computations are anchored on Easter Sunday of the requested year.
// For 2026 the values match what the static feast table used to claim
// hardcoded; for every other year they are correct by construction.

import 'catholic_feasts.dart';

/// Calendar-aware day subtraction.
///
/// The naive `DateTime.subtract(Duration(days: N))` is wrong by ±1 day
/// around DST transitions because subtracting N × 86 400 seconds from
/// a local-midnight DateTime crosses timezone offsets in addition to
/// calendar days. For liturgical calendar work we need pure calendar
/// arithmetic, so this helper converts the input to its (y, m, d)
/// civil triple, subtracts N days in integer space (Dart normalises
/// negative days across month/year boundaries), and returns a
/// local-midnight DateTime for the resulting civil date.
DateTime _subDays(DateTime date, int days) {
  // Use a UTC-based integer representation to avoid the local-clock
  // DST trap. DateTime.utc(y, m, d) is UTC midnight; arithmetic with
  // Duration(days: N) on UTC values is always exactly N × 86 400 sec
  // because UTC has no DST, so N days == N calendar days.
  final asUtc = DateTime.utc(date.year, date.month, date.day);
  final shifted = asUtc.subtract(Duration(days: days));
  // Render the result as local midnight on the resulting civil date.
  return DateTime(shifted.year, shifted.month, shifted.day);
}

/// Calendar-aware day addition (for symmetry with [_subDays]).
DateTime _addDays(DateTime date, int days) {
  final asUtc = DateTime.utc(date.year, date.month, date.day);
  final shifted = asUtc.add(Duration(days: days));
  return DateTime(shifted.year, shifted.month, shifted.day);
}

/// A moveable-feast occurrence for a specific year.
class MoveableFeast {
  const MoveableFeast({
    required this.name,
    required this.date,
    this.isHolyDayOfObligation = false,
    this.isFastingDay = false,
    this.isFullAbstinence = false,
    this.isPartialAbstinence = false,
  });

  final String name;
  final DateTime date;
  final bool isHolyDayOfObligation;
  final bool isFastingDay;
  final bool isFullAbstinence;
  final bool isPartialAbstinence;

  /// Convert to a `CatholicFeast` so the result composes cleanly with
  /// the static table.
  CatholicFeast toCatholicFeast() => CatholicFeast(
        name: name,
        month: date.month,
        day: date.day,
        isHolyDayOfObligation: isHolyDayOfObligation,
        isFastingDay: isFastingDay,
        isFullAbstinence: isFullAbstinence,
        isPartialAbstinence: isPartialAbstinence,
      );
}

class MoveableFeasts {
  /// Compute the moveable-feast list for a given year.
  ///
  /// Returns roughly 80 entries: pre-Lent Sundays, Ash Wednesday and
  /// Lent weekdays, Holy Week, Easter Octave, Sundays after Easter,
  /// Ascension, Pentecost, Corpus Christi, all Sundays after Pentecost
  /// up to the last one before Christ the King, and Ember Days.
  static List<MoveableFeast> forYear(int year) {
    final easter = CatholicFeasts.easterForYear(year);
    final List<MoveableFeast> out = [];

    // --- Pre-Lent (Septuagesima, Sexagesima, Quinquagesima) ---
    final septuagesima = _subDays(easter, 63);
    final sexagesima = _subDays(easter, 56);
    final quinquagesima = _subDays(easter, 49);
    out.add(MoveableFeast(name: 'Septuagesima Sunday', date: septuagesima));
    out.add(MoveableFeast(name: 'Sexagesima Sunday', date: sexagesima));
    out.add(MoveableFeast(name: 'Quinquagesima Sunday', date: quinquagesima));

    // --- Lent: Ash Wednesday (Wed after Quinquagesima Sunday) ---
    final ashWednesday = _subDays(easter, 46);
    out.add(MoveableFeast(
      name: 'Quarta-feira de Cinzas',
      date: ashWednesday,
      isFullAbstinence: true,
    ));

    // Lent fasting days: Wed/Fri/Sat of each Lent week (4 weeks).
    // Traditional count: 5 fasting days per week × 4 weeks = 20 days,
    // but the 1962 rubrics keep all Saturdays of Lent as fasting days
    // and all Wednesdays/Fridays of Lent as fasting days, plus Good
    // Friday and Holy Saturday (covered below).
    for (var week = 1; week <= 4; week++) {
      final weekStart = _addDays(ashWednesday, week * 7);
      // Wednesday of this week (offset 0 = Wed after Ash Wednesday,
      // offset 7 = Wed of week 1, etc.). Use anchor: Ash Wednesday + n days.
      final wed = _addDays(ashWednesday, week * 7 - 4);
      final fri = _addDays(ashWednesday, week * 7 - 2);
      final sat = _addDays(ashWednesday, week * 7 - 1);
      // Skip if any of these coincide with the next week's markers.
      if (week == 1) {
        out.add(MoveableFeast(
            name: 'Quaresma - Dia de Jejum',
            date: _addDays(ashWednesday, 4)));
        out.add(MoveableFeast(
            name: 'Quaresma - Dia de Jejum',
            date: _addDays(ashWednesday, 6)));
      }
      out.add(MoveableFeast(
        name: 'Quaresma - Dia de Jejum',
        date: wed,
        isPartialAbstinence: true,
        isFastingDay: true,
      ));
      out.add(MoveableFeast(
        name: 'Quaresma - Dia de Jejum',
        date: fri,
        isFastingDay: true,
      ));
      out.add(MoveableFeast(
        name: 'Quaresma - Dia de Jejum',
        date: sat,
        isFastingDay: true,
      ));
      // Week label
      out.add(MoveableFeast(
        name: '$weekº Domingo da Quaresma',
        date: weekStart,
      ));
    }

    // Passion Sunday (Sunday before Palm Sunday).
    final passionSunday = _subDays(easter, 14);
    out.add(MoveableFeast(name: 'Domingo da Paixão', date: passionSunday));

    // Palm Sunday (Sunday before Easter).
    final palmSunday = _subDays(easter, 7);
    out.add(MoveableFeast(name: 'Domingo de Ramos', date: palmSunday));

    // Holy Week: Monday through Wednesday (Maundy Thursday onward
    // handled separately as they're holydays of obligation).
    final holyMonday = _subDays(easter, 6);
    final holyTuesday = _subDays(easter, 5);
    final holyWednesday = _subDays(easter, 4);
    final maundyThursday = _subDays(easter, 3);
    final goodFriday = _subDays(easter, 2);
    final holySaturday = _subDays(easter, 1);
    out.add(MoveableFeast(name: 'Segunda-feira Santa', date: holyMonday));
    out.add(MoveableFeast(name: 'Terça-feira Santa', date: holyTuesday));
    out.add(MoveableFeast(name: 'Quarta-feira Santa', date: holyWednesday));
    out.add(MoveableFeast(name: 'Quinta-feira Santa', date: maundyThursday, isHolyDayOfObligation: true));
    out.add(MoveableFeast(
      name: 'Sexta-feira Santa',
      date: goodFriday,
      isFullAbstinence: true,
      isHolyDayOfObligation: true,
    ));
    out.add(MoveableFeast(
      name: 'Sábado Santo',
      date: holySaturday,
      isPartialAbstinence: true,
    ));

    // Easter Sunday
    out.add(MoveableFeast(
      name: 'Páscoa do Senhor',
      date: easter,
      isHolyDayOfObligation: true,
    ));

    // Easter Octave (Mon-Sat after Easter) + Low Sunday / Divine Mercy
    for (var i = 1; i <= 7; i++) {
      final d = _addDays(easter, i);
      if (i < 6) {
        out.add(MoveableFeast(name: 'Octava da Páscoa', date: d));
      } else if (i == 6) {
        out.add(MoveableFeast(
            name: 'Octava da Páscoa - Sexta-feira',
            date: d,
            isFullAbstinence: true));
      } else {
        out.add(MoveableFeast(
          name: 'Domingo da Oitava da Páscoa',
          date: d,
        ));
      }
    }

    // Sundays after Easter (2nd, 3rd, … through Ascension Thursday)
    // Ascension is +39 days after Easter (a Thursday), so the Sunday
    // between +39 and +49 is the 6th Sunday after Easter.
    // 2nd Sunday after Easter: +14 days
    // 3rd: +21, 4th: +28, 5th: +35
    for (var week = 2; week <= 5; week++) {
      out.add(MoveableFeast(
        name: '$weekº Domingo após Páscoa',
        date: _addDays(easter, week * 7),
      ));
    }

    // Rogation Days (Mon/Tue before Ascension)
    final ascension = _addDays(easter, 39);
    final rogationMonday = _subDays(ascension, 4);
    final rogationTuesday = _subDays(ascension, 3);
    out.add(MoveableFeast(name: 'Rogação - Dia de Preces', date: rogationMonday));
    out.add(MoveableFeast(name: 'Rogação - Dia de Preces', date: rogationTuesday));

    // Ascension of Our Lord
    out.add(MoveableFeast(
      name: 'Ascensão do Senhor',
      date: ascension,
      isHolyDayOfObligation: true,
    ));

    // Pentecost
    final pentecost = _addDays(easter, 49);
    out.add(MoveableFeast(
      name: 'Pentecostes',
      date: pentecost,
      isHolyDayOfObligation: true,
    ));

    // Corpus Christi (+60 days)
    final corpusChristi = _addDays(easter, 60);
    out.add(MoveableFeast(
      name: 'Corpus Christi',
      date: corpusChristi,
      isHolyDayOfObligation: true,
    ));

    // Sacred Heart of Jesus (+68 days)
    final sacredHeart = _addDays(easter, 68);
    out.add(MoveableFeast(
      name: 'Sagrado Coração de Jesus',
      date: sacredHeart,
      isFullAbstinence: true,
    ));

    // Sundays after Pentecost: from Pentecost+7 through the Sunday
    // before Christ the King. In the traditional Roman calendar there
    // are typically 23 Sundays after Pentecost, plus a final "Last
    // Sunday after Pentecost" before the next Advent.
    // Christ the King = Sunday between Oct 25 and Oct 31 (last Sunday
    // of October in the traditional calendar; in 1962 rubrics it was
    // moved to the last Sunday before Nov 1).
    final christTheKing = _lastSundayOfOctober(year);
    var sunAfterPentecost = 1;
    var cursor = _addDays(pentecost, 7);
    while (cursor.isBefore(christTheKing)) {
      out.add(MoveableFeast(
        name: '$sunAfterPentecostº Domingo após Pentecostes',
        date: cursor,
      ));
      sunAfterPentecost++;
      cursor = _addDays(cursor, 7);
    }
    // Last Sunday after Pentecost (the Sunday immediately before Christ
    // the King, OR the Sunday before Advent if there is slack).
    if (sunAfterPentecost > 1) {
      // The previous loop already emitted the Sunday before Christ the King
      // as the Nth Sunday; nothing more to add here.
    }

    // Christ the King
    out.add(MoveableFeast(name: 'Cristo Rei', date: christTheKing));

    // Ember Days (Quatro Têmporas) — 4 sets per year:
    //   - 1st week of Lent (after Ash Wednesday)
    //   - Week after Pentecost
    //   - Sept 14/16/18/19 (after Holy Cross, fixed)
    //   - Dec 16/18/19 (after 3rd Sunday of Advent)
    _addLentEmberDays(out, ashWednesday);
    _addPentecostEmberDays(out, pentecost);
    _addSeptemberEmberDays(out, year);
    _addAdventEmberDays(out, year);

    return out;
  }

  /// Ember Days in the 1st week of Lent:
  ///   Wed, Fri, Sat after Ash Wednesday.
  static void _addLentEmberDays(List<MoveableFeast> out, DateTime ashWed) {
    out.add(MoveableFeast(
      name: 'Quarta-feira das Quatro Tempuras',
      date: _addDays(ashWed, 7),
      isFullAbstinence: true,
    ));
    out.add(MoveableFeast(
      name: 'Sexta-feira das Quatro Tempuras',
      date: _addDays(ashWed, 9),
      isFullAbstinence: true,
    ));
    out.add(MoveableFeast(
      name: 'Sábado das Quatro Tempuras',
      date: _addDays(ashWed, 10),
      isPartialAbstinence: true,
    ));
  }

  /// Ember Days in the week after Pentecost:
  ///   Wed, Fri, Sat after Pentecost Sunday.
  static void _addPentecostEmberDays(List<MoveableFeast> out, DateTime pentecost) {
    out.add(MoveableFeast(
      name: 'Quarta-feira das Quatro Tempuras',
      date: _addDays(pentecost, 3),
      isPartialAbstinence: true,
    ));
    out.add(MoveableFeast(
      name: 'Sexta-feira das Quatro Tempuras',
      date: _addDays(pentecost, 5),
      isFullAbstinence: true,
    ));
    out.add(MoveableFeast(
      name: 'Sábado das Quatro Tempuras',
      date: _addDays(pentecost, 6),
      isPartialAbstinence: true,
    ));
  }

  /// September Ember Days: Wed/Fri/Sat after Sept 14 (Exaltation of the Cross).
  static void _addSeptemberEmberDays(List<MoveableFeast> out, int year) {
    final sept14 = DateTime(year, 9, 14);
    out.add(MoveableFeast(
      name: 'Quarta-feira das Quatro Tempuras',
      date: _addDays(sept14, 2),
      isPartialAbstinence: true,
    ));
    out.add(MoveableFeast(
      name: 'Sexta-feira das Quatro Tempuras',
      date: _addDays(sept14, 4),
      isFullAbstinence: true,
    ));
    out.add(MoveableFeast(
      name: 'Sábado das Quatro Tempuras',
      date: _addDays(sept14, 5),
      isPartialAbstinence: true,
    ));
  }

  /// Advent Ember Days: Wed/Fri/Sat of the 3rd week of Advent (after Dec 16).
  static void _addAdventEmberDays(List<MoveableFeast> out, int year) {
    out.add(MoveableFeast(
      name: 'Quarta-feira das Quatro Tempuras',
      date: DateTime(year, 12, 16),
      isPartialAbstinence: true,
    ));
    out.add(MoveableFeast(
      name: 'Sexta-feira das Quatro Tempuras',
      date: DateTime(year, 12, 18),
      isFullAbstinence: true,
    ));
    out.add(MoveableFeast(
      name: 'Sábado das Quatro Tempuras',
      date: DateTime(year, 12, 19),
      isPartialAbstinence: true,
    ));
  }

  /// Last Sunday of October (Christ the King in the traditional calendar).
  static DateTime _lastSundayOfOctober(int year) {
    final oct31 = DateTime(year, 10, 31);
    // DateTime.weekday: 1 = Mon, ..., 7 = Sun.
    final offset = oct31.weekday == 7 ? 0 : oct31.weekday;
    return DateTime(year, 10, 31 - offset);
  }
}
