import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Every color comes from the Material color scheme built from [seedColor].
/// At [contrastLevel] 0 the scheme keeps text at 4.5:1 and outlines at 3:1
/// against their surfaces, as long as colors are paired the way the scheme
/// intends: `onX` on `X`, and `outline` (not `outlineVariant`) for the border
/// of anything the user acts on. `app_theme_settings_test.dart` checks it.
class AppThemeSettings {
  const AppThemeSettings({
    this.seedColor = const Color(0xFF6750A4),
    this.contrastLevel = 0.0,
    this.usesCustomFont = true,
  });

  final Color seedColor;

  final double contrastLevel;

  final bool usesCustomFont;

  ThemeData light() => themeFor(Brightness.light);

  ThemeData dark() => themeFor(Brightness.dark);

  ColorScheme colorSchemeFor(Brightness brightness) {
    return ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
      contrastLevel: contrastLevel,
    );
  }

  ThemeData themeFor(Brightness brightness) {
    final colorScheme = colorSchemeFor(brightness);
    final baseTheme = ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
    );
    final textTheme = usesCustomFont
        ? GoogleFonts.poppinsTextTheme(baseTheme.textTheme)
        : baseTheme.textTheme;
    const buttonPadding = EdgeInsets.symmetric(
      vertical: 18,
      horizontal: 16,
    );

    return baseTheme.copyWith(
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: BorderSide(
            color: colorScheme.outline,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 16.0,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: buttonPadding,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: buttonPadding,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: colorScheme.primary,
            width: 2,
          ),
          padding: buttonPadding,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: buttonPadding,
        ),
      ),
    );
  }
}
