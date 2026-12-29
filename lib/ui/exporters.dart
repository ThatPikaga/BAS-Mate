import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/bas.dart' as bas;
import '../core/pdf.dart' as pdf;
import '../core/reports.dart';
import '../data/app_controller.dart';
import '../data/platform/fs.dart';
import 'theme/app_theme.dart';
import 'share.dart';
import 'widgets/common.dart';

String _slug(String text) => text
    .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')
    .replaceAll(RegExp('-+'), '-');

String _stamp() {
  final now = DateTime.now();
  return '${now.year}${now.month.toString().padLeft(2, '0')}'
      '${now.day.toString().padLeft(2, '0')}';
}

/// Hands generated text to the person as a file: share sheet on Android,
/// download in the browser.
Future<void> _deliver(
  AppController controller,
  String fileName,
  String contents, {
  String? subject,
}) async {
  await shareBytes(
    fileName: fileName,
    bytes: utf8.encode(contents),
    mime: mimeFor(fileName),
    scratchDir: controller.paths.tempDir,
  );
}

/// Hands generated PDF bytes to the share sheet (Android) or download (web).
Future<void> _deliverPdf(
  AppController controller,
  String fileName,
  List<int> bytes, {
  String? subject,
}) async {
  await shareBytes(
    fileName: fileName,
    bytes: Uint8List.fromList(bytes),
    mime: 'application/pdf',
    scratchDir: controller.paths.tempDir,
  );
}

/// Shares a file that already lives in the app's storage (a backup, a data
/// file) without the caller touching the file system abstraction.
Future<void> shareStoredFile(AppController controller, AppFile file) async {
  final fs = controller.paths.fs;
  await fs.flush();
  await shareBytes(
    fileName: file.name,
    bytes: fs.readBytes(file.path),
    mime: mimeFor(file.name),
    scratchDir: controller.paths.tempDir,
  );
}

String basCsv(AppController controller) =>
    _basTable(controller, separator: ',');

String basTsv(AppController controller) =>
    _basTable(controller, separator: '\t');

/// The BAS figures as delimited text. CSV quotes the label column; TSV does not.
String _basTable(AppController controller, {required String separator}) {
  final ws = controller.worksheet!;
  final period = controller.isAnnual
      ? 'Annual'
      : '${bas.quarterShort[controller.selectedQuarter]}'
            ' ${bas.quarterMonths[controller.selectedQuarter]}';
  String row(String label, String code, String amount) =>
      [separator == ',' ? '"$label"' : label, code, amount].join(separator);
  final buffer = StringBuffer()
    ..writeln(row('Label', 'Code', 'Amount'))
    ..writeln(row('Financial year', ws.fy, ''))
    ..writeln(row('Period', period, ''));
  for (final key in bas.fieldKeys) {
    final value = controller.basValues[key] ?? 0;
    if (value.abs() > 0.00001 || const ['8A', '8B', '9'].contains(key)) {
      buffer.writeln(
        row(bas.basLabels[key] ?? key, key, value.toStringAsFixed(2)),
      );
    }
  }
  return buffer.toString();
}

/// Runs an export or a BAS edit and reports a failure in a snackbar instead of
/// throwing.
Future<void> guardAction(
  BuildContext context,
  Future<void> Function() run,
) async {
  try {
    await run();
  } catch (error) {
    if (context.mounted) _showError(context, error);
  }
}

Future<void> shareBasSummary(AppController controller) async {
  final ws = controller.worksheet!;
  final period = controller.isAnnual
      ? 'Annual'
      : 'Q${controller.selectedQuarter}';
  await shareText(
    controller.basSummary(),
    subject: 'BAS ${ws.fy} $period — ${ws.businessName}',
  );
}

Future<void> copyBasSummary(
  BuildContext context,
  AppController controller,
) async {
  await Clipboard.setData(ClipboardData(text: controller.basSummary()));
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('BAS summary copied')));
  }
}

Future<void> shareBasCsvFile(AppController controller) =>
    _shareBasTable(controller, 'csv', basCsv(controller));

Future<void> shareBasTsvFile(AppController controller) =>
    _shareBasTable(controller, 'tsv', basTsv(controller));

