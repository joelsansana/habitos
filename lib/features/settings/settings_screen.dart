import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';

class NotificationSettings {
  bool morningPrayerReminder = true;
  bool eveningPrayerReminder = true;
  bool rosaryReminder = true;
  bool dailyReadingReminder = false;
  int morningReminderHour = 7;
  int morningReminderMinute = 0;
  int eveningReminderHour = 21;
  int eveningReminderMinute = 0;
}

final notificationSettingsProvider = 
    StateNotifierProvider<NotificationSettingsNotifier, NotificationSettings>((ref) {
  return NotificationSettingsNotifier();
});

class NotificationSettingsNotifier extends StateNotifier<NotificationSettings> {
  NotificationSettingsNotifier() : super(NotificationSettings());

  void toggleMorningReminder(bool value) {
    state.morningPrayerReminder = value;
    state = state;
  }

  void toggleEveningReminder(bool value) {
    state.eveningPrayerReminder = value;
    state = state;
  }

  void toggleRosaryReminder(bool value) {
    state.rosaryReminder = value;
    state = state;
  }

  void toggleDailyReadingReminder(bool value) {
    state.dailyReadingReminder = value;
    state = state;
  }

  void setMorningTime(TimeOfDay time) {
    state.morningReminderHour = time.hour;
    state.morningReminderMinute = time.minute;
    state = state;
  }

  void setEveningTime(TimeOfDay time) {
    state.eveningReminderHour = time.hour;
    state.eveningReminderMinute = time.minute;
    state = state;
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(notificationSettingsProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          // Notifications Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              l10n.settingsNotifications,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),

          // Morning Prayer Reminder
          SwitchListTile(
            title: Text(l10n.settingsMorningPrayer),
            subtitle: Text(
              settings.morningPrayerReminder
                  ? '${settings.morningReminderHour.toString().padLeft(2, '0')}:${settings.morningReminderMinute.toString().padLeft(2, '0')}'
                  : l10n.settingsDisabled
            ),
            value: settings.morningPrayerReminder,
            onChanged: (value) {
              ref.read(notificationSettingsProvider.notifier).toggleMorningReminder(value);
            },
          ),

          // Evening Prayer Reminder
          SwitchListTile(
            title: Text(l10n.settingsEveningPrayer),
            subtitle: Text(
              settings.eveningPrayerReminder
                  ? '${settings.eveningReminderHour.toString().padLeft(2, '0')}:${settings.eveningReminderMinute.toString().padLeft(2, '0')}'
                  : l10n.settingsDisabled
            ),
            value: settings.eveningPrayerReminder,
            onChanged: (value) {
              ref.read(notificationSettingsProvider.notifier).toggleEveningReminder(value);
            },
          ),

          // Rosary Reminder
          SwitchListTile(
            title: Text(l10n.settingsRosary),
            subtitle: const Text('20:00'),
            value: settings.rosaryReminder,
            onChanged: (value) {
              ref.read(notificationSettingsProvider.notifier).toggleRosaryReminder(value);
            },
          ),

          // Daily Reading Reminder
          SwitchListTile(
            title: Text(l10n.settingsDailyReadings),
            subtitle: const Text('08:00'),
            value: settings.dailyReadingReminder,
            onChanged: (value) {
              ref.read(notificationSettingsProvider.notifier).toggleDailyReadingReminder(value);
            },
          ),

          const Divider(),

          // Account Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              l10n.settingsAccount,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),

          ListTile(
            leading: const Icon(Icons.cloud_sync),
            title: Text(l10n.settingsSyncData),
            subtitle: Text(l10n.settingsSyncDataSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: Implement sync
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.settingsInDevelopment)),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.login),
            title: Text(l10n.settingsSignIn),
            subtitle: Text(l10n.settingsSignInSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: Implement login
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.settingsInDevelopment)),
              );
            },
          ),

          const Divider(),

          // About Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              l10n.settingsAbout,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),

          ListTile(
            leading: const Icon(Icons.info),
            title: Text(l10n.settingsVersion),
            subtitle: const Text('1.0.0'),
          ),
        ],
      ),
    );
  }
}
