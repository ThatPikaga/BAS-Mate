import 'dart:convert';
import 'dart:typed_data';

import 'package:bas_mate/core/pdf.dart';
import 'package:bas_mate/core/reports.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every text operator in the page content as (x, baseline y, size, text).
/// Coordinates are PDF points with the origin at the bottom-left corner.
final _textOp = RegExp(
  r'BT /F\d ([\d.]+) Tf [\d.]+ g 1 0 0 1 ([\d.]+) ([\d.]+) Tm \((.*?)\) Tj ET',
);

List<({double x, double y, double size, String text})> textOps(
  Uint8List bytes,
) {
  return [
    for (final m in _textOp.allMatches(latin1.decode(bytes)))
      (
        size: double.parse(m.group(1)!),
        x: double.parse(m.group(2)!),
        y: double.parse(m.group(3)!),
        text: m
            .group(4)!
            .replaceAllMapped(RegExp(r'\\(.)'), (escaped) => escaped.group(1)!),
      ),
  ];
}

String mediaBox(Uint8List bytes) =>
    RegExp(r'/MediaBox \[([^\]]*)\]')
        .firstMatch(latin1.decode(bytes))!
        .group(1)!;

String pdfText(Uint8List bytes) {
  final raw = latin1.decode(bytes);
  final matches = RegExp(r'\((?:\\.|[^\\)])*\) Tj').allMatches(raw);
  return matches
      .map((m) {
        var text = m.group(0)!.substring(1, m.group(0)!.length - 4);
        text = text.replaceAll(r'\\', '\\');
        text = text.replaceAll(r'\(', '(');
        text = text.replaceAll(r'\)', ')');
        return text;
      })
      .join(' ');
}

void expectRealPdf(Uint8List bytes) {
  expect(latin1.decode(bytes.sublist(0, 8)), '%PDF-1.4');
  final text = latin1.decode(bytes);
  expect(text, contains('%%EOF'));
  expect(text, contains('startxref'));
  expect(text, contains('/Type /Catalog'));
  expect(text, contains('/Type /Page'));
}