Future<void> _shareBasTable(
  AppController controller,
  String extension,
  String contents,
) async {
  final ws = controller.worksheet!;
  final period = controller.isAnnual
      ? 'Annual'
      : 'Q${controller.selectedQuarter}';
  await _deliver(
    controller,
    'BAS ${_slug(ws.businessName)} ${ws.fy} $period.$extension',
    contents,
    subject: 'BAS ${ws.fy} $period — ${ws.businessName}',
  );
}

Future<void> shareBasPdfFile(AppController controller) async {
  final ws = controller.worksheet!;
  final quarter = controller.selectedQuarter == 0
      ? null
      : controller.selectedQuarter;
  final period = quarter == null ? 'Annual' : 'Q$quarter';
  final estimate = controller.superEstimate;
  final bytes = pdf.basPdfBytes(
    businessName: ws.businessName,
    abn: ws.abn,
    fyEnd: ws.taxYear,
    quarter: quarter,
    values: controller.basValues,
    options: bas.optionValues(controller.extras, quarter),
    superAmount: estimate?.amount,
    superRate: estimate?.rate,
    checkedOn: controller.atoRules.checkedOn,
  );
  await _deliverPdf(
    controller,
    'BAS ${_slug(ws.businessName)} ${ws.fy} $period.pdf',
    bytes,
    subject: 'BAS ${ws.fy} $period — ${ws.businessName}',
  );
}

Future<void> shareRecordsPdf(
  AppController controller,
  String kind, {
  required List<Map<String, Object?>> rows,
  int? quarter,
  String search = '',
}) async {
  final ws = controller.worksheet!;
  final name = kind == 'income'
      ? 'Income'
      : kind == 'expenses'
      ? 'Expenses'
      : 'Wages';
  final period = quarter == null ? 'All year' : 'Q$quarter';
  final bytes = pdf.recordsPdfBytes(
    kind: kind,
    rows: rows,
    businessName: ws.businessName,
    abn: ws.abn,
    fyEnd: ws.taxYear,
    quarter: quarter,
    search: search,
  );
  await _deliverPdf(
    controller,
    '$name ${_slug(ws.businessName)} ${ws.fy} $period.pdf',
    bytes,
    subject: '$name ${ws.fy} — ${ws.businessName}',
  );
}

Future<void> shareReportPdfFile(
  AppController controller,
  ReportResult report,
) async {
  final ws = controller.worksheet!;
  final bytes = pdf.reportPdfBytes(
    report,
    businessName: ws.businessName,
    abn: ws.abn,
    fyEnd: ws.taxYear,
  );
  await _deliverPdf(
    controller,
    '${_slug(report.title)} ${ws.fy} ${_stamp()}.pdf',
    bytes,
    subject: '${report.title} — ${ws.businessName}',
  );
}

Future<void> shareRecordsCsv(AppController controller, String kind) async {
  final ws = controller.worksheet!;
  final period = controller.isAnnual
      ? 'Annual'
      : 'Q${controller.selectedQuarter}';
  final name = kind == 'income'
      ? 'Income'
      : kind == 'expenses'
      ? 'Expenses'
      : 'Wages';
  await _deliver(
    controller,
    '$name ${_slug(ws.businessName)} ${ws.fy} $period.csv',
    controller.csvFor(kind),
    subject: '$name ${ws.fy} — ${ws.businessName}',
  );
}

Future<void> shareReportCsvFile(
  AppController controller,
  ReportResult report,
) async {
  final ws = controller.worksheet!;
  await _deliver(
    controller,
    '${_slug(report.title)} ${ws.fy} ${_stamp()}.csv',
    controller.reportCsv(report),
    subject: '${report.title} — ${ws.businessName}',
  );
}

Future<void> shareQbsCopy(AppController controller) async {
  final path = controller.activePath;
  if (path == null) return;
  final fs = controller.paths.fs;
  await fs.flush();
  final name = path.split('/').last;
  await shareBytes(
    fileName: name,
    bytes: fs.readBytes(path),
    mime: mimeFor(name),
    scratchDir: controller.paths.tempDir,
  );
}

