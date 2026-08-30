import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:habitos/l10n/app_localizations.dart';
import 'package:habitos/services/liturgy_scheduler.dart';

// Notification preferences provider
final notificationPreferencesProvider =
    StateNotifierProvider<NotificationPreferencesNotifier,
        NotificationPreferences>((ref) {
  return NotificationPreferencesNotifier();
});

/// Aggregated notification settings: legacy daily/habit/NFP + new
/// liturgical block.
class NotificationPreferences {
  final bool notificationsEnabled;
  final bool dailyReminderEnabled;
  final int dailyReminderHour;
  final int dailyReminderMinute;
  final bool habitRemindersEnabled;
  final bool nfpRemindersEnabled;

  /// Liturgical block: stored as a separate JSON column under
  /// `notification_liturgy_prefs`.
  final LiturgyPrefs liturgy;

  const NotificationPreferences({
    this.notificationsEnabled = true,
    this.dailyReminderEnabled = true,
    this.dailyReminderHour = 8,
    this.dailyReminderMinute = 0,
    this.habitRemindersEnabled = true,
    this.nfpRemindersEnabled = true,
    this.liturgy = const LiturgyPrefs(),
  });

  NotificationPreferences copyWith({
    bool? notificationsEnabled,
    bool? dailyReminderEnabled,
    int? dailyReminderHour,
    int? dailyReminderMinute,
    bool? habitRemindersEnabled,
    bool? nfpRemindersEnabled,
    LiturgyPrefs? liturgy,
  }) {
    return NotificationPreferences(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      dailyReminderHour: dailyReminderHour ?? this.dailyReminderHour,
      dailyReminderMinute: dailyReminderMinute ?? this.dailyReminderMinute,
      habitRemindersEnabled: habitRemindersEnabled ?? this.habitRemindersEnabled,
      nfpRemindersEnabled: nfpRemindersEnabled ?? this.nfpRemindersEnabled,
      liturgy: liturgy ?? this.liturgy,
    );
  }

  Map<String, dynamic> toJson() => {
        'notificationsEnabled': notificationsEnabled,
        'dailyReminderEnabled': dailyReminderEnabled,
        'dailyReminderHour': dailyReminderHour,
        'dailyReminderMinute': dailyReminderMinute,
        'habitRemindersEnabled': habitRemindersEnabled,
        'nfpRemindersEnabled': nfpRemindersEnabled,
      };

  Map<String, dynamic> liturgyToJson() => {
        'massTimeEnabled': liturgy.massTimeEnabled,
        'massSchedules':
            liturgy.massSchedules.map((m) => m.toJson()).toList(),
        'santoDoDiaEnabled': liturgy.santoDoDiaEnabled,
        'angelusEnabled': liturgy.angelusEnabled,
        'officeHoursEnabled': liturgy.officeHoursEnabled,
        'quietHoursStart': liturgy.quietHoursStart,
        'quietHoursEnd': liturgy.quietHoursEnd,
        'preRollMinutes': liturgy.preRollMinutes,
      };

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      dailyReminderEnabled: json['dailyReminderEnabled'] ?? true,
      dailyReminderHour: json['dailyReminderHour'] ?? 8,
      dailyReminderMinute: json['dailyReminderMinute'] ?? 0,
      habitRemindersEnabled: json['habitRemindersEnabled'] ?? true,
      nfpRemindersEnabled: json['nfpRemindersEnabled'] ?? true,
    );
  }

  factory NotificationPreferences.liturgyFromJson(Map<String, dynamic> json) {
    final massSchedulesRaw = (json['massSchedules'] as List?) ?? const [];
    return NotificationPreferences(
      liturgy: LiturgyPrefs(
        massTimeEnabled: json['massTimeEnabled'] ?? true,
        massSchedules: massSchedulesRaw
            .map((e) => MassScheduleEntry.fromJson(
                Map<String, dynamic>.from(e as Map)))
            .toList(),
        santoDoDiaEnabled: json['santoDoDiaEnabled'] ?? true,
        angelusEnabled: json['angelusEnabled'] ?? true,
        officeHoursEnabled: json['officeHoursEnabled'] ?? true,
        quietHoursStart: json['quietHoursStart'] ?? 22 * 60,
        quietHoursEnd: json['quietHoursEnd'] ?? 7 * 60,
        preRollMinutes: json['preRollMinutes'] ?? 10,
      ),
    );
  }
}

