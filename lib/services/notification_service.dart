import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

import 'liturgy_scheduler.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal() : _notifications = FlutterLocalNotificationsPlugin();

  /// Test-only constructor — accepts an injected plugin so unit
  /// tests can verify ID-allocation and cancel/re-schedule semantics
  /// without touching the platform channel.
  @visibleForTesting
  NotificationService.forTesting(FlutterLocalNotificationsPlugin plugin)
      : _notifications = plugin;

  final FlutterLocalNotificationsPlugin _notifications;

  bool _initialized = false;

  /// Initialize notification service
  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone
    tz_data.initializeTimeZones();

    // Android initialization settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS/macOS initialization settings
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions (iOS/macOS)
    await _requestIOSPermissions();

    _initialized = true;
  }

  /// Request iOS permissions
  Future<void> _requestIOSPermissions() async {
    await _notifications
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - navigate to relevant screen
    final payload = response.payload;
    if (payload != null) {
      debugPrint('Notification tapped with payload: $payload');
      // Navigation would be handled here based on payload
    }
  }

  /// Schedule a daily reminder notification
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required String title,
    required String body,
    String? payload,
  }) async {
    await _cancelDailyReminder();

    const androidDetails = AndroidNotificationDetails(
      'habitos_daily_reminder',
      'Daily Reminder',
      channelDescription: 'Daily habit reminder notifications',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: iosDetails,
    );

    final scheduledTime = _nextInstanceOfTime(hour, minute);

    await _notifications.zonedSchedule(
      0, // ID for daily reminder
      title,
      body,
      scheduledTime,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    debugPrint('Daily reminder scheduled for $hour:$minute');
  }

  /// Cancel daily reminder
  Future<void> _cancelDailyReminder() async {
    await _notifications.cancel(0);
  }

  /// Calculate next instance of specified time
  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  /// Schedule habit reminder (at specific time for a habit)
  Future<void> scheduleHabitReminder({
    required int id,
    required int hour,
    required int minute,
    required String habitName,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'habitos_habit_reminder',
      'Habit Reminders',
      channelDescription: 'Reminders for specific habits',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: iosDetails,
    );

    final scheduledTime = _nextInstanceOfTime(hour, minute);

    await _notifications.zonedSchedule(
      id,
      'Lembrete de Hábito',
      'Não se esqueça: $habitName',
      scheduledTime,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'habit_$id',
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancel habit reminder
  Future<void> cancelHabitReminder(int id) async {
    await _notifications.cancel(id);
  }

  /// Schedule NFP reminder
  Future<void> scheduleNFPReminder({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    await _cancelNFPReminder();

    const androidDetails = AndroidNotificationDetails(
      'habitos_nfp_reminder',
      'NFP Reminders',
      channelDescription: 'Reminders for fertility awareness tracking',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: iosDetails,
    );

    final scheduledTime = _nextInstanceOfTime(hour, minute);

    await _notifications.zonedSchedule(
      9999, // Fixed ID for NFP reminder
      title,
      body,
      scheduledTime,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancel NFP reminder
  Future<void> _cancelNFPReminder() async {
    await _notifications.cancel(9999);
  }

  /// Cancel all notifications
  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }

  // ─── Liturgical notifications (PR4) ─────────────────────────────────
  //
  // We schedule a daily batch of pre + at notifications for Mass time,
  // Santo do Dia, Angelus, and Office hours based on a [LiturgyPrefs]
  // object. The schedule is rebuilt from scratch on each call: we cancel
  // the IDs in the lit_ range (100..1499) first, then schedule a fresh
  // batch for [day] (today, default).
  //
  // The optional [santoName] is the resolved Santo do Dia for [day]. If
  // null, a generic body is used.

  /// First ID in the liturgical block.
  static const int _litBlockStart = 100;

  /// Last ID in the liturgical block.
  static const int _litBlockEnd = 1499;

  /// Tracks the IDs currently scheduled by [scheduleLiturgyForDay] so we
  /// can cancel just the active slots instead of sweeping the entire
  /// 1,400-id block on every call. The previous implementation called
  /// [FlutterLocalNotificationsPlugin.cancel] for every ID in
  /// [_litBlockStart, _litBlockEnd] on every invocation — which is
  /// wasteful and slows down app start when preferences change.
  final Set<int> _scheduledLitIds = <int>{};

  /// Schedule the full liturgy batch for one day under [prefs].
  ///
  /// Cancels any previously-scheduled liturgy notifications (tracked in
  /// [_scheduledLitIds]) before scheduling the new batch. Safe to call
  /// multiple times — idempotent.
  Future<void> scheduleLiturgyForDay({
    required DateTime day,
    required LiturgyPrefs prefs,
    String? santoName,
  }) async {
    // Cancel only the IDs we previously scheduled — not the entire
    // 1,400-slot block.
    await _cancelScheduledLitIds();

    final slots = liturgySlotsForDate(
      date: day,
      prefs: prefs,
      todaySantoName: santoName,
    );

    const androidDetails = AndroidNotificationDetails(
      'habitos_liturgy',
      'Notificações Litúrgicas',
      channelDescription:
          'Lembretes para a Missa, Santo do Dia, Angelus e Ofício Divino',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: iosDetails,
    );

    final kindCounters = <String, int>{};
    final newIds = <int>{};

    for (final s in slots) {
      final idx = kindCounters[s.kind] = (kindCounters[s.kind] ?? 0) + 1;
      final id = litIdFor(s.kind, idx, s.isPre);
      final scheduledTime = _nextInstanceOfTime(s.hour, s.minute);

      await _notifications.zonedSchedule(
        id,
        s.title,
        s.body,
        scheduledTime,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'liturgy_${s.kind}_${s.isPre ? "pre" : "at"}',
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      newIds.add(id);
    }

    _scheduledLitIds
      ..clear()
      ..addAll(newIds);

    debugPrint('Liturgy batch scheduled: ${slots.length} slot(s) for ${day.toIso8601String().substring(0, 10)}');
  }

  /// Cancel every scheduled liturgical notification without scheduling
  /// anything new.
  Future<void> cancelAllLiturgy() async {
    await _cancelScheduledLitIds();
  }

  /// Cancel exactly the IDs we previously scheduled via
  /// [scheduleLiturgyForDay] and clear the tracking set. Falls back to
  /// sweeping the whole lit block if [_scheduledLitIds] is empty (e.g.
  /// on a fresh app start before any schedule call has been made) so
  /// we still reclaim any leftovers from a prior session.
  Future<void> _cancelScheduledLitIds() async {
    if (_scheduledLitIds.isEmpty) {
      // Defensive sweep on first call of a fresh session: previous
      // sessions may have left slots in the OS scheduler.
      for (var id = _litBlockStart; id <= _litBlockEnd; id++) {
        await _notifications.cancel(id);
      }
      return;
    }
    for (final id in _scheduledLitIds) {
      await _notifications.cancel(id);
    }
    _scheduledLitIds.clear();
  }

  /// Request POST_NOTIFICATIONS permission (Android 13+).
  ///
  /// Returns true when the user granted permission (or it was already
  /// granted), false when denied. On iOS / macOS this falls through to
  /// the existing iOS permission flow.
  Future<bool> requestRuntimePermission() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? true; // null treated as granted (older Android).
    }
    return true;
  }
}

/// Map a (kind, slot-index, isPre) tuple to a stable notification ID.
///
/// Layout (each kind reserves a 100-ID block, split into at-fire and
/// pre-fire halves):
///   100–149  mass at (slots 1..49)
///   200–249  santo at (slots 1..49)
///   300–349  angelus at (slots 1..49)
///   400–449  office at (slots 1..49)
///   150–199  mass pre  (at + 50 + idx)
///   250–299  santo pre
///   350–399  angelus pre
///   450–499  office pre
@visibleForTesting
int litIdFor(String kind, int slotIndex, bool isPre) {
  final kindBase = switch (kind) {
    'mass' => 100,
    'santo' => 200,
    'angelus' => 300,
    'office' => 400,
    _ => throw ArgumentError('Unknown liturgy kind: $kind'),
  };
  // Each kind gets 100 IDs (1..99), split 1..49 for at-fire and
  // 51..99 (via +50 offset) for pre-fire. Office hours alone emits
  // 10 slots (5 times × pre+at); mass can grow further. Anything
  // beyond 49 per stage is rejected so the layout stays sane.
  if (slotIndex < 1 || slotIndex > 49) {
    throw ArgumentError('Liturgy slot index out of range: $slotIndex');
  }
  return isPre ? kindBase + 50 + slotIndex : kindBase + slotIndex;
}
