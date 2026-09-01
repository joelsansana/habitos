import 'package:flutter/material.dart';

/// Medieval Catholic theme for Hábitos.
///
/// The palette takes its cues from illuminated manuscripts and
/// vestments — a deep wine red for primary actions, antique gold for
/// emphasis, parchment cream for surfaces, and ink-black for text.
/// Typography is EB Garamond throughout; the resulting serif feel
/// evokes a Book of Hours more than a Material app.
class MedievalTheme {
  MedievalTheme._();

  // Liturgical palette — used across screens for accents and badges.
  static const Color wineRed = Color(0xFF6B1F2A);
  static const Color wineRedDeep = Color(0xFF4A1320);
  static const Color royalPurple = Color(0xFF4A1F6B);
  static const Color roseMadder = Color(0xFF8B2942);
  static const Color antiqueGold = Color(0xFFB58A2F);
  static const Color agedGold = Color(0xFF8C6B1B);
  static const Color parchment = Color(0xFFF1E6CC);
  static const Color parchmentDeep = Color(0xFFE8D9B0);
  static const Color ink = Color(0xFF1E1410);
  static const Color inkSoft = Color(0xFF3A2C20);

  /// Stable random offset so the parchment-texture pattern doesn't
  /// align on every tile boundary. Different per build.
  static final double _grainOffset =
      DateTime.now().microsecondsSinceEpoch % 1000 / 1000.0;

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;

    final scheme = ColorScheme.fromSeed(
      seedColor: wineRed,
      brightness: brightness,
    ).copyWith(
      primary: wineRed,
      onPrimary: parchment,
      secondary: antiqueGold,
      onSecondary: ink,
      tertiary: royalPurple,
      surface: isLight ? parchment : const Color(0xFF1F1812),
      onSurface: isLight ? ink : parchment,
      surfaceContainerHighest:
          isLight ? parchmentDeep : const Color(0xFF2C2118),
      surfaceContainerLow:
          isLight ? const Color(0xFFFAF1DA) : const Color(0xFF181210),
      outline: isLight ? inkSoft.withValues(alpha: 0.3) : parchment.withValues(alpha: 0.2),
      error: roseMadder,
    );