class NotificationPreferencesNotifier
    extends StateNotifier<NotificationPreferences> {
  NotificationPreferencesNotifier() : super(const NotificationPreferences()) {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    final legacy = prefs.getString('notification_preferences');
    if (legacy != null) {
      try {
        final json = jsonDecode(legacy) as Map<String, dynamic>;
        state = state.copyWith(
          notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
          dailyReminderEnabled: json['dailyReminderEnabled'] as bool? ?? true,
          dailyReminderHour: json['dailyReminderHour'] as int? ?? 8,
          dailyReminderMinute: json['dailyReminderMinute'] as int? ?? 0,
          habitRemindersEnabled: json['habitRemindersEnabled'] as bool? ?? true,
          nfpRemindersEnabled: json['nfpRemindersEnabled'] as bool? ?? true,
        );
      } catch (_) {
        // Fall back to defaults if the legacy entry is unparseable.
      }
    }

    final litRaw = prefs.getString('notification_liturgy_prefs');
    if (litRaw != null) {
      try {
        final json = jsonDecode(litRaw) as Map<String, dynamic>;
        state = state.copyWith(
          liturgy: NotificationPreferences.liturgyFromJson(json).liturgy,
        );
      } catch (_) {
        // Defaults used.
      }
    }
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'notification_preferences', jsonEncode(state.toJson()));
    await prefs.setString(
        'notification_liturgy_prefs', jsonEncode(state.liturgyToJson()));
  }

  void setNotificationsEnabled(bool value) {
    state = state.copyWith(notificationsEnabled: value);
    _savePreferences();
  }

  void setDailyReminderEnabled(bool value) {
    state = state.copyWith(dailyReminderEnabled: value);
    _savePreferences();
  }

  void setDailyReminderTime(int hour, int minute) {
    state = state.copyWith(dailyReminderHour: hour, dailyReminderMinute: minute);
    _savePreferences();
  }

  void setHabitRemindersEnabled(bool value) {
    state = state.copyWith(habitRemindersEnabled: value);
    _savePreferences();
  }

  void setNfpRemindersEnabled(bool value) {
    state = state.copyWith(nfpRemindersEnabled: value);
    _savePreferences();
  }

  // ─── Liturgical setters ───────────────────────────────────────────

  void setMassTimeEnabled(bool v) {
    state = state.copyWith(liturgy: state.liturgy.copyWith(massTimeEnabled: v));
    _savePreferences();
  }

  void setSantoDoDiaEnabled(bool v) {
    state = state.copyWith(
        liturgy: state.liturgy.copyWith(santoDoDiaEnabled: v));
    _savePreferences();
  }

  void setAngelusEnabled(bool v) {
    state = state.copyWith(liturgy: state.liturgy.copyWith(angelusEnabled: v));
    _savePreferences();
  }

  void setOfficeHoursEnabled(bool v) {
    state = state.copyWith(
        liturgy: state.liturgy.copyWith(officeHoursEnabled: v));
    _savePreferences();
  }

  void setLiturgyMassSchedules(List<MassScheduleEntry> entries) {
    state = state.copyWith(
        liturgy: state.liturgy.copyWith(massSchedules: entries));
    _savePreferences();
  }

  void setLiturgyQuietHours({required int startMinutes, required int endMinutes}) {
    state = state.copyWith(
        liturgy: state.liturgy.copyWith(
            quietHoursStart: startMinutes, quietHoursEnd: endMinutes));
    _savePreferences();
  }
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(notificationPreferencesProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          // Master toggle
          SwitchListTile(
            title: Text(l10n.notificationsEnabled),
            subtitle: Text(l10n.notificationsEnabledDesc),
            value: prefs.notificationsEnabled,
            onChanged: (value) {
              ref
                  .read(notificationPreferencesProvider.notifier)
                  .setNotificationsEnabled(value);
            },
          ),
          const Divider(),

          // Daily reminder section
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              l10n.notificationsDailyReminder,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ),
          SwitchListTile(
            title: Text(l10n.notificationsDailyReminderEnabled),
            subtitle: Text(l10n.notificationsDailyReminderDesc),
            value: prefs.dailyReminderEnabled,
            onChanged: prefs.notificationsEnabled
                ? (value) {
                    ref
                        .read(notificationPreferencesProvider.notifier)
                        .setDailyReminderEnabled(value);
                  }
                : null,
          ),
          ListTile(
            title: Text(l10n.notificationsDailyReminderTime),
            subtitle: Text(_formatTime(
                context, prefs.dailyReminderHour, prefs.dailyReminderMinute)),
            trailing: const Icon(Icons.chevron_right),
            enabled: prefs.notificationsEnabled && prefs.dailyReminderEnabled,
            onTap: prefs.notificationsEnabled && prefs.dailyReminderEnabled
                ? () => _showTimePicker(context, ref, prefs)
                : null,
          ),
          const Divider(),

          // Notification types section (legacy)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              l10n.notificationsTypes,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ),
          SwitchListTile(
            title: Text(l10n.notificationsHabitReminders),
            subtitle: Text(l10n.notificationsHabitRemindersDesc),
            value: prefs.habitRemindersEnabled,
            onChanged: prefs.notificationsEnabled
                ? (value) {
                    ref
                        .read(notificationPreferencesProvider.notifier)
                        .setHabitRemindersEnabled(value);
                  }
                : null,
          ),
          SwitchListTile(
            title: Text(l10n.notificationsNfpReminders),
            subtitle: Text(l10n.notificationsNfpRemindersDesc),
            value: prefs.nfpRemindersEnabled,
            onChanged: prefs.notificationsEnabled
                ? (value) {
                    ref
                        .read(notificationPreferencesProvider.notifier)
                        .setNfpRemindersEnabled(value);
                  }
                : null,
          ),

          // ─── Liturgical notifications (PR4) ──────────────────────
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              l10n.notificationsLiturgy,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ),
          SwitchListTile(
            title: Text(l10n.notificationsMassTime),
            subtitle: Text(l10n.notificationsMassTimeDesc),
            value: prefs.liturgy.massTimeEnabled,
            onChanged: prefs.notificationsEnabled
                ? (v) => ref
                    .read(notificationPreferencesProvider.notifier)
                    .setMassTimeEnabled(v)
                : null,
          ),
          ListTile(
            title: Text(l10n.notificationsMassSchedule),
            subtitle: Text(
              prefs.liturgy.massSchedules.isEmpty
                  ? l10n.notificationsMassScheduleEmpty
                  : prefs.liturgy.massSchedules
                      .map((m) =>
                          '${weekdayShortPt(m.weekday)} ${m.hour.toString().padLeft(2, '0')}:${m.minute.toString().padLeft(2, '0')}')
                      .join(', '),
            ),
            trailing: const Icon(Icons.chevron_right),
            enabled:
                prefs.notificationsEnabled && prefs.liturgy.massTimeEnabled,
            onTap: prefs.notificationsEnabled && prefs.liturgy.massTimeEnabled
                ? () => _editMassSchedule(context, ref, prefs)
                : null,
          ),
          SwitchListTile(
            title: Text(l10n.notificationsSantoDoDia),
            subtitle: Text(l10n.notificationsSantoDoDiaDesc),
            value: prefs.liturgy.santoDoDiaEnabled,
            onChanged: prefs.notificationsEnabled
                ? (v) => ref
                    .read(notificationPreferencesProvider.notifier)
                    .setSantoDoDiaEnabled(v)
                : null,
          ),
          SwitchListTile(
            title: Text(l10n.notificationsAngelus),
            subtitle: Text(l10n.notificationsAngelusDesc),
            value: prefs.liturgy.angelusEnabled,
            onChanged: prefs.notificationsEnabled
                ? (v) => ref
                    .read(notificationPreferencesProvider.notifier)
                    .setAngelusEnabled(v)
                : null,
          ),
          SwitchListTile(
            title: Text(l10n.notificationsOfficeHours),
            subtitle: Text(l10n.notificationsOfficeHoursDesc),
            value: prefs.liturgy.officeHoursEnabled,
            onChanged: prefs.notificationsEnabled
                ? (v) => ref
                    .read(notificationPreferencesProvider.notifier)
                    .setOfficeHoursEnabled(v)
                : null,
          ),
          ListTile(
            title: Text(l10n.notificationsQuietHours),
            subtitle: Text(
              prefs.liturgy.quietHoursStart == prefs.liturgy.quietHoursEnd
                  ? l10n.notificationsQuietHoursDisabled
                  : l10n.notificationsQuietHoursActive(
                      formatMinutesOfDayPT(prefs.liturgy.quietHoursStart),
                      formatMinutesOfDayPT(prefs.liturgy.quietHoursEnd),
                    ),
            ),
            trailing: const Icon(Icons.chevron_right),
            enabled: prefs.notificationsEnabled,
            onTap: prefs.notificationsEnabled
                ? () => _showQuietHoursPicker(context, ref, prefs)
                : null,
          ),

          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              l10n.notificationsInfoNote,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(BuildContext context, int hour, int minute) {
    if (MediaQuery.of(context).alwaysUse24HourFormat) {
      return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    }
    final period = hour >= 12 ? 'PM' : 'AM';
    final h = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$h:${minute.toString().padLeft(2, '0')} $period';
  }

  Future<void> _showTimePicker(
    BuildContext context,
    WidgetRef ref,
    NotificationPreferences prefs,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: prefs.dailyReminderHour,
        minute: prefs.dailyReminderMinute,
      ),
    );
    if (picked != null) {
      ref
          .read(notificationPreferencesProvider.notifier)
          .setDailyReminderTime(picked.hour, picked.minute);
    }
  }

  Future<void> _showQuietHoursPicker(
    BuildContext context,
    WidgetRef ref,
    NotificationPreferences prefs,
  ) async {
    final start = TimeOfDay(
      hour: prefs.liturgy.quietHoursStart ~/ 60,
      minute: prefs.liturgy.quietHoursStart % 60,
    );
    final end = TimeOfDay(
      hour: prefs.liturgy.quietHoursEnd ~/ 60,
      minute: prefs.liturgy.quietHoursEnd % 60,
    );

    final pickedStart = await showTimePicker(
      context: context,
      initialTime: start,
      helpText: 'Início do silêncio',
    );
    if (pickedStart == null || !context.mounted) return;
    final pickedEnd = await showTimePicker(
      context: context,
      initialTime: end,
      helpText: 'Fim do silêncio',
    );
    if (pickedEnd == null) return;
    ref
        .read(notificationPreferencesProvider.notifier)
        .setLiturgyQuietHours(
          startMinutes: pickedStart.hour * 60 + pickedStart.minute,
          endMinutes: pickedEnd.hour * 60 + pickedEnd.minute,
        );
  }

  Future<void> _editMassSchedule(
    BuildContext context,
    WidgetRef ref,
    NotificationPreferences prefs,
  ) async {
    final updated = await Navigator.of(context).push<List<MassScheduleEntry>>(
      MaterialPageRoute(
        builder: (_) => MassScheduleEditor(
          initial: prefs.liturgy.massSchedules,
        ),
      ),
    );
    if (updated != null) {
      ref
          .read(notificationPreferencesProvider.notifier)
          .setLiturgyMassSchedules(updated);
    }
  }
}

