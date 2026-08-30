/// Liturgical notification scheduler (pure Dart, no Flutter deps).
///
/// Computes the set of (time, body, kind) notifications for a given date
/// under a given set of [LiturgyPrefs]. Pure functions, unit-testable.
///
/// Two-stage pattern for every trigger:
///   - **pre-fire**: 10 minutes before the canonical time, with a
///     "in 10 minutes" message.
///   - **at-fire**: at the canonical time, with an "it's time" message.
///
/// Quiet hours: any pre/at whose hour-min falls inside [quietStart, quietEnd)
/// is suppressed. The window is half-open on both sides so a 22:00 quiet
/// start and 07:00 quiet end suppress 22:00 exactly through 06:59. Window
/// may wrap midnight (start > end means overnight suppression).
library;

/// A single Mass time entered by the user (e.g. weekday at 08:00, Saturday
/// vigil at 19:00).
class MassScheduleEntry {
  /// 1=Mon, …, 7=Sun. Mirrors Dart's [DateTime.weekday].
  final int weekday;
  final int hour;
  final int minute;
  final String label;

  const MassScheduleEntry({
    required this.weekday,
    required this.hour,
    required this.minute,
    required this.label,
  });

  Map<String, dynamic> toJson() => {
        'weekday': weekday,
        'hour': hour,
        'minute': minute,
        'label': label,
      };

  factory MassScheduleEntry.fromJson(Map<String, dynamic> json) {
    return MassScheduleEntry(
      weekday: json['weekday'] as int,
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      label: json['label'] as String,
    );
  }
}

/// User prefs for liturgical notifications.
///
/// Defaults:
///   - massTimeEnabled = true (opt-out per Joel's 2026-07-15 decision)
///   - santoDoDiaEnabled = true
///   - angelusEnabled = true
///   - officeHoursEnabled = true
///   - quietHoursStart = 22*60
///   - quietHoursEnd = 7*60
///   - preRollMinutes = 10
class LiturgyPrefs {
  final bool massTimeEnabled;
  final List<MassScheduleEntry> massSchedules;
  final bool santoDoDiaEnabled;
  final bool angelusEnabled;
  final bool officeHoursEnabled;
  final int quietHoursStart; // minutes since midnight, 0..1439
  final int quietHoursEnd;
  final int preRollMinutes;

  const LiturgyPrefs({
    this.massTimeEnabled = true,
    this.massSchedules = const [],
    this.santoDoDiaEnabled = true,
    this.angelusEnabled = true,
    this.officeHoursEnabled = true,
    this.quietHoursStart = 22 * 60,
    this.quietHoursEnd = 7 * 60,
    this.preRollMinutes = 10,
  });

  bool get quietHoursEnabled => quietHoursStart != quietHoursEnd;

  LiturgyPrefs copyWith({
    bool? massTimeEnabled,
    List<MassScheduleEntry>? massSchedules,
    bool? santoDoDiaEnabled,
    bool? angelusEnabled,
    bool? officeHoursEnabled,
    int? quietHoursStart,
    int? quietHoursEnd,
    int? preRollMinutes,
  }) {
    return LiturgyPrefs(
      massTimeEnabled: massTimeEnabled ?? this.massTimeEnabled,
      massSchedules: massSchedules ?? this.massSchedules,
      santoDoDiaEnabled: santoDoDiaEnabled ?? this.santoDoDiaEnabled,
      angelusEnabled: angelusEnabled ?? this.angelusEnabled,
      officeHoursEnabled: officeHoursEnabled ?? this.officeHoursEnabled,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
      preRollMinutes: preRollMinutes ?? this.preRollMinutes,
    );
  }
}

/// A single scheduled notification as planned for a given date.
class LiturgySlot {
  /// Stable kind label used by [NotificationService] to bind to a
  /// notification ID range and to build a debug-friendly id.
  final String kind;

  /// True if this is the 10-min-pre-roll; false if it's the at-time.
  final bool isPre;

  /// Wall-clock time of the slot, expressed as minutes since midnight.
  /// For a pre-roll, this is 10 min *before* the canonical time.
  final int minutesOfDay;

  final String title;
  final String body;

  const LiturgySlot({
    required this.kind,
    required this.isPre,
    required this.minutesOfDay,
    required this.title,
    required this.body,
  });

  int get hour => minutesOfDay ~/ 60;
  int get minute => minutesOfDay % 60;
}