void main() {
  const business = 'Test Bakery';
  const abn = '51824753556';

  group('Helvetica measurement', () {
    test('text widths use the standard AFM advance widths', () {
      // H 722 + e 556 + l 222 + l 222 + o 556 = 2278 / 1000 em
      expect(textWidth('Hello', size: 10), closeTo(22.78, 1e-9));
      // Bold W is 944, regular digits are 556 each.
      expect(textWidth('W', size: 10, bold: true), closeTo(9.44, 1e-9));
      // $ 556 + 1 556 + , 278 + 0 556 x3 = 3058 / 1000 em
      expect(textWidth(r'$1,000', size: 10), closeTo(30.58, 1e-9));
    });

    test('money in one column shares a right edge, whatever its width', () {
      final bytes = tablePdfBytes(
        title: 'Alignment',
        headers: const ['Name', 'Amount'],
        rows: const [
          ['Short', r'$1.00'],
          ['Longer', r'$1,234,567.89'],
          ['Total', r'$1,235,568.89'],
        ],
        widths: const [30, 12],
        rightCols: const {1},
      );
      final amounts = textOps(bytes).where((op) => op.text.startsWith(r'$'));
      expect(amounts, hasLength(3));
      final rightEdges = {
        for (final op in amounts)
          (op.x + textWidth(op.text, size: op.size)).toStringAsFixed(2),
      };
      expect(
        rightEdges,
        hasLength(1),
        reason: 'every amount ends at the same x',
      );
    });

    test('a long text cell wraps inside its column instead of overflowing', () {
      final note = List.filled(40, 'wrapping').join(' ');
      final bytes = tablePdfBytes(
        title: 'Wrap',
        headers: const ['Notes'],
        rows: [
          [note],
        ],
        widths: const [1],
      );
      final lines = textOps(bytes)
          .where((op) => op.text.startsWith('wrapping'));
      expect(lines.length, greaterThan(1));
      for (final op in lines) {
        expect(
          op.x + textWidth(op.text, size: op.size),
          lessThan(595 - 36 + 1),
        );
      }
    });
  });

  group('Grid layout', () {
    test('footer sits at the bottom edge with Page N of M', () {
      final bytes = basPdfBytes(
        businessName: business,
        abn: abn,
        fyEnd: 2024,
        values: const {'8A': 0.0, '8B': 0.0, '9': 0.0},
      );
      final footer = textOps(bytes)
          .firstWhere((op) => op.text == 'Page 1 of 1');
      expect(footer.y, lessThan(40), reason: 'footer is near the bottom');
      expect(
        footer.x + textWidth(footer.text, size: footer.size),
        closeTo(595 - 42, 0.01),
      );
    });

    test(
      'header is shaded and repeats on every page, totals are bold and shaded',
      () {
        final rows = [
          for (var i = 0; i < 90; i++)
            {
              'entry_date':
                  '2024-01-${(i % 28 + 1).toString().padLeft(2, '0')}',
              'income_category': 'Consulting Income',
              'income_type': 'Income with GST',
              'amount': 110.0 + i,
              'nett_gst': 100.0,
              'gst': 10.0,
              'notes': 'Note $i',
            },
        ];
        final bytes = recordsPdfBytes(
          kind: 'income',
          rows: rows,
          businessName: business,
          abn: abn,
          fyEnd: 2024,
        );
        final text = pdfText(bytes);
        final pages = RegExp(r'Page \d+ of (\d+)').firstMatch(text)!;
        final count = int.parse(pages.group(1)!);
        expect(count, greaterThan(1));
        expect(RegExp('Income with GST').allMatches(text), hasLength(count));
        expect(RegExp('Notes').allMatches(text), hasLength(count));
        final raw = latin1.decode(bytes);
        expect(raw, contains('0.880 g'), reason: 'header shading');
        expect(raw, contains('0.940 g'), reason: 'totals shading');
      },
    );

    test(
      'wide summaries switch to landscape only when portrait cannot fit them',
      () {
        final wide = tablePdfBytes(
          title: 'Wide',
          headers: ['Category', for (var i = 0; i < 12; i++) 'Col $i'],
          rows: [
            ['Something', for (var i = 0; i < 12; i++) r'$123,456,789.00'],
          ],
          widths: [30, for (var i = 0; i < 12; i++) 12],
          rightCols: {for (var i = 1; i <= 12; i++) i},
        );
        expect(mediaBox(wide), '0 0 842 595');

        final report = buildReport(
          kind: ReportKind.income,
          period: ReportPeriod.monthly,
          mode: ReportMode.inclusive,
          fyEnd: 2024,
          income: [
            {
              'entry_date': '2023-09-10',
              'income_category': 'Consulting Income',
              'income_type': 'Income with GST',
              'amount': 1100.0,
              'nett_gst': 1000.0,
              'gst': 100.0,
            },
          ],
          expenses: const [],
          wages: const [],
          categories: const [
            {'category': 'Consulting Income', 'category_type': 'INCOME'},
          ],
        );
        expect(
          mediaBox(
            reportPdfBytes(
              report,
              businessName: business,
              abn: abn,
              fyEnd: 2024,
            ),
          ),
          '0 0 595 842',
        );
      },
    );
  });

  group('Records PDFs', () {
    final incomeRows = [
      {
        'id': 2,
        'entry_date': '2023-09-10',
        'income_category': 'Consulting Income',
        'income_type': 'Income with GST',
        'amount': 1100.0,
        'nett_gst': 1000.0,
        'gst': 100.0,
        'notes': 'Invoice 42 (paid)',
      },
      {
        'id': 1,
        'entry_date': '2024-05-01',
        'income_category': 'Export Sales',
        'income_type': 'Export Income',
        'amount': 500.0,
        'nett_gst': 500.0,
        'gst': 0.0,
        'notes': 'Japan order',
      },
    ];

    test('filterRecordRows respects quarter and search', () {
      final filtered = filterRecordRows(
        kind: 'income',
        rows: incomeRows,
        fyEnd: 2024,
        quarter: 1,
        search: 'consult',
      );
      expect(filtered, hasLength(1));
      expect(filtered.single['income_category'], 'Consulting Income');

      final all = filterRecordRows(
        kind: 'income',
        rows: incomeRows,
        fyEnd: 2024,
      );
      expect(all.map((r) => r['id']).toList(), [1, 2]);
    });

    test('income PDF has header, columns, row, totals and footer', () {
      final rows = filterRecordRows(
        kind: 'income',
        rows: incomeRows,
        fyEnd: 2024,
        quarter: 1,
        search: 'consult',
      );
      final bytes = recordsPdfBytes(
        kind: 'income',
        rows: rows,
        businessName: business,
        abn: abn,
        fyEnd: 2024,
        quarter: 1,
        search: 'consult',
      );
      expectRealPdf(bytes);
      final text = pdfText(bytes);
      expect(text, contains('Income report'));
      expect(text, contains(business));
      expect(text, contains('ABN $abn'));
      expect(text, contains('FY 2023-24'));
      expect(text, contains('Q1'));
      expect(text, contains('Search: "consult"'));
      expect(text, contains('Income with GST'));
      expect(text, contains('GST-Free Income'));
      expect(text, contains('Export Income'));
      expect(text, contains('Income Total'));
      expect(text, contains('GST Received'));
      expect(text, contains('Notes'));
      expect(text, contains('2023-09-10'));
      expect(text, contains('Consulting Income'));
      expect(text, contains(r'$1,100.00'));
      expect(text, contains('Invoice 42 (paid)'));
      expect(text, contains('Total'));
      expect(text, contains(r'$100.00'));
      expect(text, contains('Page 1 of 1'));
      expect(text, isNot(contains('Export Sales')));
    });

    test('expenses PDF splits non-capital and capital and totals money', () {
      final bytes = recordsPdfBytes(
        kind: 'expenses',
        rows: [
          {
            'entry_date': '2023-08-15',
            'expense_category': 'Office Supplies',
            'expense_type': 'Non-Capital Expense',
            'amount': 220.0,
            'business_use': 100,
            'business_amount': 220.0,
            'nett_gst': 200.0,
            'gst': 20.0,
            'notes': 'Printer paper',
          },
          {
            'entry_date': '2023-09-01',
            'expense_category': 'Computer Equipment',
            'expense_type': 'Capital Expense',
            'amount': 1100.0,
            'business_use': 50,
            'business_amount': 550.0,
            'nett_gst': 1000.0,
            'gst': 100.0,
            'notes': 'Laptop',
          },
        ],
        businessName: business,
        abn: abn,
        fyEnd: 2024,
      );
      expectRealPdf(bytes);
      final text = pdfText(bytes);
      expect(text, contains('Expenses report'));
      expect(text, contains('Non-Capital'));
      expect(text, contains('Capital'));
      expect(text, contains('% Use'));
      expect(text, contains('Business Cost'));
      expect(text, contains('Net GST'));
      expect(text, contains('GST Paid'));
      expect(text, contains('Office Supplies'));
      expect(text, contains('Computer Equipment'));
      expect(text, contains(r'$220.00'));
      expect(text, contains(r'$1,100.00'));
      expect(text, contains('100%'));
      expect(text, contains('50%'));
      // totals: non-capital 220, capital 1100, business cost 770, net GST 1200, GST paid 120
      expect(text, contains(r'$770.00'));
      expect(text, contains(r'$1,200.00'));
      expect(text, contains(r'$120.00'));
    });

    test('wages PDF includes employee, withholding and super totals', () {
      final bytes = recordsPdfBytes(
        kind: 'wages',
        rows: [
          {
            'entry_date': '2023-08-01',
            'employee': 'Alex Smith',
            'wage': 2000.0,
            'withheld_type': 'PAYG Tax Withheld',
            'withheld': 400.0,
            'superannuation': 240.0,
            'notes': 'August pay',
          },
          {
            'entry_date': '2023-09-01',
            'employee': 'Sam Lee',
            'wage': 1000.0,
            'withheld_type': 'No withholding',
            'withheld': 0.0,
            'superannuation': 120.0,
            'notes': '',
          },
        ],
        businessName: business,
        abn: abn,
        fyEnd: 2024,
      );
      expectRealPdf(bytes);
      final text = pdfText(bytes);
      expect(text, contains('Wages report'));
      expect(text, contains('Employee'));
      expect(text, contains('Wage'));
      expect(text, contains('Withheld Type'));
      expect(text, contains('Withheld'));
      expect(text, contains('Superannuation'));
      expect(text, contains('Alex Smith'));
      expect(text, contains('PAYG Tax Withheld'));
      expect(text, contains(r'$3,000.00'));
      expect(text, contains(r'$400.00'));
      expect(text, contains(r'$360.00'));
      expect(text, contains('Total'));
    });

    test('long records lists break onto extra pages with footers', () {
      final rows = [
        for (var i = 0; i < 90; i++)
          {
            'entry_date': '2024-01-${(i % 28 + 1).toString().padLeft(2, '0')}',
            'income_category': 'Consulting Income',
            'income_type': 'Income with GST',
            'amount': 110.0 + i,
            'nett_gst': 100.0,
            'gst': 10.0,
            'notes':
                'A long note that wraps across lines even more text here $i',
          },
      ];
      final bytes = recordsPdfBytes(
        kind: 'income',
        rows: rows,
        businessName: business,
        abn: abn,
        fyEnd: 2024,
      );
      expectRealPdf(bytes);
      final text = pdfText(bytes);
      expect(text, contains('Page 1 of '));
      expect(RegExp(r'Page 2 of \d+').hasMatch(text), isTrue);
      expect(text, contains('Total'));
      expect(text, contains('Income report'));
    });

    test('the note never sits alone on a page without the totals row', () {
      for (var count = 1; count <= 200; count++) {
        final rows = [
          for (var i = 0; i < count; i++)
            {
              'id': i + 1,
              'entry_date':
                  '2024-01-${(i % 28 + 1).toString().padLeft(2, '0')}',
              'income_category': 'Consulting Income',
              'income_type': 'Income with GST',
              'amount': 110.0 + i,
              'nett_gst': 100.0,
              'gst': 10.0,
              'notes': 'Invoice ${i + 1}',
            },
        ];
        final ops = textOps(
          recordsPdfBytes(
            kind: 'income',
            rows: rows,
            businessName: business,
            abn: abn,
            fyEnd: 2024,
          ),
        );
        // Each page ends with its "Page N of M" footer, so the text drawn
        // before one footer is that page's body.
        var page = <String>[];
        for (final op in ops) {
          if (RegExp(r'^Page \d+ of \d+$').hasMatch(op.text)) {
            if (page.any((t) => t.startsWith('Generated from your own'))) {
              expect(page, contains('Total'), reason: '$count rows');
            }
            page = [];
          } else {
            page.add(op.text);
          }
        }
      }
    });
  });

  group('BAS PDF', () {
    test('includes title, ABN, period, fields, totals and disclaimer', () {
      final bytes = basPdfBytes(
        businessName: business,
        abn: abn,
        fyEnd: 2024,
        quarter: 3,
        values: const {
          'G1': 1100.0,
          'G2': 0.0,
          'G3': 0.0,
          '1A': 100.0,
          '1B': 20.0,
          'G10': 0.0,
          'G11': 220.0,
          'W1': 0.0,
          'W2': 0.0,
          'W3': 0.0,
          'W4': 0.0,
          'W5': 0.0,
          '8A': 100.0,
          '8B': 20.0,
          '9': 80.0,
        },
        options: const {'gst_option': 1},
        superAmount: 120.0,
        superRate: 0.12,
        checkedOn: '2026-12-28',
      );
      expectRealPdf(bytes);
      final text = pdfText(bytes);
      expect(text, contains('BAS - $business - FY 2023-24 - Q3 Jan-Mar'));
      expect(text, contains('ABN: $abn'));
      expect(text, contains('Period: Q3 Jan-Mar'));
      expect(text, contains('Options: gst_option: 1'));
      expect(text, contains('Total sales (G1)'));
      expect(text, contains('GST on sales (1A)'));
      expect(text, contains('Payment or refund (9)'));
      expect(text, contains(r'$1,100.00'));
      expect(text, contains(r'$80.00'));
      expect(text, contains(r'Superannuation estimate @ 12.0%: $120.00'));
      expect(text, contains('ABN checksum: valid'));
      expect(text, contains('Rules checked on: 2026-12-28'));
      expect(text, contains('RECONCILIATION'));
      expect(text, contains('Taxable sales (G1 - G2 - G3)'));
      expect(text, contains('This app does not lodge anything'));
      expect(text, contains('Page 1 of 1'));
    });

    test('annual BAS uses annual title and period', () {
      final bytes = basPdfBytes(
        businessName: business,
        abn: abn,
        fyEnd: 2024,
        values: const {'8A': 0.0, '8B': 0.0, '9': 0.0},
      );
      expectRealPdf(bytes);
      final text = pdfText(bytes);
      expect(text, contains('BAS - $business - FY 2023-24 - Annual summary'));
      expect(text, contains('Period: Annual'));
      expect(text, contains('ABN checksum: valid'));
    });
  });

  group('Reports PDF', () {
    test('includes title, subtitle, headers, rows, total and page numbers', () {
      final report = buildReport(
        kind: ReportKind.income,
        period: ReportPeriod.quarterly,
        mode: ReportMode.inclusive,
        fyEnd: 2024,
        income: [
          {
            'entry_date': '2023-09-10',
            'income_category': 'Consulting Income',
            'income_type': 'Income with GST',
            'amount': 1100.0,
            'nett_gst': 1000.0,
            'gst': 100.0,
          },
        ],
        expenses: const [],
        wages: const [],
        categories: const [
          {
            'category': 'Consulting Income',
            'category_type': 'INCOME',
            'includes_gst': 'TRUE',
          },
        ],
      );
      final bytes = reportPdfBytes(
        report,
        businessName: business,
        abn: abn,
        fyEnd: 2024,
      );
      expectRealPdf(bytes);
      final text = pdfText(bytes);
      expect(text, contains('Income Categories by Quarter Including GST'));
      expect(text, contains('$business  ABN $abn  FY 2023-24'));
      expect(text, contains('Income Category'));
      expect(text, contains('Consulting Income'));
      expect(text, contains(r'$1,100.00'));
      expect(text, contains('Total'));
      expect(text, contains(r'$1,100.00'));
      expect(text, contains('Page 1 of 1'));
    });

    test('profit and loss totals stay bold rows and render', () {
      final report = buildReport(
        kind: ReportKind.profitLoss,
        period: ReportPeriod.annual,
        mode: ReportMode.inclusive,
        fyEnd: 2024,
        income: [
          {
            'entry_date': '2023-09-10',
            'income_category': 'Consulting Income',
            'income_type': 'Income with GST',
            'amount': 1100.0,
            'nett_gst': 1000.0,
            'gst': 100.0,
          },
        ],
        expenses: [
          {
            'entry_date': '2023-09-11',
            'expense_category': 'Office Supplies',
            'expense_type': 'Non-Capital Expense',
            'amount': 220.0,
            'business_use': 100,
            'business_amount': 220.0,
            'nett_gst': 200.0,
            'gst': 20.0,
          },
        ],
        wages: const [],
        categories: const [
          {'category': 'Consulting Income', 'category_type': 'INCOME'},
          {'category': 'Office Supplies', 'category_type': 'EXPENSE'},
        ],
      );
      final bytes = reportPdfBytes(
        report,
        businessName: business,
        abn: abn,
        fyEnd: 2024,
      );
      expectRealPdf(bytes);
      final text = pdfText(bytes);
      expect(text, contains('Profit and Loss Report'));
      expect(text, contains('Total Income'));
      expect(text, contains('Total Expenses'));
      expect(text, contains('Net Profit / Loss'));
      expect(text, contains(r'$1,000.00'));
      expect(text, contains(r'$200.00'));
      expect(text, contains(r'$800.00'));
    });
  });
}
