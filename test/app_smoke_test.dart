import 'dart:io';
import 'dart:typed_data';

import 'package:bas_mate/app.dart';
import 'package:bas_mate/data/app_controller.dart';
import 'package:bas_mate/data/app_paths.dart';
import 'package:bas_mate/data/demo_data.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;
  late AppController controller;

  setUpAll(() async {
    final bytes = File('assets/fonts/Manrope-Variable.ttf').readAsBytesSync();
    final loader = FontLoader('Manrope')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  });

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('bas_mate_ui');
    Directory('${tmp.path}/data').createSync();
    Directory('${tmp.path}/backups').createSync();
    Directory('${tmp.path}/exports').createSync();
    Directory('${tmp.path}/support').createSync();
    Directory('${tmp.path}/temp').createSync();
    final paths = AppPaths(
      root: tmp,
      dataDir: Directory('${tmp.path}/data'),
      backupsDir: Directory('${tmp.path}/backups'),
      exportsDir: Directory('${tmp.path}/exports'),
      supportDir: Directory('${tmp.path}/support'),
      tempDir: Directory('${tmp.path}/temp'),
    );
    DemoData.build(paths, taxYear: 2027);
    controller = AppController(paths);
    await controller.init();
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

  testWidgets('BAS, records and reports render on a phone', (tester) async {
    await pumpApp(tester, const Size(393, 851));

    expect(find.text('Payment or refund (9)'), findsOneWidget);
    expect(find.text('Sales'), findsWidgets);

    // Records tab.
    await tester.tap(find.byIcon(Icons.list_alt_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Records'), findsWidgets);
    expect(find.text('Income'), findsWidgets);

    // The add sheet opens and closes.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Add income'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    // Reports tab + P&L.
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('P&L'));
    await tester.pumpAndSettle();
    expect(find.textContaining('NET'), findsWidgets);

    // Calculator tab.
    await tester.tap(find.byIcon(Icons.calculate_outlined));
    await tester.pumpAndSettle();
    expect(find.text('BAS calculator'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.download_outlined));
    await tester.pumpAndSettle();
    expect(find.textContaining('Loaded'), findsWidgets);

    // Settings tab and light theme.
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
    controller.setThemeMode(ThemeMode.light);
    await tester.pumpAndSettle();
    expect(find.text('Worksheets'), findsWidgets);
  });

  testWidgets('renders on a narrow 360dp phone', (tester) async {
    await pumpApp(tester, const Size(360, 780));
    expect(find.text('Payment or refund (9)'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.list_alt_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Income'), findsWidgets);
  });
}