/// Compute the full set of liturgical slots for a single [date].
///
/// [prefs] decides which kinds are emitted (mass, santo, angelus,
/// office). [todaySantoName] is the Santo do Dia for [date] (computed by
/// the readings feature); null → use a generic placeholder.
///
/// Quiet hours: any slot whose `minutesOfDay` lies inside the
/// `[quietStart, quietEnd)` window is dropped. The window may wrap
/// midnight (start > end).
List<LiturgySlot> liturgySlotsForDate({
  required DateTime date,
  required LiturgyPrefs prefs,
  String? todaySantoName,
}) {
  final out = <LiturgySlot>[];
  final dow = date.weekday; // 1 = Mon, 7 = Sun.

  void maybeAdd({
    required String kind,
    required int canonicalMin,
    required String preTitle,
    required String preBody,
    required String atTitle,
    required String atBody,
  }) {
    void tryEmit(int min, bool isPre) {
      if (!_insideQuiet(min, prefs)) {
        out.add(LiturgySlot(
          kind: kind,
          isPre: isPre,
          minutesOfDay: min,
          title: isPre ? preTitle : atTitle,
          body: isPre ? preBody : atBody,
        ));
      }
    }

    tryEmit(canonicalMin - prefs.preRollMinutes, true);
    tryEmit(canonicalMin, false);
  }

  // ── Mass time ──
  if (prefs.massTimeEnabled) {
    for (final m in prefs.massSchedules.where((m) => m.weekday == dow)) {
      final canonical = m.hour * 60 + m.minute;
      maybeAdd(
        kind: 'mass',
        canonicalMin: canonical,
        preTitle: 'Missa em ${prefs.preRollMinutes} minutos',
        preBody: '${m.label} — começa em breve.',
        atTitle: 'Hora da Missa',
        atBody: '${m.label} — é agora.',
      );
    }
  }

  // ── Santo do Dia ──
  if (prefs.santoDoDiaEnabled) {
    const canonical = 8 * 60; // 08:00 daily.
    final name = todaySantoName ?? 'Santo do Dia';
    maybeAdd(
      kind: 'santo',
      canonicalMin: canonical,
      preTitle: 'Santo do Dia em ${prefs.preRollMinutes} minutos',
      preBody: 'Hoje celebramos $name.',
      atTitle: 'Santo do Dia',
      atBody: 'Hoje celebramos $name.',
    );
  }

  // ── Angelus ──
  if (prefs.angelusEnabled) {
    for (final t in const [6 * 60, 12 * 60, 18 * 60]) {
      maybeAdd(
        kind: 'angelus',
        canonicalMin: t,
        preTitle: 'Hora do Angelus em ${prefs.preRollMinutes} minutos',
        preBody: 'O Anjo do Senhor se vos declara…',
        atTitle: 'Hora do Angelus',
        atBody: 'O Anjo do Senhor se vos declara…',
      );
    }
  }

  // ── Divinum Officium (the small hours) ──
  if (prefs.officeHoursEnabled) {
    // Lauds (≈dawn), Prima (mid-morning), Tertia (midday),
    // Sexta (mid-afternoon), Nona (before Vespers), Vésperas (≈sunset),
    // Completas (≈bedtime). For PR4 we emit Lauds, Tertia, Sexta, Nona,
    // Vésperas — five short markers. (Angelus already covers midday.)
    for (final t in const [
      6 * 60 + 30, // Lauds
      9 * 60, // Tertia
      12 * 60 + 30, // Sexta
      15 * 60, // Nona
      18 * 60 + 30, // Vésperas
    ]) {
      maybeAdd(
        kind: 'office',
        canonicalMin: t,
        preTitle: 'Hora litúrgica em ${prefs.preRollMinutes} minutos',
        preBody: 'Momento de oração — Ofício Divino.',
        atTitle: 'Hora litúrgica',
        atBody: 'Momento de oração — Ofício Divino.',
      );
    }
  }

  return out..sort((a, b) => a.minutesOfDay.compareTo(b.minutesOfDay));
}

/// True iff [minutesOfDay] (0..1439) lies inside the quiet window
/// [start, end). May wrap midnight (start > end).
bool _insideQuiet(int minutesOfDay, LiturgyPrefs prefs) {
  if (!prefs.quietHoursEnabled) return false;
  final s = prefs.quietHoursStart;
  final e = prefs.quietHoursEnd;
  if (s == e) return false;
  if (s < e) {
    return minutesOfDay >= s && minutesOfDay < e;
  }
  // Wraps midnight: [s, 1440) ∪ [0, e).
  return minutesOfDay >= s || minutesOfDay < e;
}

/// Format minutes-of-day as Portuguese "HH:MM".
String formatMinutesOfDayPT(int minutesOfDay) {
  final h = (minutesOfDay ~/ 60).toString().padLeft(2, '0');
  final m = (minutesOfDay % 60).toString().padLeft(2, '0');
  return '$h:$m';
}

/// Translate a weekday int (1=Mon..7=Sun) to Portuguese short label.
String weekdayShortPt(int weekday) {
  const labels = [
    'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom',
  ];
  return labels[weekday - 1];
}

/// Helper that returns the user-facing name of today's Mass if the
/// schedule has one for the given date, formatted as "HH:MM".
String? massLabelForDate(DateTime date, LiturgyPrefs prefs) {
  for (final m in prefs.massSchedules) {
    if (m.weekday == date.weekday) {
      return '${formatMinutesOfDayPT(m.hour * 60 + m.minute)} (${m.label})';
    }
  }
  return null;
}
