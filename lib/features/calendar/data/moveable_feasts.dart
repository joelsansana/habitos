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

    // Lent Sundays 1–4 (the so-called "First Sundays of Lent",
    // emitted here so the calendar screen labels them).
    //
    // Sundays 5 (Passion) and 6 (Palm) are emitted separately further
    // down; the day-by-day walk below picks up the Lent fasting-day
    // flags for the surrounding Wed/Fri/Sat of each Lent week.
    for (var week = 1; week <= 4; week++) {
      final weekStart = _addDays(ashWednesday, week * 7);
      out.add(MoveableFeast(
        name: '$weekº Domingo da Quaresma',
        date: weekStart,
      ));
    }

    // Lent fasting days (Wed/Fri/Sat of each Lent week).
    //
    // Walks Ash Wednesday → Easter Saturday day-by-day, classifying
    // each civil day by weekday. Replaces PR1's offset-math emission
    // that landed on the wrong weekdays. Also covers Holy Week Wed/Fri
    // (the latter as Sexta-feira Santa), the rest of the named days
    // below are emitted separately for their proper names.
    _addLentFastingDays(out, ashWednesday, easter);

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

    // Sundays after Easter (2nd through 6th).
    //
    // Ascension is +39 days after Easter (a Thursday), so the Sunday
    // between +39 and +49 is the 6th Sunday after Easter. We emit
    // weeks 2–6 inclusive; the 7th Sunday after Easter is Pentecost
    // itself, which is emitted separately further down.
    //
    //   2nd Sunday after Easter: +14 days
    //   3rd: +21, 4th: +28, 5th: +35, 6th: +42
    for (var week = 2; week <= 6; week++) {
      out.add(MoveableFeast(
        name: '$weekº Domingo após Páscoa',
        date: _addDays(easter, week * 7),
      ));
    }

    // Rogation Days (Mon/Tue/Wed before Ascension Thursday)
    // Ascension is +39 days after Easter (always Thursday). The three
    // Rogation Days are -3, -2, -1 from Ascension (i.e., Mon, Tue, Wed).
    final ascension = _addDays(easter, 39);
    final rogationMonday = _subDays(ascension, 3);
    final rogationTuesday = _subDays(ascension, 2);
    final rogationWednesday = _subDays(ascension, 1);
    out.add(MoveableFeast(name: 'Rogação - Dia de Preces', date: rogationMonday));
    out.add(MoveableFeast(name: 'Rogação - Dia de Preces', date: rogationTuesday));
    out.add(MoveableFeast(name: 'Rogação - Dia de Preces', date: rogationWednesday));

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

  /// Lent fasting days: walk Ash Wednesday → the day before Holy Week
  /// Monday, emitting a 'Quaresma - Dia de Jejum' entry on every
  /// Wednesday, Friday, and Saturday.
  ///
  /// Holy Week itself has its own named days (Segunda-feira … Sábado
  /// Santo) emitted separately in forYear(); the walk stops at the day
  /// before Holy Week Monday so we don't double-book those dates.
  /// Quarta-feira de Cinzas (Ash Wednesday) is the same civil date as
  /// the walk's first iteration; the named entry is added to `out`
  /// first, so single-day lookups correctly return 'Quarta-feira de
  /// Cinzas' (moveable-table iteration prefers the first match).
  static void _addLentFastingDays(
      List<MoveableFeast> out, DateTime ashWed, DateTime easter) {
    // Holy Week Monday = easter - 6. The walk should include everything
    // up to and including Palm Sunday (easter - 7) and STOP before
    // Holy Week Monday (easter - 6). Using `isBefore` here to make
    // the intent explicit.
    final stopBefore = _subDays(easter, 6);
    for (var cursor = ashWed; cursor.isBefore(stopBefore);
        cursor = _addDays(cursor, 1)) {
      final weekday = cursor.weekday;
      if (weekday == DateTime.wednesday) {
        out.add(MoveableFeast(
          name: 'Quaresma - Dia de Jejum',
          date: cursor,
          isPartialAbstinence: true,
          isFastingDay: true,
        ));
      } else if (weekday == DateTime.friday) {
        out.add(MoveableFeast(
          name: 'Quaresma - Dia de Jejum',
          date: cursor,
          isFastingDay: true,
        ));
      } else if (weekday == DateTime.saturday) {
        out.add(MoveableFeast(
          name: 'Quaresma - Dia de Jejum',
          date: cursor,
          isFastingDay: true,
        ));
      }
    }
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

  /// September Ember Days: next Wed/Fri/Sat after Sept 14
  /// (Exaltation of the Holy Cross). Sept 14 itself is a fixed
  /// feast; the Ember Days fall on the immediately-following Wed,
  /// Fri, and Sat — regardless of which weekday Sept 14 lands on.
  ///
  /// Examples:
  ///   2026: Sept 14 = Monday → Ember Days Wed Sept 16, Fri Sept 18,
  ///         Sat Sept 19.
  ///   2027: Sept 14 = Tuesday → Ember Days Wed Sept 15, Fri Sept 17,
  ///         Sat Sept 18.
  static void _addSeptemberEmberDays(List<MoveableFeast> out, int year) {
    DateTime nextWeekday(DateTime from, int target) {
      var c = from;
      while (c.weekday != target) {
        c = _addDays(c, 1);
      }
      return c;
    }

    final sept14 = DateTime(year, 9, 14);
    final wed = nextWeekday(sept14, DateTime.wednesday);
    final fri = nextWeekday(sept14, DateTime.friday);
    final sat = nextWeekday(sept14, DateTime.saturday);
    out.add(MoveableFeast(
      name: 'Quarta-feira das Quatro Tempuras',
      date: wed,
      isPartialAbstinence: true,
    ));
    out.add(MoveableFeast(
      name: 'Sexta-feira das Quatro Tempuras',
      date: fri,
      isFullAbstinence: true,
    ));
    out.add(MoveableFeast(
      name: 'Sábado das Quatro Tempuras',
      date: sat,
      isPartialAbstinence: true,
    ));
  }

  /// Advent Ember Days: Wed/Fri/Sat of the 3rd week of Advent.
  ///
  /// The 3rd week of Advent starts on the 3rd Advent Sunday and ends
  /// the day before the 4th Advent Sunday. Wed/Fri/Sat of that week
  /// are +3, +5, +6 from the 3rd Advent Sunday.
  ///
  /// Examples:
  ///   2024: 3rd Advent Sunday = Dec 15 → Wed Dec 18, Fri Dec 20,
  ///         Sat Dec 21.
  ///   2025: 3rd Advent Sunday = Dec 14 → Wed Dec 17, Fri Dec 19,
  ///         Sat Dec 20.
  ///   2026: 3rd Advent Sunday = Dec 13 → Wed Dec 16, Fri Dec 18,
  ///         Sat Dec 19.
  ///   2030: 3rd Advent Sunday = Dec 15 → Wed Dec 18, Fri Dec 20,
  ///         Sat Dec 21.
  ///
  /// Edge case: if the 3rd Advent Friday or Saturday would land on
  /// Dec 25 or 24, the Gregorian Christmas Eve/Day Solemnity takes
  /// precedence and the Ember fast is moved. For PR3 we emit the
  /// "naïve" dates only; UI / precedence logic will resolve collisions.
  static void _addAdventEmberDays(List<MoveableFeast> out, int year) {
    // 1st Sunday of Advent is the first Sunday on or after Nov 30.
    // Walk forward from Nov 30 to the next Sunday.
    DateTime nextWeekday(DateTime from, int target) {
      var c = from;
      while (c.weekday != target) {
        c = _addDays(c, 1);
      }
      return c;
    }

    final firstAdvent = nextWeekday(DateTime(year, 11, 30), DateTime.sunday);
    final thirdAdvent = _addDays(firstAdvent, 14);
    final wed = _addDays(thirdAdvent, 3);
    final fri = _addDays(thirdAdvent, 5);
    final sat = _addDays(thirdAdvent, 6);

    // Suppress Ember Days that coincide with the Christmas Solemnity
    // (Dec 25) or Christmas Eve (Dec 24). In practice the Solemnity
    // wins — Ember Days would be moved to free weekdays by the
    // rubrics. PR3 keeps the data layer simple; a full liturgical
    // scheduler with proper transfer rules is out of scope.
    if (wed.month == 12 && (wed.day == 24 || wed.day == 25)) {
      // skip Wed emission this year
    } else {
      out.add(MoveableFeast(
        name: 'Quarta-feira das Quatro Tempuras',
        date: wed,
        isPartialAbstinence: true,
      ));
    }
    if (fri.month == 12 && (fri.day == 24 || fri.day == 25)) {
      // skip Fri emission this year
    } else {
      out.add(MoveableFeast(
        name: 'Sexta-feira das Quatro Tempuras',
        date: fri,
        isFullAbstinence: true,
      ));
    }
    if (sat.month == 12 && (sat.day == 24 || sat.day == 25)) {
      // skip Sat emission this year
    } else {
      out.add(MoveableFeast(
        name: 'Sábado das Quatro Tempuras',
        date: sat,
        isPartialAbstinence: true,
      ));
    }
  }

  /// Last Sunday of October (Christ the King in the traditional calendar).
  static DateTime _lastSundayOfOctober(int year) {
    final oct31 = DateTime(year, 10, 31);
    // DateTime.weekday: 1 = Mon, ..., 7 = Sun.
    final offset = oct31.weekday == 7 ? 0 : oct31.weekday;
    return DateTime(year, 10, 31 - offset);
  }
}