/// Modal screen that lets the user add / edit / remove Mass schedule
/// entries. Each entry pairs a weekday with a single time-of-day and a
/// human label (e.g. "Missa da manhã", "Vigília do Sábado").
class MassScheduleEditor extends StatefulWidget {
  final List<MassScheduleEntry> initial;
  const MassScheduleEditor({super.key, required this.initial});

  @override
  State<MassScheduleEditor> createState() => _MassScheduleEditorState();
}

class _MassScheduleEditorState extends State<MassScheduleEditor> {
  late List<MassScheduleEntry> _entries;

  @override
  void initState() {
    super.initState();
    _entries = List.of(widget.initial);
  }

  void _add() {
    setState(() {
      _entries.add(MassScheduleEntry(
          weekday: 1,
          hour: 8,
          minute: 0,
          label: AppLocalizations.of(context)!.notificationsDefaultMassLabel));
    });
  }

  void _removeAt(int index) {
    setState(() {
      _entries.removeAt(index);
    });
  }

  Future<void> _editAt(int index) async {
    final updated = await _editEntryDialog(context, _entries[index]);
    if (updated != null) {
      setState(() {
        _entries[index] = updated;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsMassSchedule),
        actions: [
          IconButton(
            tooltip: l10n.notificationsDone,
            icon: const Icon(Icons.check),
            onPressed: () => Navigator.of(context).pop(_entries),
          ),
        ],
      ),
      body: ListView(
        children: [
          if (_entries.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 32, 16, 32),
              child: Text(
                '${l10n.notificationsMassScheduleEmptyTitle}\n\n'
                '${l10n.notificationsMassScheduleEmptyHint}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          for (var i = 0; i < _entries.length; i++)
            ListTile(
              leading: CircleAvatar(
                child: Text(weekdayShortPt(_entries[i].weekday)),
              ),
              title: Text(_entries[i].label),
              subtitle: Text(
                  '${_entries[i].hour.toString().padLeft(2, '0')}:${_entries[i].minute.toString().padLeft(2, '0')}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _removeAt(i),
              ),
              onTap: () => _editAt(i),
            ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              icon: const Icon(Icons.add),
              label: Text(l10n.notificationsAddSchedule),
              onPressed: _add,
            ),
          ),
        ],
      ),
    );
  }
}

