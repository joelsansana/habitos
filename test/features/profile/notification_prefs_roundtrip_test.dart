// Round-trip / smoke tests for NotificationPreferences — verifies that
// liturgical prefs added in PR4 survive a write → load cycle.
//
// (NotificationService.scheduleLiturgyForDay side-effects against the OS
// notification plugin and needs an integration test on real hardware,
// which is out of scope here — the pure-Dart computation lives in
// liturgy_scheduler_test.dart.)

import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/features/profile/presentation/notifications_screen.dart';
import 'package:habitos/services/liturgy_scheduler.dart';

void main() {
  group('NotificationPreferences JSON round-trip', () {
    test('legacy prefs survive jsonEncode/jsonDecode', () {
      const orig = NotificationPreferences(
        notificationsEnabled: false,
        dailyReminderEnabled: true,
        dailyReminderHour: 21,
        dailyReminderMinute: 30,
        habitRemindersEnabled: false,
        nfpRemindersEnabled: true,
      );
      final j = orig.toJson();
      final loaded = NotificationPreferences.fromJson(j);
      expect(loaded.notificationsEnabled, orig.notificationsEnabled);
      expect(loaded.dailyReminderHour, 21);
      expect(loaded.dailyReminderMinute, 30);
      // Liturgical block defaults to LiturgyPrefs() with all-on.
      expect(loaded.liturgy.massTimeEnabled, isTrue);
      expect(loaded.liturgy.angelusEnabled, isTrue);
    });

    test('liturgical prefs survive jsonEncode/jsonDecode', () {
      const entries = [
        MassScheduleEntry(
            weekday: 1, hour: 8, minute: 0, label: 'Missa da manhã'),
        MassScheduleEntry(
            weekday: 7, hour: 10, minute: 30, label: 'Missa dominical'),
      ];
      const orig = NotificationPreferences(
        liturgy: LiturgyPrefs(
          massTimeEnabled: false,
          massSchedules: entries,
          santoDoDiaEnabled: true,
          angelusEnabled: false,
          officeHoursEnabled: true,
          quietHoursStart: 23 * 60,
          quietHoursEnd: 6 * 60,
          preRollMinutes: 5,
        ),
      );
      final j = orig.liturgyToJson();
      final loaded = NotificationPreferences.liturgyFromJson(j);
      expect(loaded.liturgy.massTimeEnabled, false);
      expect(loaded.liturgy.massSchedules, hasLength(2));
      expect(loaded.liturgy.massSchedules.first.label, 'Missa da manhã');
      expect(loaded.liturgy.massSchedules.last.weekday, 7);
      expect(loaded.liturgy.quietHoursStart, 23 * 60);
      expect(loaded.liturgy.quietHoursEnd, 6 * 60);
      expect(loaded.liturgy.preRollMinutes, 5);
    });

    test('defaults are sensible (every trigger ON, quiet 22–07)', () {
      const p = NotificationPreferences();
      expect(p.liturgy.massTimeEnabled, isTrue);
      expect(p.liturgy.santoDoDiaEnabled, isTrue);
      expect(p.liturgy.angelusEnabled, isTrue);
      expect(p.liturgy.officeHoursEnabled, isTrue);
      expect(p.liturgy.quietHoursStart, 22 * 60);
      expect(p.liturgy.quietHoursEnd, 7 * 60);
      expect(p.liturgy.preRollMinutes, 10);
      expect(p.liturgy.massSchedules, isEmpty);
    });

    test('copyWith merges liturgy without losing legacy fields', () {
      const orig = NotificationPreferences(
        notificationsEnabled: false,
        dailyReminderHour: 18,
      );
      final c = orig.copyWith(
        liturgy: const LiturgyPrefs(massTimeEnabled: false),
      );
      expect(c.notificationsEnabled, false);
      expect(c.dailyReminderHour, 18);
      expect(c.liturgy.massTimeEnabled, false);
      // Untouched liturgy fields keep defaults.
      expect(c.liturgy.angelusEnabled, isTrue);
    });
  });
}
