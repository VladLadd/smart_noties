import 'package:flutter/material.dart';
import 'glass_theme.dart';

class AppTheme {
  static const Color lightBackground = Color(0xFFEAF7F6);
  static const Color darkBackground = Color(0xFF121320);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color darkSurface = Color(0xFF1C1E30);
  static const Color lightPrimary = Color(0xFF111817);
  // Палитра тёмного логотипа: голубой, синий и фиолетовый на чернильном фоне.
  static const Color darkPrimary = Color(0xFF86E4F5);
  static const Color darkSecondary = Color(0xFFB28AFF);
  static const Color darkTertiary = Color(0xFF8DAAFF);
  static const Color darkContainer = Color(0xFF2C3048);
  static const Color darkInk = Color(0xFFF1F0FA);
  static const Color darkMuted = Color(0xFFBBC0D6);
  static const Color darkOutline = Color(0xFF858AA5);
  static const Color darkOutlineVariant = Color(0xFF444962);

  static ThemeData get light => _build(
        brightness: Brightness.light,
        background: lightBackground,
        surface: lightSurface,
        surfaceContainerHighest: const Color(0xFFDDEBE8),
        primary: lightPrimary,
        onPrimary: Colors.white,
        outline: Colors.black12,
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        background: darkBackground,
        surface: darkSurface,
        surfaceContainerHighest: darkContainer,
        primary: darkPrimary,
        onPrimary: const Color(0xFF092C36),
        outline: darkOutline,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color surfaceContainerHighest,
    required Color primary,
    required Color onPrimary,
    required Color outline,
  }) {
    var scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      surface: surface,
      surfaceContainerHighest: surfaceContainerHighest,
      outline: outline,
    );

    if (brightness == Brightness.dark) {
      scheme = scheme.copyWith(
        primaryContainer: const Color(0xFF174653),
        onPrimaryContainer: const Color(0xFFC1F3FF),
        secondary: darkSecondary,
        onSecondary: const Color(0xFF301550),
        secondaryContainer: const Color(0xFF41305E),
        onSecondaryContainer: const Color(0xFFEEDCFF),
        tertiary: darkTertiary,
        onTertiary: const Color(0xFF162858),
        tertiaryContainer: const Color(0xFF2C3E70),
        onTertiaryContainer: const Color(0xFFDCE4FF),
        onSurface: darkInk,
        onSurfaceVariant: darkMuted,
        surfaceDim: darkBackground,
        surfaceBright: const Color(0xFF373B55),
        surfaceContainerLowest: const Color(0xFF0D0E19),
        surfaceContainerLow: darkSurface,
        surfaceContainer: const Color(0xFF22253A),
        surfaceContainerHigh: const Color(0xFF272B41),
        surfaceContainerHighest: darkContainer,
        outlineVariant: darkOutlineVariant,
        inverseSurface: const Color(0xFFE3E3F0),
        onInverseSurface: darkSurface,
        inversePrimary: const Color(0xFF006578),
        surfaceTint: darkPrimary,
        primaryFixed: const Color(0xFFC1F3FF),
        primaryFixedDim: darkPrimary,
        onPrimaryFixed: const Color(0xFF092C36),
        onPrimaryFixedVariant: const Color(0xFF174653),
        secondaryFixed: const Color(0xFFEEDCFF),
        secondaryFixedDim: darkSecondary,
        onSecondaryFixed: const Color(0xFF301550),
        onSecondaryFixedVariant: const Color(0xFF41305E),
        tertiaryFixed: const Color(0xFFDCE4FF),
        tertiaryFixedDim: darkTertiary,
        onTertiaryFixed: const Color(0xFF162858),
        onTertiaryFixedVariant: const Color(0xFF2C3E70),
      );
    }

    return ThemeData(
      useMaterial3: true,
      extensions: [GlassTheme.fromScheme(scheme)],
      scaffoldBackgroundColor: background,
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        shape: const CircleBorder(),
        elevation: 6,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(thickness: 1, space: 1),
    );
  }
}
