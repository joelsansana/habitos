import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitos/main.dart';
import 'package:habitos/features/habits/presentation/habit_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Renders every primary screen at a phone-like portrait size and
/// saves the result as a PNG golden file. Run via:
///   flutter test test/screens/screenshot_test.dart --update-goldens
/// The PNGs end up under test/screens/goldens/ and can be read back
/// from disk for visual review. Relies on Roboto being declared as a
/// project font in pubspec.yaml so the test framework can render real
/// glyphs instead of Ahem rectangles.

/// Wraps [child] in a MaterialApp whose text theme uses NotoSans so
/// the screenshot golden files render with real glyphs instead of
/// Ahem rectangles. Same theme shape as the production app — only
/// the font family is overridden here.
class _ThemedApp extends StatelessWidget {
  const _ThemedApp({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _notoTheme(Brightness.light),
      darkTheme: _notoTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: child,
    );
  }
}

ThemeData _notoTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: Colors.deepPurple,
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: 'Roboto',
  );
}

Future<void> _pumpAt(
  WidgetTester tester,
  Widget screen, {
  Size size = const Size(411, 891), // Pixel 5
}) async {
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: screen,
        debugShowCheckedModeBanner: false,
      ),
    ),
  );
  await tester.pumpAndSettle(const Duration(seconds: 1));
}

Future<void> _pumpAppWithSharedPrefs(
  WidgetTester tester,
  SharedPreferences prefs, {
  Size size = const Size(411, 891),
}) async {
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: _ThemedApp(child: const CatholicHabitsApp()),
    ),
  );
  await tester.pumpAndSettle(const Duration(seconds: 1));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Welcome screen', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: _ThemedApp(child: CatholicHabitsApp())),
    );
    await tester.binding.setSurfaceSize(const Size(411, 891));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/01_welcome.png'),
    );
  });

  testWidgets('Home screen', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await _pumpAppWithSharedPrefs(tester, prefs);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/02_home.png'),
    );
  });

  testWidgets('Calendar screen (month view)', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await _pumpAppWithSharedPrefs(tester, prefs);
    // Tap calendar tab — NavigationBar index 1
    await tester.tap(find.text('Calendário'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/03_calendar.png'),
    );
  });

  testWidgets('Readings screen', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await _pumpAppWithSharedPrefs(tester, prefs);
    await tester.tap(find.text('Devocional'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/04_readings.png'),
    );
  });

  testWidgets('Profile screen', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await _pumpAppWithSharedPrefs(tester, prefs);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/05_profile.png'),
    );
  });

  testWidgets('Santo do Dia screen', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await _pumpAppWithSharedPrefs(
      tester,
      prefs,
      size: const Size(411, 891),
    );
    // The bottom nav has 6 entries at 411dp width — labels overflow and
    // there's no visible "Santo" text. Navigate by tapping the 5th icon.
    final navIcons = find.byType(NavigationDestination);
    await tester.tap(navIcons.at(4));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/06_saint.png'),
    );
  });

  testWidgets('Lectio screen', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await _pumpAppWithSharedPrefs(
      tester,
      prefs,
      size: const Size(411, 891),
    );
    final navIcons = find.byType(NavigationDestination);
    await tester.tap(navIcons.at(5));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/07_lectio.png'),
    );
  });

  testWidgets('Wide layout (NavigationRail)', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await _pumpAppWithSharedPrefs(
      tester,
      prefs,
      size: const Size(1280, 800),
    );
    await tester.pumpAndSettle(const Duration(seconds: 2));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/08_wide.png'),
    );
  });
}
