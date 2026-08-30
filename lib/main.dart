import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'services/firebase_service.dart';
import 'features/habits/presentation/home_screen.dart';
import 'features/calendar/presentation/calendar_screen.dart';
import 'features/readings/presentation/readings_screen.dart';
import 'features/profile/presentation/profile_screen.dart';
// NFP temporarily retired (2026-07-14). The screen still exists at
// lib/features/nfp/presentation/nfp_screen.dart and can be re-added
// to navigation in one commit when the feature comes back.
// import 'features/nfp/presentation/nfp_screen.dart';
import 'features/saint/presentation/saint_screen.dart';
import 'features/lectio_divina/presentation/lectio_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/habits/presentation/habit_providers.dart';
import 'features/profile/presentation/notifications_screen.dart';
import 'services/liturgy_scheduler.dart';
import 'services/notification_service.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'package:window_manager/window_manager.dart';

// Auth state provider - anonymous access, no login required
final authStateProvider = StateProvider<bool>((ref) => false);
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider);
});

/// Desktop-only window setup. On mobile (Android, iOS) this is a
/// no-op because [WindowManager] isn't initialized.
Future<void> _configureDesktopWindow() async {
  try {
    await WindowManager.instance.ensureInitialized();
    // Phone-like phone-only layouts need ~360px; the bottom NavigationBar
    // starts wrapping below ~280px. 400×600 keeps everything legible
    // without blocking a side-by-side split on a laptop.
    await WindowManager.instance
        .setMinimumSize(const Size(400, 600));
    // 1024×768 is the GTK default the Flutter template ships with and
    // is a sensible starting point — the NavigationRail kicks in at
    // 600px so it shows immediately on most desktop screens.
    await WindowManager.instance.setSize(const Size(1024, 768));
    await WindowManager.instance.setTitle('Hábitos');
  } catch (_) {
    // Phone / unsupported platform — ignore silently.
  }
}

final isLoadingProvider = StateProvider<bool>((ref) => true);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Desktop window setup — only meaningful on Linux / Windows / macOS;
  // phone platforms ignore it. Must run before the engine paints the
  // first frame so the user never sees an incorrectly-sized window.
  await _configureDesktopWindow();

  // Initialize Firebase
  await FirebaseService.initialize();

  final prefs = await SharedPreferences.getInstance();

  // flutter_local_notifications doesn't support the web platform.
  // Skip the entire notification stack on web so the app doesn't
  // throw at startup. The Web tab in the UI is still functional —
  // it just renders without ever calling into the notification
  // plugin (which would otherwise throw PlatformException).
  if (!kIsWeb) {
    final notificationService = NotificationService();
    await notificationService.initialize();

    // Schedule today's liturgy batch on startup using the loaded prefs.
    // The notificationPreferencesProvider isn't available outside
    // ProviderScope, so we read SharedPreferences directly for the
    // initial schedule; subsequent changes are picked up by the
    // ref.listen in CatholicHabitsApp.
    try {
      final litJson = prefs.getString('notification_liturgy_prefs');
      final liturgy = litJson != null
          ? NotificationPreferences.liturgyFromJson(
              jsonDecode(litJson) as Map<String, dynamic>)
              .liturgy
          : const LiturgyPrefs();
      await notificationService.scheduleLiturgyForDay(
        day: DateTime.now(),
        prefs: liturgy,
      );
    } catch (_) {
      // Best-effort: schedule with defaults if the persisted JSON is
      // malformed on first run after upgrade.
      await notificationService.scheduleLiturgyForDay(
        day: DateTime.now(),
        prefs: const LiturgyPrefs(),
      );
    }
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const CatholicHabitsApp(),
    ),
  );
}

class CatholicHabitsApp extends ConsumerWidget {
  const CatholicHabitsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    // Whenever notification preferences change, rebuild today's liturgy
    // schedule. Idempotent — NotificationService cancels the previous
    // batch first. Skipped on web where flutter_local_notifications is
    // unsupported (see main()).
    if (!kIsWeb) {
      ref.listen<NotificationPreferences>(
        notificationPreferencesProvider,
        (prev, next) {
          if (!next.notificationsEnabled) return;
          // No need to await — the OS schedules asynchronously.
          NotificationService().scheduleLiturgyForDay(
            day: DateTime.now(),
            prefs: next.liturgy,
          );
        },
      );
    }

    return MaterialApp(
      title: 'Hábitos',
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', ''), // Portuguese
      ],
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: authState ? const MainNavigation() : const WelcomeScreen(),
    );
  }
}

// Welcome Screen
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.self_improvement,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                l10n.welcomeHeadline,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.welcomeTagline,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 48),
              FilledButton.icon(
                onPressed: () {
                  ref.read(authStateProvider.notifier).state = true;
                },
                icon: const Icon(Icons.arrow_forward),
                label: Text(l10n.welcomeGetStarted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Loading Screen
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    CalendarScreen(),
    ReadingsScreen(),
    ProfileScreen(),
    SaintScreen(),
    LectioScreen(),
  ];

  /// Width threshold for switching from bottom NavigationBar to a
  /// side NavigationRail. 600px is the Material 3 "medium" breakpoint
  /// and works for both tablets in portrait and the desktop / web
  /// targets.
  static const double _wideBreakpoint = 600;

  List<_NavSpec> _specs(BuildContext context) => [
        _NavSpec(
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
          label: AppLocalizations.of(context)!.homeTab,
        ),
        _NavSpec(
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month,
          label: AppLocalizations.of(context)!.calendarTab,
        ),
        _NavSpec(
          icon: Icons.book_outlined,
          selectedIcon: Icons.book,
          label: AppLocalizations.of(context)!.readingsTab,
        ),
        _NavSpec(
          icon: Icons.person_outlined,
          selectedIcon: Icons.person,
          label: AppLocalizations.of(context)!.profileTab,
        ),
        _NavSpec(
          icon: Icons.church_outlined,
          selectedIcon: Icons.church,
          label: AppLocalizations.of(context)!.saintTab,
        ),
        _NavSpec(
          icon: Icons.auto_stories_outlined,
          selectedIcon: Icons.auto_stories,
          label: AppLocalizations.of(context)!.lectioTab,
        ),
      ];

  void _goTo(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final specs = _specs(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _wideBreakpoint;
        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _goTo,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final s in specs)
                      NavigationRailDestination(
                        icon: Icon(s.icon),
                        selectedIcon: Icon(s.selectedIcon),
                        label: Text(s.label),
                      ),
                  ],
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(child: _screens[_selectedIndex]),
              ],
            ),
          );
        }
        return Scaffold(
          body: _screens[_selectedIndex],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _goTo,
            destinations: [
              for (final s in specs)
                NavigationDestination(
                  icon: Icon(s.icon),
                  selectedIcon: Icon(s.selectedIcon),
                  label: s.label,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _NavSpec {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  const _NavSpec({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}