Future<void> showBasShareSheet(
  BuildContext context,
  AppController controller,
) async {
  await showBasSheet<void>(
    context,
    builder: (ctx) => SheetBody(
      children: [
        SheetHeader(
          'Share this BAS',
          subtitle:
              '${controller.worksheet!.businessName} · FY ${controller.worksheet!.fy} · '
              '${controller.isAnnual ? 'Annual' : bas.quarterShort[controller.selectedQuarter]}',
        ),
        _ShareOption(
          icon: Icons.notes_outlined,
          title: 'Share as text',
          subtitle: 'A clean summary for a message or email',
          onTap: () async {
            Navigator.of(ctx).pop();
            try {
              await shareBasSummary(controller);
            } catch (error) {
              if (context.mounted) _showError(context, error);
            }
          },
        ),
        _ShareOption(
          icon: Icons.table_chart_outlined,
          title: 'Export BAS CSV',
          subtitle: 'Every label with its ATO code and amount',
          onTap: () async {
            Navigator.of(ctx).pop();
            try {
              await shareBasCsvFile(controller);
            } catch (error) {
              if (context.mounted) _showError(context, error);
            }
          },
        ),
        _ShareOption(
          icon: Icons.table_rows_outlined,
          title: 'Export BAS TSV',
          subtitle: 'The same figures, tab-separated for spreadsheets',
          onTap: () async {
            Navigator.of(ctx).pop();
            try {
              await shareBasTsvFile(controller);
            } catch (error) {
              if (context.mounted) _showError(context, error);
            }
          },
        ),
        _ShareOption(
          icon: Icons.picture_as_pdf_outlined,
          title: 'Export BAS PDF',
          subtitle: 'A printable BAS summary with every label and total',
          onTap: () async {
            Navigator.of(ctx).pop();
            try {
              await shareBasPdfFile(controller);
            } catch (error) {
              if (context.mounted) _showError(context, error);
            }
          },
        ),
        _ShareOption(
          icon: Icons.content_copy_outlined,
          title: 'Copy summary',
          subtitle: 'Put the figures on the clipboard',
          onTap: () async {
            Navigator.of(ctx).pop();
            await copyBasSummary(context, controller);
          },
        ),
        _ShareOption(
          icon: Icons.inventory_2_outlined,
          title: 'Share the .qbs file',
          subtitle: 'Send a copy that other BAS software can open',
          onTap: () async {
            Navigator.of(ctx).pop();
            try {
              await shareQbsCopy(controller);
            } catch (error) {
              if (context.mounted) _showError(context, error);
            }
          },
        ),
      ],
    ),
  );
}

Future<void> showReportShareSheet(
  BuildContext context,
  AppController controller,
  ReportResult report,
) async {
  final ws = controller.worksheet!;
  await showBasSheet<void>(
    context,
    builder: (ctx) => SheetBody(
      children: [
        SheetHeader(
          'Share this report',
          subtitle: '${report.title} · FY ${ws.fy}',
        ),
        _ShareOption(
          icon: Icons.picture_as_pdf_outlined,
          title: 'Export as PDF',
          subtitle: 'A formatted table with headers, totals and page numbers',
          onTap: () async {
            Navigator.of(ctx).pop();
            try {
              await shareReportPdfFile(controller, report);
            } catch (error) {
              if (context.mounted) _showError(context, error);
            }
          },
        ),
        _ShareOption(
          icon: Icons.table_chart_outlined,
          title: 'Export as CSV',
          subtitle: 'The same table for a spreadsheet',
          onTap: () async {
            Navigator.of(ctx).pop();
            try {
              await shareReportCsvFile(controller, report);
            } catch (error) {
              if (context.mounted) _showError(context, error);
            }
          },
        ),
      ],
    ),
  );
}

void _showError(BuildContext context, Object error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(error.toString()),
      backgroundColor: Theme.of(context).colorScheme.error,
    ),
  );
}

class _ShareOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ShareOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: context.tint.sunken,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                Icon(icon, size: 21, color: context.scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: context.text.bodyMedium!.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        style: context.text.bodySmall!.copyWith(fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
