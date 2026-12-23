import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double contrastRatioBetween(Color foreground, Color background) {
  final foregroundLuminance = foreground.computeLuminance();
  final backgroundLuminance = background.computeLuminance();
  final lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;
  final darker = foregroundLuminance > backgroundLuminance
      ? backgroundLuminance
      : foregroundLuminance;

  return (lighter + 0.05) / (darker + 0.05);
}

class ColorPairRecord {
  const ColorPairRecord(this.name, this.foreground, this.background);

  final String name;
  final Color foreground;
  final Color background;
}

List<ColorPairRecord> textPairsOf(ColorScheme scheme) {
  return [
    ColorPairRecord('onSurface/surface', scheme.onSurface, scheme.surface),
    ColorPairRecord(
      'onSurfaceVariant/surface',
      scheme.onSurfaceVariant,
      scheme.surface,
    ),
    ColorPairRecord(
      'onSurface/surfaceContainerHighest',
      scheme.onSurface,
      scheme.surfaceContainerHighest,
    ),
    ColorPairRecord(
      'onSurfaceVariant/surfaceContainerHighest',
      scheme.onSurfaceVariant,
      scheme.surfaceContainerHighest,
    ),
    ColorPairRecord('onPrimary/primary', scheme.onPrimary, scheme.primary),
    ColorPairRecord(
      'onPrimaryContainer/primaryContainer',
      scheme.onPrimaryContainer,
      scheme.primaryContainer,
    ),
    ColorPairRecord(
      'onSecondary/secondary',
      scheme.onSecondary,
      scheme.secondary,
    ),
    ColorPairRecord(
      'onSecondaryContainer/secondaryContainer',
      scheme.onSecondaryContainer,
      scheme.secondaryContainer,
    ),
    ColorPairRecord('onTertiary/tertiary', scheme.onTertiary, scheme.tertiary),
    ColorPairRecord(
      'onTertiaryContainer/tertiaryContainer',
      scheme.onTertiaryContainer,
      scheme.tertiaryContainer,
    ),
    ColorPairRecord('onError/error', scheme.onError, scheme.error),
    ColorPairRecord(
      'onErrorContainer/errorContainer',
      scheme.onErrorContainer,
      scheme.errorContainer,
    ),
    ColorPairRecord('primary/surface', scheme.primary, scheme.surface),
    ColorPairRecord('error/surface', scheme.error, scheme.surface),
    ColorPairRecord(
      'onInverseSurface/inverseSurface',
      scheme.onInverseSurface,
      scheme.inverseSurface,
    ),
    ColorPairRecord(
      'inversePrimary/inverseSurface',
      scheme.inversePrimary,
      scheme.inverseSurface,
    ),
  ];
}

List<ColorPairRecord> interactiveBorderPairsOf(ColorScheme scheme) {
  return [
    ColorPairRecord('outline/surface', scheme.outline, scheme.surface),
    ColorPairRecord(
      'outline/surfaceContainerHighest',
      scheme.outline,
      scheme.surfaceContainerHighest,
    ),
    ColorPairRecord(
      'primary/surfaceContainerHighest',
      scheme.primary,
      scheme.surfaceContainerHighest,
    ),
  ];
}

void main() {
  const settings = AppThemeSettings(usesCustomFont: false);

  for (final brightness in Brightness.values) {
    final scheme = settings.colorSchemeFor(brightness);

    group('given the $brightness color scheme', () {
      for (final pair in textPairsOf(scheme)) {
        test('when ${pair.name} is text '
            'then its contrast is at least 4.5:1', () {
          final ratio = contrastRatioBetween(pair.foreground, pair.background);

          expect(ratio, greaterThanOrEqualTo(4.5), reason: pair.name);
        });
      }

      for (final pair in interactiveBorderPairsOf(scheme)) {
        test('when ${pair.name} is the edge of a control '
            'then its contrast is at least 3:1', () {
          final ratio = contrastRatioBetween(pair.foreground, pair.background);

          expect(ratio, greaterThanOrEqualTo(3.0), reason: pair.name);
        });
      }
    });
  }

  test('given the theme '
      'when a text field is enabled '
      'then its border uses outline, not outlineVariant', () {
    final theme = settings.light();
    final enabledBorder =
        theme.inputDecorationTheme.enabledBorder as OutlineInputBorder?;

    expect(enabledBorder?.borderSide.color, theme.colorScheme.outline);
  });
}
