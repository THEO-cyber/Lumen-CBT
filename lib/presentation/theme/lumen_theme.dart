import 'package:flutter/material.dart';

/// Lumen's design tokens: a small, fixed palette and spacing scale so
/// every screen reads as one system instead of ad-hoc widget styling.
class LumenColors {
  const LumenColors._();

  static const primary = Color(0xFF4338CA); // scholarly indigo
  static const primaryDark = Color(0xFF312E81);
  static const primaryLight = Color(0xFF818CF8);
  static const onPrimary = Color(0xFFFFFFFF);

  // Decorative accents used for gamification, badges and hero gradients.
  // Kept distinct from the semantic colors below so a success/warning/danger
  // meaning is never implied where only visual variety is wanted.
  static const accentGold = Color(0xFFF59E0B);
  static const accentViolet = Color(0xFF7C3AED);
  static const accentTeal = Color(0xFF0D9488);
  static const accentSky = Color(0xFF0284C7);

  static const success = Color(0xFF15803D);
  static const warning = Color(0xFFB45309);
  static const danger = Color(0xFFB91C1C);

  static const surface = Color(0xFFFFFFFF);
  static const background = Color(0xFFF5F6FC);
  static const border = Color(0xFFE1E4F0);

  static const textPrimary = Color(0xFF161B26);
  static const textSecondary = Color(0xFF5B6475);
}

/// Reusable gradients for hero sections, decorative backgrounds and
/// celebratory moments (e.g. gamification), so the same "inspiring"
/// treatment reads consistently everywhere it is used.
class LumenGradients {
  const LumenGradients._();

  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [LumenColors.primaryDark, LumenColors.primary, LumenColors.accentViolet],
  );

  static const sunrise = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [LumenColors.accentGold, Color(0xFFEA580C)],
  );

  static const fresh = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [LumenColors.accentTeal, LumenColors.accentSky],
  );
}

/// Spacing scale in logical pixels; use multiples of [unit] rather than
/// literal numbers so spacing stays consistent across screens.
class LumenSpacing {
  const LumenSpacing._();

  static const unit = 8.0;
  static const xs = unit; // 8
  static const sm = unit * 2; // 16
  static const md = unit * 3; // 24
  static const lg = unit * 4; // 32
  static const xl = unit * 6; // 48
}

class LumenRadius {
  const LumenRadius._();

  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const xl = 28.0;
}

ThemeData buildLumenTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: LumenColors.primary,
    primary: LumenColors.primary,
    onPrimary: LumenColors.onPrimary,
    surface: LumenColors.surface,
    error: LumenColors.danger,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: LumenColors.background,
    fontFamily: 'Roboto',
    textTheme: const TextTheme(
      displaySmall: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: LumenColors.textPrimary),
      headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: LumenColors.textPrimary),
      headlineSmall: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: LumenColors.textPrimary),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: LumenColors.textPrimary),
      bodyLarge: TextStyle(fontSize: 16, color: LumenColors.textPrimary),
      bodyMedium: TextStyle(fontSize: 14, color: LumenColors.textPrimary),
      bodySmall: TextStyle(fontSize: 13, color: LumenColors.textSecondary),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: LumenColors.surface,
      foregroundColor: LumenColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: LumenColors.surface,
      elevation: 2,
      shadowColor: LumenColors.primaryDark.withValues(alpha: 0.10),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LumenRadius.md),
        side: const BorderSide(color: LumenColors.border),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: LumenColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: LumenSpacing.sm, vertical: LumenSpacing.sm),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(LumenRadius.sm),
        borderSide: const BorderSide(color: LumenColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(LumenRadius.sm),
        borderSide: const BorderSide(color: LumenColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(LumenRadius.sm),
        borderSide: const BorderSide(color: LumenColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(LumenRadius.sm),
        borderSide: const BorderSide(color: LumenColors.danger),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: LumenColors.primary,
        foregroundColor: LumenColors.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: LumenSpacing.md, vertical: LumenSpacing.sm),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LumenRadius.sm)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: LumenColors.primary,
        side: const BorderSide(color: LumenColors.border),
        padding: const EdgeInsets.symmetric(horizontal: LumenSpacing.md, vertical: LumenSpacing.sm),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LumenRadius.sm)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: LumenColors.border, space: 1),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values) platform: const FadeForwardsPageTransitionsBuilder(),
      },
    ),
  );
}