/// Returns the edited entry, or null if the user cancelled.
Future<MassScheduleEntry?> _editEntryDialog(
  BuildContext context,
  MassScheduleEntry init,
) async {
  final l10n = AppLocalizations.of(context)!;
  var weekday = init.weekday;
  var time = TimeOfDay(hour: init.hour, minute: init.minute);
  var labelCtrl = TextEditingController(text: init.label);

  return showDialog<MassScheduleEntry>(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(builder: (ctx, setState) {
        Future<void> pickTime() async {
          final picked =
              await showTimePicker(context: ctx, initialTime: time);
          if (picked != null) setState(() => time = picked);
        }

        return AlertDialog(
          title: Text(l10n.notificationsEditMassSchedule),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: weekday,
                  decoration: InputDecoration(
                      labelText: l10n.notificationsDayOfWeek),
                  items: [1, 2, 3, 4, 5, 6, 7]
                      .map((d) => DropdownMenuItem(
                            value: d,
                            child: Text(weekdayShortPt(d)),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => weekday = v ?? weekday),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.notificationsTime),
                  subtitle: Text(
                      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}'),
                  trailing: const Icon(Icons.access_time),
                  onTap: pickTime,
                ),
                TextField(
                  controller: labelCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.notificationsLabel,
                    helperText: l10n.notificationsLabelHelper,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                final entry = MassScheduleEntry(
                  weekday: weekday,
                  hour: time.hour,
                  minute: time.minute,
                  label: labelCtrl.text.trim().isEmpty
                      ? l10n.notificationsDefaultMassLabel
                      : labelCtrl.text.trim(),
                );
                Navigator.of(ctx).pop(entry);
              },
              child: Text(l10n.save),
            ),
          ],
        );
      });
    },
  );
}
