/// Minimal dependency-free PDF writer (PDF 1.4, Helvetica).
///
/// Ported from the desktop OpenAusBAS `pdf.py` so BAS summaries, records lists
/// and report tables export as real PDF bytes on Android and in the browser
/// without any platform plugin or network dependency.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'abn.dart';
import 'bas.dart' as bas;
import 'money.dart';
import 'reports.dart';
import 'rules.dart';

const double _pageW = 595.0; // A4 points
const double _pageH = 842.0;
const double _mLeft = 42.0;
const double _mRight = 42.0;
const double _mTop = 48.0;
const double _mBottom = 46.0;

const Map<String, String> _winAnsi = {
  '\u2013': '-',
  '\u2014': '-',
  '\u2018': "'",
  '\u2019': "'",
  '\u201c': '"',
  '\u201d': '"',
  '\u2022': '*',
  '\u2713': 'v',
  '\u2717': 'x',
  '\u2192': '->',
  '\u2264': '<=',
  '\u2265': '>=',
  '\u00d7': 'x',
  '\u00f7': '/',
  '\u2026': '...',
  '\u00a0': ' ',
};

String _pdfEscape(Object? value) {
  var s = value?.toString() ?? '';
  _winAnsi.forEach((key, replacement) {
    s = s.replaceAll(key, replacement);
  });
  s = s.replaceAll('\r', ' ').replaceAll('\n', ' ');
  final out = StringBuffer();
  for (final rune in s.runes) {
    if (rune == 0x5c) {
      out.write(r'\\');
    } else if (rune == 0x28) {
      out.write(r'\(');
    } else if (rune == 0x29) {
      out.write(r'\)');
    } else if (rune > 255 || rune < 32) {
      out.write('?');
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}

double _textWidth(String s, double size) {
  var width = 0.0;
  for (final rune in s.runes) {
    final c = String.fromCharCode(rune);
    if (c == ' ') {
      width += 0.278;
    } else if (c == '.' || c == ',' || c == "'") {
      width += 0.278;
    } else if (c == '(' || c == ')' || c == '-' || c == r'$') {
      width += 0.333;
    } else if (RegExp(r'[0-9]').hasMatch(c)) {
      width += 0.556;
    } else if (c.toUpperCase() == c && c.toLowerCase() != c) {
      width += 0.667;
    } else {
      width += 0.5;
    }
  }
  return width * size;
}

class _Pdf {
  final List<List<String>> pages = [];
  String title = '';

  void newPage() => pages.add([]);

  void _add(String op) {
    if (pages.isEmpty) newPage();
    pages.last.add(op);
  }

  String _textOp(
    double x,
    double yPdf,
    String text, {
    double size = 10,
    bool bold = false,
    double gray = 0,
  }) {
    final font = bold ? 'F2' : 'F1';
    return 'BT /$font ${size.toStringAsFixed(1)} Tf '
        '${gray.toStringAsFixed(3)} g 1 0 0 1 '
        '${x.toStringAsFixed(2)} ${yPdf.toStringAsFixed(2)} Tm '
        '(${_pdfEscape(text)}) Tj ET';
  }

  void text(
    double x,
    double yTop,
    String text, {
    double size = 10,
    bool bold = false,
    double gray = 0,
  }) {
    _add(_textOp(x, _pageH - yTop, text, size: size, bold: bold, gray: gray));
  }

  void textRight(
    double xRight,
    double yTop,
    String content, {
    double size = 10,
    bool bold = false,
    double gray = 0,
  }) {
    final width = _textWidth(content, size);
    text(xRight - width, yTop, content, size: size, bold: bold, gray: gray);
  }

  void line(
    double x1,
    double y1Top,
    double x2,
    double y2Top, {
    double width = 0.5,
    double gray = 0.55,
  }) {
    _add(
      '${gray.toStringAsFixed(3)} G ${width.toStringAsFixed(2)} w '
      '${x1.toStringAsFixed(2)} ${(_pageH - y1Top).toStringAsFixed(2)} m '
      '${x2.toStringAsFixed(2)} ${(_pageH - y2Top).toStringAsFixed(2)} l S',
    );
  }

  void finish(String documentTitle) {
    title = documentTitle;
    final n = pages.length;
    const footerY = 26.0; // PDF points from the bottom edge
    for (var i = 0; i < pages.length; i++) {
      pages[i]
        ..add(
          '0.800 G 0.35 w ${_mLeft.toStringAsFixed(2)} '
          '${(footerY + 10).toStringAsFixed(2)} m '
          '${(_pageW - _mRight).toStringAsFixed(2)} '
          '${(footerY + 10).toStringAsFixed(2)} l S',
        )
        ..add(_textOp(_mLeft, footerY, documentTitle, size: 7.5, gray: 0.5))
        ..add(
          _textOp(
            _pageW - _mRight - _textWidth('Page ${i + 1} of $n', 7.5),
            footerY,
            'Page ${i + 1} of $n',
            size: 7.5,
            gray: 0.5,
          ),
        );
    }
  }

  Uint8List build() {
    if (pages.isEmpty) newPage();
    final n = pages.length;
    final f1 = 3 + 2 * n;
    final f2 = 4 + 2 * n;
    final infoNum = 5 + 2 * n;
    final objs = <int, List<int>>{};
    final kids = <int>[];

    List<int> bytes(String text) => latin1.encode(text);

    for (var i = 0; i < n; i++) {
      final pid = 3 + 2 * i;
      final cid = 4 + 2 * i;
      kids.add(pid);
      final content = latin1.encode(pages[i].join('\n'));
      objs[cid] = <int>[
        ...bytes('<< /Length ${content.length} >>\nstream\n'),
        ...content,
        ...bytes('\nendstream'),
      ];
      objs[pid] = bytes(
        '<< /Type /Page /Parent 2 0 R '
        '/MediaBox [0 0 ${_pageW.toStringAsFixed(0)} ${_pageH.toStringAsFixed(0)}] '
        '/Resources << /Font << /F1 $f1 0 R /F2 $f2 0 R >> >> '
        '/Contents $cid 0 R >>',
      );
    }
    objs[1] = bytes('<< /Type /Catalog /Pages 2 0 R >>');
    objs[2] = bytes(
      '<< /Type /Pages /Kids [${kids.map((k) => '$k 0 R').join(' ')}] '
      '/Count $n >>',
    );
    objs[f1] = bytes(
      '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica '
      '/Encoding /WinAnsiEncoding >>',
    );
    objs[f2] = bytes(
      '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold '
      '/Encoding /WinAnsiEncoding >>',
    );
    final now = DateTime.now().toUtc();
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp =
        'D:${now.year}${two(now.month)}${two(now.day)}'
        '${two(now.hour)}${two(now.minute)}${two(now.second)}Z';
    objs[infoNum] = latin1.encode(
      '<< /Title (${_pdfEscape(title)}) /Author (OpenAusBAS) '
      '/Creator (OpenAusBAS 0.6.0) /CreationDate ($stamp) >>',
    );

    final out = <int>[];
    void writeText(String text) => out.addAll(latin1.encode(text));
    void writeBytes(List<int> data) => out.addAll(data);

    out.addAll(<int>[0x25, 0x50, 0x44, 0x46, 0x2d, 0x31, 0x2e, 0x34, 0x0a]);
    out.addAll(<int>[0x25, 0xe2, 0xe3, 0xcf, 0xd3, 0x0a]);
    final offsets = <int, int>{};
    final sorted = objs.keys.toList()..sort();
    for (final num in sorted) {
      offsets[num] = out.length;
      writeText('$num 0 obj\n');
      writeBytes(objs[num]!);
      writeText('\nendobj\n');
    }
    final xrefPos = out.length;
    final maxNum = sorted.isEmpty ? 0 : sorted.last;
    writeText('xref\n0 ${maxNum + 1}\n');
    writeText('0000000000 65535 f \n');
    for (var num = 1; num <= maxNum; num++) {
      final offset = offsets[num];
      if (offset != null) {
        writeText('${offset.toString().padLeft(10, '0')} 00000 n \n');
      } else {
        writeText('0000000000 65535 f \n');
      }
    }
    writeText(
      'trailer\n<< /Size ${maxNum + 1} /Root 1 0 R /Info $infoNum 0 R >>\n'
      'startxref\n$xrefPos\n%%EOF\n',
    );
    return Uint8List.fromList(out);
  }
}

class _Cursor {
  final _Pdf pdf;
  double y = _mTop;

  _Cursor(this.pdf) {
    pdf.newPage();
  }

  void newPage() {
    pdf.newPage();
    y = _mTop;
  }

  void ensure(double height) {
    if (y + height > _pageH - _mBottom) newPage();
  }
}

List<String> _wrap(String text, int widthChars) {
  final source = text.replaceAll('\n', ' ');
  final limit = widthChars < 1 ? 1 : widthChars;
  if (source.length <= limit) return [source];
  final out = <String>[];
  var cur = '';
  for (var word in source.split(' ')) {
    while (word.length > limit) {
      if (cur.isNotEmpty) {
        out.add(cur);
        cur = '';
      }
      out.add(word.substring(0, limit));
      word = word.substring(limit);
    }
    if (cur.isEmpty) {
      cur = word;
    } else if (cur.length + word.length + 1 > limit) {
      out.add(cur);
      cur = word;
    } else {
      cur = '$cur $word';
    }
  }
  if (cur.isNotEmpty) out.add(cur);
  return out.isEmpty ? [''] : out;
}

String _fmtMoney(num value) => money(roundCents(value));

String _moneyOrBlank(num value) => _fmtMoney(value);

// ---------------------------------------------------------------------------
// Generic table (Reports, Records lists)
// ---------------------------------------------------------------------------

Uint8List tablePdfBytes({
  required String title,
  String subtitle = '',
  required List<String> headers,
  required List<List<String>> rows,
  required List<double> widths,
  Set<int> rightCols = const {},
  Set<int> boldRows = const {},
  String? note,
  double margin = 36.0,
}) {
  final pdf = _Pdf();
  final c = _Cursor(pdf);
  final usable = _pageW - margin * 2;
  final totalW = widths.fold<double>(0, (sum, w) => sum + w);
  final xs = <double>[margin];
  for (final w in widths) {
    xs.add(xs.last + (totalW == 0 ? 0 : usable * w / totalW));
  }

  c.pdf.text(margin, c.y, title, size: 14, bold: true);
  c.y += 17;
  if (subtitle.isNotEmpty) {
    c.pdf.text(margin, c.y, subtitle, size: 9, gray: 0.3);
    c.y += 14;
  }
  c.y += 4;
  c.pdf.line(margin, c.y, _pageW - margin, c.y);
  c.y += 12;

  double drawHead() {
    var maxLines = 1;
    final cells = <List<String>>[];
    for (var i = 0; i < headers.length; i++) {
      final chars = ((xs[i + 1] - xs[i] - 4) / 3.2).floor().clamp(4, 999);
      final lines = _wrap(headers[i], chars);
      cells.add(lines);
      if (lines.length > maxLines) maxLines = lines.length;
    }
    for (var i = 0; i < cells.length; i++) {
      for (var j = 0; j < cells[i].length; j++) {
        final yy = c.y + j * 8;
        if (rightCols.contains(i)) {
          c.pdf.textRight(
            xs[i + 1] - 4,
            yy,
            cells[i][j],
            size: 7.5,
            bold: true,
            gray: 0.2,
          );
        } else {
          c.pdf.text(
            xs[i] + 2,
            yy,
            cells[i][j],
            size: 7.5,
            bold: true,
            gray: 0.2,
          );
        }
      }
    }
    c.y += (maxLines - 1) * 8 + 7;
    c.pdf.line(margin, c.y, _pageW - margin, c.y, width: 0.35, gray: 0.7);
    c.y += 10;
    return (maxLines - 1) * 8 + 17;
  }

  final headHeight = drawHead();
  for (var r = 0; r < rows.length; r++) {
    final row = rows[r];
    final bold = boldRows.contains(r);
    final cells = <String>[
      for (var i = 0; i < headers.length; i++)
        i < row.length ? row[i].toString() : '',
    ];
    final wrapped = <List<String>>[];
    var maxLines = 1;
    for (var i = 0; i < cells.length; i++) {
      final chars = ((xs[i + 1] - xs[i] - 4) / 3.2).floor().clamp(4, 999);
      var lines = _wrap(cells[i], chars);
      if (lines.length > 3) {
        lines = lines.sublist(0, 3);
        lines[2] =
            '${lines[2].substring(0, lines[2].length > 3 ? lines[2].length - 3 : 0)}...';
      }
      wrapped.add(lines);
      if (lines.length > maxLines) maxLines = lines.length;
    }
    final rowHeight = 10.0 + (maxLines - 1) * 8;
    if (c.y + rowHeight + headHeight > _pageH - _mBottom) {
      c.newPage();
      drawHead();
    }
    for (var i = 0; i < wrapped.length; i++) {
      for (var j = 0; j < wrapped[i].length; j++) {
        final yy = c.y + j * 8;
        if (rightCols.contains(i)) {
          c.pdf.textRight(
            xs[i + 1] - 4,
            yy,
            wrapped[i][j],
            size: 7.5,
            bold: bold,
          );
        } else {
          c.pdf.text(xs[i] + 2, yy, wrapped[i][j], size: 7.5, bold: bold);
        }
      }
    }
    c.y += rowHeight;
    c.pdf.line(
      margin,
      c.y - 4,
      _pageW - margin,
      c.y - 4,
      width: 0.2,
      gray: 0.88,
    );
  }

  if (note != null && note.isNotEmpty) {
    c.y += 10;
    for (final para in _wrap(note, 118)) {
      c.ensure(11);
      c.pdf.text(margin, c.y, para, size: 7.5, gray: 0.45);
      c.y += 10;
    }
  }

  pdf.finish(title);
  return pdf.build();
}

// ---------------------------------------------------------------------------
// BAS summary PDF
// ---------------------------------------------------------------------------

Uint8List basPdfBytes({
  required String businessName,
  required String abn,
  required int fyEnd,
  int? quarter,
  required Map<String, double> values,
  Map<String, double>? options,
  double? superAmount,
  double? superRate,
  String checkedOn = '',
  String? note,
}) {
  final pdf = _Pdf();
  final c = _Cursor(pdf);
  final fy = fyLabel(fyEnd);
  final period = quarter == null ? 'Annual' : bas.quarterNames[quarter]!;
  var title = 'BAS - $businessName - FY $fy';
  title += quarter == null
      ? ' - Annual summary'
      : ' - ${bas.quarterNames[quarter]!.replaceAll('\u2013', '-')}';

  c.pdf.text(_mLeft, c.y, title, size: 15, bold: true);
  c.y += 20;
  c.pdf.text(
    _mLeft,
    c.y,
    'ABN: ${abn.trim().isEmpty ? 'n/a' : abn.trim()}',
    size: 9.5,
    gray: 0.25,
  );
  c.pdf.textRight(
    _pageW - _mRight,
    c.y,
    'Period: $period',
    size: 9,
    gray: 0.35,
  );
  c.y += 14;
  if (options != null && options.isNotEmpty) {
    final keys = options.keys.toList()..sort();
    final opt = keys
        .map((k) {
          final value = options[k]!;
          final formatted = value == value.roundToDouble()
              ? value.toStringAsFixed(0)
              : value.toStringAsFixed(2);
          return '$k: $formatted';
        })
        .join(', ');
    c.pdf.text(_mLeft, c.y, 'Options: $opt', size: 9, gray: 0.35);
    c.y += 13;
  }
  c.y += 3;
  c.pdf.line(_mLeft, c.y, _pageW - _mRight, c.y);
  c.y += 16;

  const groups = <(String, List<String>)>[
    ('GST', ['G1', 'G2', 'G3', '1A', '1B', 'G10', 'G11']),
    ('PAYG and wages', ['W1', 'W2', 'W3', 'W4', 'W5']),
    (
      'Other',
      ['5A', '5B', '6A', '6B', '7', '1C', '1D', '1E', '1F', '7C', '7D'],
    ),
    ('Totals', ['8A', '8B', '9']),
  ];
  final xVal = _pageW - _mRight - 6;
  for (final group in groups) {
    c.ensure(30);
    c.pdf.text(
      _mLeft,
      c.y,
      group.$1.toUpperCase(),
      size: 9,
      bold: true,
      gray: 0.35,
    );
    c.y += 13;
    for (final key in group.$2) {
      final value = values[key] ?? 0.0;
      if (value.abs() < 1e-9 && !const ['8A', '8B', '9'].contains(key)) {
        continue;
      }
      c.ensure(16);
      final label = bas.basLabels[key] ?? key;
      c.pdf.text(_mLeft + 6, c.y, '$label ($key)', size: 10);
      c.pdf.textRight(xVal, c.y, _fmtMoney(value), size: 10, bold: key == '9');
      c.pdf.line(
        _mLeft,
        c.y + 5,
        _pageW - _mRight,
        c.y + 5,
        width: 0.25,
        gray: 0.85,
      );
      c.y += 16;
    }
    c.y += 6;
  }

  if (superAmount != null && superRate != null) {
    c.ensure(24);
    c.pdf.text(
      _mLeft,
      c.y,
      'Superannuation estimate @ ${(superRate * 100).toStringAsFixed(1)}%: '
      '${_fmtMoney(superAmount)}',
      size: 9.5,
      gray: 0.25,
    );
    c.y += 16;
  }

  final status = validAbn(abn) ? 'valid' : 'INVALID - check digits';
  c.ensure(12);
  c.pdf.text(_mLeft, c.y, 'ABN checksum: $status', size: 8, gray: 0.4);
  c.y += 10;

  c.ensure(12);
  c.pdf.text(
    _mLeft,
    c.y,
    'Rules checked on: ${checkedOn.isEmpty ? 'bundled' : checkedOn}',
    size: 8,
    gray: 0.45,
  );
  c.y += 12;

  c.ensure(18);
  c.pdf.text(_mLeft, c.y, 'RECONCILIATION', size: 9, bold: true, gray: 0.35);
  c.y += 13;
  final taxable =
      (values['G1'] ?? 0) - (values['G2'] ?? 0) - (values['G3'] ?? 0);
  final purchases = (values['G10'] ?? 0) + (values['G11'] ?? 0);
  for (final entry in <(String, double)>[
    ('Taxable sales (G1 - G2 - G3)', taxable),
    ('Total purchases (G10 + G11)', purchases),
  ]) {
    c.ensure(16);
    c.pdf.text(_mLeft + 6, c.y, entry.$1, size: 10);
    c.pdf.textRight(_pageW - _mRight - 6, c.y, _fmtMoney(entry.$2), size: 10);
    c.y += 16;
  }

  c.y += 8;
  const defaultNote =
      'Generated from your own .qbs data and the rate table in rules.json. '
      'This app does not lodge anything. Check every figure against the ATO or '
      'your accountant before submitting a BAS. Not financial advice.';
  for (final para in _wrap(note ?? defaultNote, 105)) {
    c.ensure(12);
    c.pdf.text(_mLeft, c.y, para, size: 8, gray: 0.45);
    c.y += 11;
  }

  pdf.finish(title);
  return pdf.build();
}

// ---------------------------------------------------------------------------
// Records list PDFs (Income / Expenses / Wages)
// ---------------------------------------------------------------------------

const List<String> _incomePdfHead = [
  'Date',
  'Category',
  'Income with GST',
  'GST-Free Income',
  'Export Income',
  'Income Total',
  'Income Net',
  'GST Received',
  'Notes',
];
const List<String> _expensePdfHead = [
  'Date',
  'Category',
  'Non-Capital',
  'Capital',
  '% Use',
  'Business Cost',
  'Net GST',
  'GST Paid',
  'Notes',
];
const List<String> _wagesPdfHead = [
  'Date',
  'Employee',
  'Wage',
  'Withheld Type',
  'Withheld',
  'Superannuation',
  'Notes',
];

Uint8List recordsPdfBytes({
  required String kind,
  required List<Map<String, Object?>> rows,
  required String businessName,
  required String abn,
  required int fyEnd,
  int? quarter,
  String search = '',
}) {
  final fy = fyLabel(fyEnd);
  final titleKind = kind.isEmpty
      ? kind
      : kind[0].toUpperCase() + kind.substring(1);
  final title = '$titleKind report';
  final period = quarter == null
      ? 'All year'
      : '${bas.quarterShort[quarter]} ${bas.quarterMonths[quarter]}';
  final abnText = abn.trim().isEmpty ? 'n/a' : abn.trim();
  var subtitle = '$businessName  ABN $abnText  FY $fy  $period';
  if (search.trim().isNotEmpty) {
    subtitle += '  Search: "${search.trim()}"';
  }

  final List<String> headers;
  final List<double> widths;
  final Set<int> rightCols;
  final List<List<String>> outRows = [];
  final List<double> totals = [];

  switch (kind) {
    case 'income':
      headers = _incomePdfHead;
      widths = const [11, 16, 12, 12, 11, 11, 11, 11, 22];
      rightCols = const {2, 3, 4, 5, 6, 7};
      totals.addAll(List<double>.filled(6, 0));
      for (final r in rows) {
        final type = (r['income_type'] ?? '').toString().toLowerCase();
        final amount = asDouble(r['amount']);
        final withGst = type.contains('with gst') ? amount : 0.0;
        final free = (type.contains('gst-free') || type.contains('gst free'))
            ? amount
            : 0.0;
        final export = type.contains('export') ? amount : 0.0;
        final values = <double>[
          withGst,
          free,
          export,
          amount,
          asDouble(r['nett_gst']),
          asDouble(r['gst']),
        ];
        for (var i = 0; i < values.length; i++) {
          totals[i] += roundCents(values[i]);
        }
        outRows.add([
          (r['entry_date'] ?? '').toString(),
          (r['income_category'] ?? '').toString(),
          _moneyOrBlank(values[0]),
          _moneyOrBlank(values[1]),
          _moneyOrBlank(values[2]),
          _moneyOrBlank(values[3]),
          _moneyOrBlank(values[4]),
          _moneyOrBlank(values[5]),
          (r['notes'] ?? '').toString(),
        ]);
      }
    case 'expenses':
      headers = _expensePdfHead;
      widths = const [11, 17, 11, 10, 7, 12, 10, 10, 22];
      rightCols = const {2, 3, 5, 6, 7};
      totals.addAll(List<double>.filled(5, 0));
      for (final r in rows) {
        final type = (r['expense_type'] ?? '').toString().toLowerCase();
        final amount = asDouble(r['amount']);
        final isCapital =
            type.contains('capital') &&
            !type.contains('non-capital') &&
            !type.contains('non capital');
        final nonCapital = isCapital ? 0.0 : amount;
        final capital = isCapital ? amount : 0.0;
        final businessCost = asDouble(r['business_amount']);
        final netGst = asDouble(r['nett_gst']);
        final gstPaid = asDouble(r['gst']);
        final values = <double>[
          nonCapital,
          capital,
          businessCost,
          netGst,
          gstPaid,
        ];
        for (var i = 0; i < values.length; i++) {
          totals[i] += roundCents(values[i]);
        }
        outRows.add([
          (r['entry_date'] ?? '').toString(),
          (r['expense_category'] ?? '').toString(),
          _moneyOrBlank(nonCapital),
          _moneyOrBlank(capital),
          '${asInt(r['business_use'], 100)}%',
          _moneyOrBlank(businessCost),
          _moneyOrBlank(netGst),
          _moneyOrBlank(gstPaid),
          (r['notes'] ?? '').toString(),
        ]);
      }
    case 'wages':
      headers = _wagesPdfHead;
      widths = const [12, 18, 12, 16, 12, 14, 22];
      rightCols = const {2, 4, 5};
      totals.addAll(List<double>.filled(3, 0));
      for (final r in rows) {
        final wage = asDouble(r['wage']);
        final withheld = asDouble(r['withheld']);
        final superannuation = asDouble(r['superannuation']);
        final values = <double>[wage, withheld, superannuation];
        for (var i = 0; i < values.length; i++) {
          totals[i] += roundCents(values[i]);
        }
        outRows.add([
          (r['entry_date'] ?? '').toString(),
          (r['employee'] ?? '').toString(),
          _moneyOrBlank(wage),
          (r['withheld_type'] ?? '').toString(),
          _moneyOrBlank(withheld),
          _moneyOrBlank(superannuation),
          (r['notes'] ?? '').toString(),
        ]);
      }
    default:
      throw ArgumentError('unknown PDF kind $kind');
  }

  final totalRow = List<String>.filled(headers.length, '');
  totalRow[0] = 'Total';
  var ti = 0;
  for (var i = 0; i < headers.length; i++) {
    if (rightCols.contains(i)) {
      totalRow[i] = _fmtMoney(totals[ti++]);
    }
  }
  outRows.add(totalRow);

  return tablePdfBytes(
    title: title,
    subtitle: subtitle,
    headers: headers,
    rows: outRows,
    widths: widths,
    rightCols: rightCols,
    boldRows: {outRows.length - 1},
    note: 'Generated from your own .qbs data. Not financial advice.',
  );
}

// ---------------------------------------------------------------------------
// Reports PDF
// ---------------------------------------------------------------------------

Uint8List reportPdfBytes(
  ReportResult report, {
  required String businessName,
  required String abn,
  required int fyEnd,
}) {
  final abnText = abn.trim().isEmpty ? 'n/a' : abn.trim();
  final subtitle = '$businessName  ABN $abnText  FY ${fyLabel(fyEnd)}';
  final rows = <List<String>>[
    for (final row in report.rows) List<String>.from(row),
  ];
  final bold = <int>{...report.boldRows};
  final grid = report.grid;
  if (grid != null && grid.isNotEmpty) {
    final columns = report.headers.length - 1;
    if (columns > 0) {
      final sums = List<double>.filled(columns, 0);
      for (final values in grid.values) {
        for (var i = 0; i < columns && i < values.length; i++) {
          sums[i] += values[i];
        }
      }
      rows.add([
        'Total',
        for (final value in sums) value.abs() > 1e-9 ? _fmtMoney(value) : '-',
      ]);
      bold.add(rows.length - 1);
    }
  }
  final widths = <double>[
    28,
    for (var i = 1; i < report.headers.length; i++) 12,
  ];
  return tablePdfBytes(
    title: report.title,
    subtitle: subtitle,
    headers: report.headers,
    rows: rows,
    widths: widths,
    rightCols: {for (var i = 1; i < report.headers.length; i++) i},
    boldRows: bold,
    note: 'Generated from your own .qbs data. Not financial advice.',
  );
}
