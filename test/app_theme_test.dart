import 'package:bas_mate/data/app_config.dart';
import 'package:bas_mate/ui/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

BorderRadiusGeometry cardRadius(ThemeData theme) =>
    (theme.cardTheme.shape as RoundedRectangleBorder).borderRadius;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all layouts and styles build in light and dark', () {
    for (final brightness in Brightness.values) {
      for (final layout in AppLayout.values) {
        for (final style in UiStyle.values) {
          final theme = basTheme(brightness, layout: layout, style: style);
          expect(theme.extension<BasTint>(), isNotNull);
          expect(theme.colorScheme.brightness, brightness);
          expect(theme.scaffoldBackgroundColor, isNotNull);
        }
      }
    }
  });

  test('default classic + rounded keeps current look', () {
    final light = basTheme(Brightness.light);
    final dark = basTheme(Brightness.dark);
    expect(cardRadius(light), BorderRadius.circular(20));
    expect(cardRadius(dark), BorderRadius.circular(20));
    expect(light.colorScheme.primary, const Color(0xFF1F9D78));
    expect(dark.colorScheme.primary, const Color(0xFF3FBF92));
    expect(light.cardTheme.elevation, 0);
    expect(
      (light.inputDecorationTheme.border as OutlineInputBorder).borderRadius,
      BorderRadius.circular(14),
    );
    expect(light.extension<BasTint>()!.income, BasTint.light.income);
  });

  test('existing emerald and compact layouts keep their radii', () {
    expect(
      cardRadius(basTheme(Brightness.light, layout: AppLayout.emerald)),
      BorderRadius.circular(26),
    );
    expect(
      cardRadius(basTheme(Brightness.light, layout: AppLayout.compact)),
      BorderRadius.circular(14),
    );
    expect(
      basTheme(Brightness.light, layout: AppLayout.emerald).cardTheme.elevation,
      1.5,
    );
  });

  test('new themes differ from classic and contrast is high contrast', () {
    final classicLight = basTheme(Brightness.light);
    final classicDark = basTheme(Brightness.dark);
    final classicTint = classicLight.extension<BasTint>()!;
    for (final layout in [
      AppLayout.ocean,
      AppLayout.sunset,
      AppLayout.violet,
      AppLayout.contrast,
    ]) {
      final light = basTheme(Brightness.light, layout: layout);
      final dark = basTheme(Brightness.dark, layout: layout);
      expect(
        light.colorScheme.primary,
        isNot(classicLight.colorScheme.primary),
      );
      expect(dark.colorScheme.primary, isNot(classicDark.colorScheme.primary));
      expect(light.extension<BasTint>()!.income, isNot(classicTint.income));
      expect(
        dark.scaffoldBackgroundColor,
        isNot(classicDark.scaffoldBackgroundColor),
      );
    }
    final contrast = basTheme(Brightness.light, layout: AppLayout.contrast);
    expect(
      (cardRadius(contrast) as BorderRadius).topLeft.x,
      lessThanOrEqualTo(4),
    );
    expect(contrast.cardTheme.elevation, 0);
    final shape = contrast.cardTheme.shape as RoundedRectangleBorder;
    expect(shape.side.width, 2);
    expect(contrast.textTheme.titleLarge!.fontWeight, FontWeight.w900);
  });

  test('UI styles override radii, borders and elevation for every layout', () {
    for (final layout in AppLayout.values) {
      final flat = basTheme(
        Brightness.light,
        layout: layout,
        style: UiStyle.flat,
      );
      expect(cardRadius(flat), BorderRadius.circular(10));
      expect(flat.cardTheme.elevation, 0);

      final sharp = basTheme(
        Brightness.light,
        layout: layout,
        style: UiStyle.sharp,
      );
      expect(
        (cardRadius(sharp) as BorderRadius).topLeft.x,
        lessThanOrEqualTo(4),
      );

      final outlined = basTheme(
        Brightness.light,
        layout: layout,
        style: UiStyle.outlined,
      );
      expect(cardRadius(outlined), BorderRadius.circular(16));
      expect(outlined.cardTheme.elevation, 0);
      final shape = outlined.cardTheme.shape as RoundedRectangleBorder;
      expect(shape.side.width, greaterThanOrEqualTo(1.6));
    }
  });
}
