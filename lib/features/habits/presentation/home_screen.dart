import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/habit.dart';
import '../../readings/domain/saint.dart';
import '../../readings/data/saint_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'habit_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Saint? _saintOfDay;
  bool _isLoadingSaint = true;
  String? _saintError;

  @override
  void initState() {
    super.initState();
    _loadSaintOfDay();
  }

  Future<void> _loadSaintOfDay() async {
    setState(() {
      _isLoadingSaint = true;
      _saintError = null;
    });
    
    try {
      final saint = await SaintService.getSaintOfDay();
      if (mounted) {
        setState(() {
          _saintOfDay = saint;
          _isLoadingSaint = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _saintError = e.toString();
          _isLoadingSaint = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final today = DateTime.now();
    final season = _getLiturgicalSeason(today);
    final habits = ref.watch(habitsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.habitsTitle),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Liturgical Season Card
            _LiturgicalCard(
              seasonLabel: _seasonLabel(context, season),
              color: _getLiturgicalColor(season),
              colorLabel: _colorLabel(context, season),
            ),
            const SizedBox(height: 16),

            // Saint of the Day
            if (_saintError != null)
              _ErrorCard(
                title: l10n.homeSaintOfDay,
                message: l10n.homeSaintLoadError,
                onRetry: _loadSaintOfDay,
              )
            else if (_isLoadingSaint)
              _LoadingCard(title: l10n.homeSaintOfDay)
            else if (_saintOfDay != null)
              _SaintCard(saint: _saintOfDay!)
            else
              _ErrorCard(
                title: l10n.homeSaintOfDay,
                message: l10n.homeSaintNoData,
                onRetry: null,
              ),
            const SizedBox(height: 16),

            // Today's Habits
            Text(
              l10n.homeHabitsToday,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            ...habits.map((habit) => _HabitTile(habit: habit)),
          ],
        ),
      ),
    );
  }

  /// Returns a stable identifier ('advent' / 'lent' / 'ordinary') for
  /// the liturgical season in effect on [date]. Display strings come
  /// from ARB via [_seasonLabel]; colors come from [_getLiturgicalColor].
  LiturgicalSeason _getLiturgicalSeason(DateTime date) {
    final month = date.month;
    if (month == 12 || month <= 2) return LiturgicalSeason.advent;
    if (month >= 3 && month <= 5) return LiturgicalSeason.lent;
    return LiturgicalSeason.ordinary;
  }

  String _seasonLabel(BuildContext context, LiturgicalSeason s) {
    final l10n = AppLocalizations.of(context)!;
    return switch (s) {
      LiturgicalSeason.advent => l10n.seasonAdvent,
      LiturgicalSeason.lent => l10n.seasonLent,
      LiturgicalSeason.ordinary => l10n.seasonOrdinary,
    };
  }

  String _colorLabel(BuildContext context, LiturgicalSeason s) {
    final l10n = AppLocalizations.of(context)!;
    return switch (s) {
      LiturgicalSeason.advent => l10n.seasonAdventColor,
      LiturgicalSeason.lent => l10n.seasonLentColor,
      LiturgicalSeason.ordinary => l10n.seasonOrdinaryColor,
    };
  }

  // Liturgical colors based on season
  Color _getLiturgicalColor(LiturgicalSeason season) {
    return switch (season) {
      LiturgicalSeason.advent => const Color(0xFF6B4E71), // Violet/Purple
      LiturgicalSeason.lent => const Color(0xFF8B4513), // Brown/Purple
      LiturgicalSeason.ordinary => const Color(0xFF228B22), // Green
    };
  }
}

enum LiturgicalSeason { advent, lent, ordinary }

class _LiturgicalCard extends StatelessWidget {
  final String seasonLabel;
  final Color color;
  final String colorLabel;

  const _LiturgicalCard({
    required this.seasonLabel,
    required this.color,
    required this.colorLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.church, size: 24, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  seasonLabel,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Row(
                  children: [
                    Text(
                      AppLocalizations.of(context)!.homeLiturgicalTime,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        colorLabel,
                        style: const TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SaintCard extends StatelessWidget {
  final Saint saint;

  const _SaintCard({required this.saint});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.person),
                const SizedBox(width: 8),
                Text(
                  l10n.homeSaintOfDay,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              saint.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              l10n.homeSaintFeast(saint.feastDay),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(saint.bio),
            const SizedBox(height: 8),
            Text(
              '"${saint.quote}"',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  final String title;

  const _LoadingCard({required this.title});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const _ErrorCard({
    required this.title,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.error_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(AppLocalizations.of(context)!.homeRetry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HabitTile extends ConsumerWidget {
  final Habit habit;

  const _HabitTile({required this.habit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = DateTime.now();
    final isCompleted = habit.completedDates.any((d) => 
      d.year == today.year && d.month == today.month && d.day == today.day);
    final streak = habit.currentStreak;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Semantics(
          // The Checkbox by itself announces as just "checkbox" with no
          // context. Wrap so screen readers read the habit name + state.
          label: '${habit.name}, ${isCompleted ? "concluído" : "por concluir"}',
          child: Checkbox(
            value: isCompleted,
            onChanged: (value) {
              ref.read(habitsProvider.notifier).toggleHabitCompletion(habit.id, today);
            },
          ),
        ),
        title: Text(
          habit.name,
          style: TextStyle(
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            color: isCompleted ? Colors.grey : null,
          ),
        ),
        subtitle: Row(
          children: [
            Icon(
              Icons.access_time,
              size: 14,
              color: Colors.grey[600],
            ),
            const SizedBox(width: 4),
            Text(
              habit.defaultTime,
              style: TextStyle(color: Colors.grey[600]),
            ),
            if (streak > 0) ...[
              const SizedBox(width: 12),
              Semantics(
                // Streak badge — announce the streak count instead of
                // just the small visual decoration.
                label: 'Sequência de $streak dia${streak > 1 ? "s" : ""}',
                child: ExcludeSemantics(
                  // The badge's inner Row contains redundant text/icons
                  // — exclude them so TalkBack only hears the wrapper.
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.local_fire_department, size: 14, color: Colors.orange[700]),
                        const SizedBox(width: 2),
                        Text(
                          AppLocalizations.of(context)!.homeStreakDays(streak),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange[700],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.notifications_outlined),
          tooltip: 'Configurar lembrete para ${habit.name}',
          onPressed: () {
            _showReminderDialog(context, ref);
          },
        ),
      ),
    );
  }

  void _showReminderDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.homeReminderTitle(habit.name)),
        content: Text(l10n.homeReminderBody(habit.defaultTime)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.homeReminderCancel),
          ),
          TextButton(
            onPressed: () {
              // TODO: Implement notification scheduling
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.homeReminderConfigured(habit.defaultTime))),
              );
            },
            child: Text(l10n.homeReminderSet),
          ),
        ],
      ),
    );
  }
}