    final base = isLight ? parchment : const Color(0xFF1F1812);
    final onSurface = scheme.onSurface;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: base,
      canvasColor: base,
      fontFamily: 'EBGaramond',
      // Slightly tighter line-height than default — Garamond reads
      // better with a denser vertical rhythm.
      textTheme: _textTheme(onSurface),
      iconTheme: IconThemeData(color: onSurface),
      primaryIconTheme: IconThemeData(color: parchment),
      appBarTheme: AppBarTheme(
        backgroundColor: base,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'EBGaramond',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: isLight ? const Color(0xFFFAF1DA) : const Color(0xFF2C2118),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(
            color: isLight
                ? inkSoft.withValues(alpha: 0.15)
                : antiqueGold.withValues(alpha: 0.25),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: isLight
            ? inkSoft.withValues(alpha: 0.2)
            : antiqueGold.withValues(alpha: 0.2),
        thickness: 1,
        space: 32,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: antiqueGold,
        textColor: onSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return antiqueGold;
          return isLight ? inkSoft : parchment.withValues(alpha: 0.5);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return antiqueGold.withValues(alpha: 0.4);
          }
          return inkSoft.withValues(alpha: 0.2);
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: wineRed,
          foregroundColor: parchment,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          textStyle: const TextStyle(
            fontFamily: 'EBGaramond',
            fontWeight: FontWeight.w700,
            fontSize: 17,
            letterSpacing: 1.4,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: wineRed,
          textStyle: const TextStyle(
            fontFamily: 'EBGaramond',
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: base,
        indicatorColor: wineRed.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.all(
          TextStyle(
            fontFamily: 'EBGaramond',
            fontWeight: FontWeight.w600,
            fontSize: 12,
            letterSpacing: 0.8,
            color: onSurface,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: wineRed);
          }
          return IconThemeData(color: onSurface.withValues(alpha: 0.6));
        }),
        height: 72,
        elevation: 0,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: base,
        indicatorColor: wineRed.withValues(alpha: 0.18),
        selectedIconTheme: IconThemeData(color: wineRed),
        unselectedIconTheme:
            IconThemeData(color: onSurface.withValues(alpha: 0.6)),
        selectedLabelTextStyle: TextStyle(
          fontFamily: 'EBGaramond',
          fontWeight: FontWeight.w600,
          color: wineRed,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: 'EBGaramond',
          color: onSurface.withValues(alpha: 0.6),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        side: BorderSide(color: inkSoft.withValues(alpha: 0.5)),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return wineRed;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(parchment),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: antiqueGold,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: inkSoft,
        contentTextStyle: TextStyle(
          fontFamily: 'EBGaramond',
          color: parchment,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: base,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: antiqueGold.withValues(alpha: 0.4)),
        ),
      ),
    );
  }

  static TextTheme _textTheme(Color onSurface) {
    // EB Garamond is a Garamond revival — slightly heavier serif with
    // humanist italics. The headings lean into the heavy weight for
    // the manuscript feel; body text uses regular.
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'EBGaramond',
        fontWeight: FontWeight.w700,
        fontSize: 48,
        letterSpacing: 2.0,
        height: 1.1,
        color: onSurface,
      ),
      displayMedium: TextStyle(
        fontFamily: 'EBGaramond',
        fontWeight: FontWeight.w700,
        fontSize: 36,
        letterSpacing: 1.8,
        color: onSurface,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'EBGaramond',
        fontWeight: FontWeight.w700,
        fontSize: 28,
        letterSpacing: 1.4,
        color: onSurface,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'EBGaramond',
        fontWeight: FontWeight.w700,
        fontSize: 22,
        letterSpacing: 1.2,
        color: onSurface,
      ),
      titleLarge: TextStyle(
        fontFamily: 'EBGaramond',
        fontWeight: FontWeight.w700,
        fontSize: 20,
        letterSpacing: 1.0,
        color: onSurface,
      ),
      titleMedium: TextStyle(
        fontFamily: 'EBGaramond',
        fontWeight: FontWeight.w600,
        fontSize: 17,
        letterSpacing: 0.6,
        color: onSurface,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'EBGaramond',
        fontSize: 17,
        height: 1.45,
        letterSpacing: 0.2,
        color: onSurface,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'EBGaramond',
        fontSize: 15,
        height: 1.4,
        letterSpacing: 0.1,
        color: onSurface,
      ),
      bodySmall: TextStyle(
        fontFamily: 'EBGaramond',
        fontSize: 13,
        height: 1.35,
        color: onSurface.withValues(alpha: 0.75),
      ),
      labelLarge: TextStyle(
        fontFamily: 'EBGaramond',
        fontWeight: FontWeight.w600,
        fontSize: 14,
        letterSpacing: 1.2,
        color: onSurface,
      ),
      labelMedium: TextStyle(
        fontFamily: 'EBGaramond',
        fontSize: 12,
        letterSpacing: 1.0,
        color: onSurface.withValues(alpha: 0.8),
      ),
      labelSmall: TextStyle(
        fontFamily: 'EBGaramond',
        fontSize: 11,
        letterSpacing: 1.5,
        color: onSurface.withValues(alpha: 0.8),
      ),
    );
  }
}

/// Decorative ornaments shared across the screens. A thin gold rule
/// with a centred cross glyph — used between sections instead of
/// Material's plain Divider.
class OrnamentalRule extends StatelessWidget {
  final double indent;
  const OrnamentalRule({super.key, this.indent = 24});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: indent),
      child: Row(
        children: [
          const Expanded(child: _GoldRule()),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text('✠', style: TextStyle(fontSize: 18)),
          ),
          const Expanded(child: _GoldRule(childAlignment: TextAlign.right)),
        ],
      ),
    );
  }
}

class _GoldRule extends StatelessWidget {
  final TextAlign childAlignment;
  const _GoldRule({this.childAlignment = TextAlign.left});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              MedievalTheme.antiqueGold.withValues(alpha: 0),
              MedievalTheme.antiqueGold.withValues(alpha: 0.7),
              MedievalTheme.antiqueGold.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

/// First-letter drop cap. Renders the first character of [text] as a
/// large wine-red initial that wraps the next 2-3 lines, with the
/// remainder flowing normally beside it. Uses Flutter's
/// [RichText] with a [WidgetSpan] holding the cap and a [TextSpan]
/// for the rest.
class DropCapText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const DropCapText({
    super.key,
    required this.text,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    final cap = text.characters.first;
    final rest = text.substring(cap.length).trimLeft();
    final capStyle = style.copyWith(
      fontFamily: 'EBGaramond',
      fontWeight: FontWeight.w700,
      fontSize: (style.fontSize ?? 17) * 3.2,
      height: 0.9,
      color: MedievalTheme.wineRed,
    );

    return RichText(
      textAlign: TextAlign.justify,
      text: TextSpan(
        style: style,
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.only(right: 10, top: 2, bottom: 2),
              child: Text(cap, style: capStyle),
            ),
          ),
          TextSpan(text: rest),
        ],
      ),
    );
  }
}
