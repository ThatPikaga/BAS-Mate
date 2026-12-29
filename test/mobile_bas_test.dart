import 'dart:io';

import 'package:bas_mate/app.dart';
import 'package:bas_mate/data/app_controller.dart';
import 'package:bas_mate/data/app_paths.dart';
import 'package:bas_mate/data/demo_data.dart';
import 'package:bas_mate/data/platform/platform_io.dart';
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
    tmp = Directory.systemTemp.createTempSync('bas_mate_mobile_bas');
    final paths = AppPaths(IoFs(root: tmp.path, scratchDir: '${tmp.path}/tmp'))
      ..ensureDirs();
    DemoData.build(paths, taxYear: 2027);
    controller = AppController(paths);
    await controller.init();
    controller.config.tutorialSeen = true;
    await controller.config.save(paths);
  });

  tearDown(() async {
    controller.dispose();
    tmp.deleteSync(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(393, 851));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(BasMateApp(controller: controller));
    await tester.pumpAndSettle();
  }

  testWidgets('the Calculator tab is gone', (tester) async {
    await pumpApp(tester);
    expect(find.byIcon(Icons.calculate_outlined), findsNothing);
    expect(find.byIcon(Icons.calculate), findsNothing);
    expect(find.text('Calc'), findsNothing);
    expect(find.text('BAS'), findsWidgets);
  });

  testWidgets('period chips switch the BAS period', (tester) async {
    await pumpApp(tester);
    controller.setQuarter(1);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Q2'));
    await tester.pumpAndSettle();
    expect(controller.selectedQuarter, 2);

    await tester.tap(find.text('Annual'));
    await tester.pumpAndSettle();
    expect(controller.isAnnual, isTrue);
  });

  testWidgets('the Monthly chip opens the read-only monthly summary', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Monthly'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly summary'), findsOneWidget);
    expect(find.byKey(const Key('monthly-table')), findsOneWidget);
    expect(find.byKey(const Key('monthly-share-pdf')), findsOneWidget);

    await tester.ensureVisible(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly summary'), findsNothing);
  });

  testWidgets('PDF, CSV and TSV export buttons are on the BAS screen', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byKey(const Key('export-pdf')), findsOneWidget);
    expect(find.byKey(const Key('export-csv')), findsOneWidget);
    expect(find.byKey(const Key('export-tsv')), findsOneWidget);
  });

  testWidgets('an amount edited on the BAS tab persists for its quarter', (
    tester,
  ) async {
    await pumpApp(tester);
    controller.setQuarter(1);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Wine equalisation tax'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wine equalisation tax'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('amount-editor-field')),
      '12.5',
    );
    await tester.tap(find.byKey(const Key('sheet-save')));
    await tester.pumpAndSettle();

    expect(controller.extraValue('1C', 1), 12.5);
    expect(controller.extraValue('1C', 2), 0);
    expect(controller.basValues['1C'], 12.5);
  });

  testWidgets('5A uses T8 over T7 when both are set', (tester) async {
    await pumpApp(tester);
    controller.setQuarter(1);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('PAYG income tax instalment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PAYG income tax instalment'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pay-t7')), '1000');
    await tester.enterText(find.byKey(const Key('pay-t8')), '800');
    await tester.tap(find.byKey(const Key('sheet-save')));
    await tester.pumpAndSettle();

    expect(controller.extraValue('T7', 1), 1000);
    expect(controller.extraValue('T8', 1), 800);
    expect(controller.basValues['5A'], 800);
  });
}
