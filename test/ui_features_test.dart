import 'dart:io';

import 'package:bas_mate/app.dart';
import 'package:bas_mate/data/app_config.dart';
import 'package:bas_mate/data/app_controller.dart';
import 'package:bas_mate/data/app_paths.dart';
import 'package:bas_mate/data/demo_data.dart';
import 'package:bas_mate/data/platform/platform_io.dart';
import 'package:bas_mate/ui/settings/settings_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;
  late AppPaths paths;
  late AppController controller;

  setUpAll(() async {
    final bytes = File('assets/fonts/Manrope-Variable.ttf').readAsBytesSync();
    final loader = FontLoader('Manrope')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  });

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('bas_mate_ui_features');
    paths = AppPaths(IoFs(root: tmp.path, scratchDir: '${tmp.path}/tmp'))
      ..ensureDirs();
    DemoData.build(paths, taxYear: 2027);
    controller = AppController(paths);
    await controller.init();
    // These tests are about the existing screens; opt out of the first-launch
    // tutorial overlay (covered by its own widget tests).
    controller.config.tutorialSeen = true;
    await controller.config.save(paths);
  });

  tearDown(() async {
    controller.dispose();
    tmp.deleteSync(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester, Size size) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(BasMateApp(controller: controller));
    await tester.pumpAndSettle();
  }

  Finder settingsScrollable() => find
      .descendant(
        of: find.byType(SettingsScreen),
        matching: find.byType(Scrollable),
      )
      .first;

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        finder,
        300,
        scrollable: settingsScrollable(),
      );
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  Finder inSheets(String text) =>
      find.descendant(of: find.byType(BottomSheet), matching: find.text(text));

  testWidgets('layout switch changes nav/theme without crash', (tester) async {
    await pumpApp(tester, const Size(430, 900));
    await openSettings(tester);

    await scrollTo(tester, find.byKey(const Key('layout-emerald')));
    await tester.tap(find.byKey(const Key('layout-emerald')));
    await tester.pumpAndSettle();
    expect(controller.layout, AppLayout.emerald);

    final emeraldTheme = Theme.of(tester.element(find.byType(NavigationBar)));
    final emeraldCardShape =
        emeraldTheme.cardTheme.shape as RoundedRectangleBorder;
    expect(emeraldCardShape.borderRadius, BorderRadius.circular(26));

    await scrollTo(tester, find.byKey(const Key('layout-compact')));
    await tester.tap(find.byKey(const Key('layout-compact')));
    await tester.pumpAndSettle();
    expect(controller.layout, AppLayout.compact);

    final nav = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(nav.height, 56);
    expect(
      nav.labelBehavior,
      NavigationDestinationLabelBehavior.onlyShowSelected,
    );

    await tester.tap(find.byIcon(Icons.list_alt_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Records'), findsWidgets);
  });

  testWidgets('new theme and UI style switch, persist and change shapes', (
    tester,
  ) async {
    await pumpApp(tester, const Size(430, 900));
    final classicTheme = Theme.of(tester.element(find.byType(NavigationBar)));
    await openSettings(tester);

    await scrollTo(tester, find.byKey(const Key('layout-ocean')));
    await tester.tap(find.byKey(const Key('layout-ocean')));
    await tester.pumpAndSettle();
    expect(controller.layout, AppLayout.ocean);
    final oceanTheme = Theme.of(tester.element(find.byType(NavigationBar)));
    expect(
      oceanTheme.colorScheme.primary,
      isNot(classicTheme.colorScheme.primary),
    );
    final oceanCard = oceanTheme.cardTheme.shape as RoundedRectangleBorder;
    expect(oceanCard.borderRadius, BorderRadius.circular(20));

    await scrollTo(tester, find.byKey(const Key('style-sharp')));
    await tester.tap(find.byKey(const Key('style-sharp')));
    await tester.pumpAndSettle();
    expect(controller.uiStyle, UiStyle.sharp);
    final sharpTheme = Theme.of(tester.element(find.byType(NavigationBar)));
    final sharpCard = sharpTheme.cardTheme.shape as RoundedRectangleBorder;
    expect(sharpCard.borderRadius, BorderRadius.circular(3));
    expect(sharpTheme.cardTheme.elevation, 0);

    await scrollTo(tester, find.byKey(const Key('style-flat')));
    await tester.tap(find.byKey(const Key('style-flat')));
    await tester.pumpAndSettle();
    expect(controller.uiStyle, UiStyle.flat);
    final flatTheme = Theme.of(tester.element(find.byType(NavigationBar)));
    final flatCard = flatTheme.cardTheme.shape as RoundedRectangleBorder;
    expect(flatCard.borderRadius, BorderRadius.circular(10));

    final persisted = await AppConfig.load(paths);
    expect(persisted.layout, 'ocean');
    expect(persisted.uiStyle, 'flat');
  });

  test('AppConfig round-trips new layout keys and uiStyle', () async {
    expect(AppConfig().layout, 'classic');
    expect(AppConfig().uiStyle, 'rounded');
    for (final layout in AppLayout.values) {
      expect(appLayoutFromKey(layout.key), layout);
    }
    expect(appLayoutFromKey('ocean'), AppLayout.ocean);
    expect(appLayoutFromKey('sunset'), AppLayout.sunset);
    expect(appLayoutFromKey('violet'), AppLayout.violet);
    expect(appLayoutFromKey('contrast'), AppLayout.contrast);
    expect(appLayoutFromKey('unknown'), AppLayout.classic);
    expect(uiStyleFromKey('sharp'), UiStyle.sharp);
    expect(uiStyleFromKey('flat'), UiStyle.flat);
    expect(uiStyleFromKey('outlined'), UiStyle.outlined);
    expect(uiStyleFromKey('unknown'), UiStyle.rounded);

    final config = AppConfig(layout: 'sunset', uiStyle: 'outlined');
    await config.save(paths);
    final loaded = await AppConfig.load(paths);
    expect(loaded.layout, 'sunset');
    expect(loaded.uiStyle, 'outlined');
  });

  testWidgets('sound toggle persists in config', (tester) async {
    await pumpApp(tester, const Size(430, 900));
    await openSettings(tester);

    await scrollTo(tester, find.byKey(const Key('sound-effects-toggle')));
    expect(controller.soundEffectsEnabled, isTrue);
    await tester.tap(find.byKey(const Key('sound-effects-toggle')));
    await tester.pumpAndSettle();
    expect(controller.soundEffectsEnabled, isFalse);
    expect(controller.config.soundEffects, isFalse);
    final persisted = await AppConfig.load(paths);
    expect(persisted.soundEffects, isFalse);
  });

  testWidgets('category search in editor filters', (tester) async {
    await pumpApp(tester, const Size(430, 900));
    await tester.tap(find.byIcon(Icons.list_alt_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Choose Category'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('category-search')), findsOneWidget);
    expect(inSheets('Consulting Income'), findsOneWidget);
    expect(inSheets('Service Income'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('category-search')), 'consult');
    await tester.pumpAndSettle();
    expect(inSheets('Consulting Income'), findsOneWidget);
    expect(inSheets('Service Income'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('category-search')),
      'nothing matches this',
    );
    await tester.pumpAndSettle();
    expect(inSheets('No categories match'), findsOneWidget);
    expect(inSheets('New category'), findsOneWidget);
  });

  testWidgets('categories sheet search filters', (tester) async {
    await pumpApp(tester, const Size(430, 900));
    await tester.tap(find.byIcon(Icons.list_alt_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Categories'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('categories-search')), findsOneWidget);
    expect(inSheets('Consulting Income'), findsOneWidget);
    expect(inSheets('Service Income'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('categories-search')),
      'consult',
    );
    await tester.pumpAndSettle();
    expect(inSheets('Consulting Income'), findsOneWidget);
    expect(inSheets('Service Income'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('categories-search')),
      'nothing matches',
    );
    await tester.pumpAndSettle();
    expect(inSheets('No categories match'), findsOneWidget);
  });

  testWidgets('settings shows Cloud backup and Sign in with Google', (
    tester,
  ) async {
    await pumpApp(tester, const Size(430, 900));
    await openSettings(tester);

    await scrollTo(tester, find.textContaining('Optional Google Drive sync'));
    expect(find.textContaining('Optional Google Drive sync'), findsOneWidget);
    await scrollTo(tester, find.byKey(const Key('cloud-connect')));
    expect(find.text('Not connected'), findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect(find.byKey(const Key('google-client-id')), findsNothing);
    expect(find.text('Google OAuth Client ID'), findsNothing);
    expect(
      find.widgetWithText(TextField, 'Google OAuth Client ID'),
      findsNothing,
    );
    expect(find.textContaining('Google account'), findsOneWidget);
    expect(find.textContaining('Google Drive'), findsWidgets);
  });
}
