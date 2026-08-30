import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:habitos/services/liturgy_scheduler.dart';
import 'package:habitos/services/notification_service.dart';

/// In-memory fake of [FlutterLocalNotificationsPlugin] for unit tests.
///
/// Implements the surface that NotificationService actually uses:
/// cancel(id), cancelAll(), zonedSchedule, initialize, initializeTimeZone.
/// Anything else will throw at runtime via noSuchMethod — a fail-fast
/// signal that production code started depending on something we
/// haven't covered.
class _FakePlugin implements FlutterLocalNotificationsPlugin {
  /// IDs that have been cancelled.
  final Set<int> cancelled = <int>{};

  /// IDs that have been scheduled (with their payload).
  final Map<int, String> scheduled = <int, String>{};

  /// Total number of cancel(id) calls (including duplicates).
  int cancelCalls = 0;

  bool cancelAllCalled = false;

  @override
  Future<void> cancel(int id, {String? tag}) async {
    cancelCalls++;
    cancelled.add(id);
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalled = true;
    cancelled.clear();
    scheduled.clear();
  }

  @override
  Future<void> zonedSchedule(
    int id,
    String? title,
    String? body,
    tz.TZDateTime scheduledDate,
    NotificationDetails notificationDetails, {
    required UILocalNotificationDateInterpretation
        uiLocalNotificationDateInterpretation,
    required AndroidScheduleMode androidScheduleMode,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    scheduled[id] = payload ?? '';
  }

  @override
  Future<bool?> initialize(
    InitializationSettings initializationSettings, {
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
        onDidReceiveBackgroundNotificationResponse,
  }) async {
    return true;
  }

  // initializeTimeZone is a static method on FlutterLocalNotificationsPlugin
  // (not on the instance) — not stubbed here; noSuchMethod will surface
  // any unexpected instance-level call.

  // The rest of the FlutterLocalNotificationsPlugin surface isn't
  // used by NotificationService. noSuchMethod keeps the analyzer
  // happy without committing to behaviour we haven't reasoned
  // about — and surfaces a clear error if production code starts
  // calling something new.
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(
          '_FakePlugin: ${invocation.memberName} not stubbed');
}

void main() {
  group('litIdFor (ID layout)', () {
    test('at-fire slots start at the kind base + slotIndex', () {
      // Layout is documented in the function header — these are the
      // concrete allocations that production code depends on.
      expect(litIdFor('mass', 1, false), 101);
      expect(litIdFor('santo', 1, false), 201);
      expect(litIdFor('angelus', 1, false), 301);
      expect(litIdFor('office', 1, false), 401);
    });

    test('pre-fire slots add 50 to the kind base', () {
      expect(litIdFor('mass', 1, true), 151);
      expect(litIdFor('santo', 1, true), 251);
      expect(litIdFor('angelus', 1, true), 351);
      expect(litIdFor('office', 1, true), 451);
    });

    test('different slot indices produce different IDs', () {
      expect(litIdFor('mass', 1, false), isNot(litIdFor('mass', 2, false)));
      expect(litIdFor('mass', 1, true), isNot(litIdFor('mass', 1, false)));
    });

    test('unknown kind throws ArgumentError', () {
      expect(() => litIdFor('unknown', 1, false), throwsArgumentError);
    });

    test('slot index out of [1..49] throws ArgumentError', () {
      expect(() => litIdFor('mass', 0, false), throwsArgumentError);
      expect(() => litIdFor('mass', 50, false), throwsArgumentError);
    });

    test('supports up to 49 slots per kind-stage (regression for office hours)',
        () {
      // Office hours alone generates 10 slots (Lauds, Tertia, Sexta,
      // Nona, Vésperas times pre+at). The previous [1..9] limit caused
      // ArgumentError at runtime. This test pins the new ceiling.
      for (var i = 1; i <= 49; i++) {
        expect(litIdFor('office', i, false), 400 + i);
        expect(litIdFor('office', i, true), 450 + i);
      }
    });
  });

  group('scheduleLiturgyForDay (with injected plugin)', () {
    late _FakePlugin plugin;
    late NotificationService service;

    setUp(() {
      tz_data.initializeTimeZones();
      plugin = _FakePlugin();
      service = NotificationService.forTesting(plugin);
    });

    test('first call schedules every liturgy slot', () async {
      // Default LiturgyPrefs with quiet hours disabled produces a
      // handful of slots; we don't pin the exact count, just that
      // more than zero slots are scheduled and the IDs are unique.
      await service.scheduleLiturgyForDay(
        day: DateTime(2026, 7, 15),
        prefs: const LiturgyPrefs().copyWith(
            quietHoursStart: 0, quietHoursEnd: 0),
      );
      expect(plugin.scheduled, isNotEmpty);
      expect(plugin.scheduled.keys.toSet().length, plugin.scheduled.length);
      // The defensive sweep happens on the first call (the empty
      // _scheduledLitIds path). The plugin must have seen cancels.
      expect(plugin.cancelCalls, greaterThan(0));
    });

    test('second call cancels only previously-scheduled IDs, not the '
        'whole 1,400-slot block (regression test for A2)', () async {
      // First schedule: populates _scheduledLitIds internally.
      await service.scheduleLiturgyForDay(
        day: DateTime(2026, 7, 15),
        prefs: const LiturgyPrefs().copyWith(
            quietHoursStart: 0, quietHoursEnd: 0),
      );
      final firstScheduledIds = plugin.scheduled.keys.toSet();
      final cancelsAfterFirst = plugin.cancelCalls;

      // Second schedule: should cancel only the IDs we already
      // scheduled — not sweep the full 100..1499 block.
      await service.scheduleLiturgyForDay(
        day: DateTime(2026, 7, 15),
        prefs: const LiturgyPrefs().copyWith(
            quietHoursStart: 0, quietHoursEnd: 0),
      );

      final cancelsForSecondCall = plugin.cancelCalls - cancelsAfterFirst;
      expect(cancelsForSecondCall, firstScheduledIds.length,
          reason: 'Expected one cancel per tracked ID, not a full sweep.');
      expect(cancelsForSecondCall, lessThan(200),
          reason: 'Confirms A2 fix: no 1,400-id loop on every reschedule.');
    });

    test('cancelAllLiturgy clears the tracked set without sweeping',
        () async {
      await service.scheduleLiturgyForDay(
        day: DateTime(2026, 7, 15),
        prefs: const LiturgyPrefs().copyWith(
            quietHoursStart: 0, quietHoursEnd: 0),
      );
      final scheduledBefore = plugin.scheduled.keys.toSet();
      final cancelsBefore = plugin.cancelCalls;

      await service.cancelAllLiturgy();

      // cancelAllLiturgy should cancel exactly the scheduled IDs and
      // nothing more.
      expect(plugin.cancelCalls - cancelsBefore, scheduledBefore.length);
      expect(plugin.scheduled, isEmpty);
    });
  });
}
