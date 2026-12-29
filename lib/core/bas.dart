/// Australian BAS calculation, ported from the desktop OpenAusBAS rules.
///
/// Label meanings (ATO standard BAS):
///   G1  Total sales            G2  Export sales         G3  Other GST-free sales
///   1A  GST on sales           1B  GST on purchases
///   G10 Capital purchases      G11 Non-capital purchases
///   W1  Total salary & wages   W2  Amounts withheld from W1
///   W3  Other amounts withheld W4  Withheld, no ABN quoted
///   W5  Total withheld (W2+W3+W4)
///   5A  PAYG income tax instalment      5B  Credit from PAYG variation
///   6A  FBT instalment                  6B  Credit from FBT variation
///   7   Deferred company instalment
///   1C  Wine equalisation tax           1D  WET refundable
///   1E  Luxury car tax                  1F  LCT refundable
///   7C  Fuel tax credit over-claim      7D  Fuel tax credit
///   8A  Amounts you owe                 8B  Amounts the ATO owes
///   9   Payment or refund (8A - 8B; negative = refund)
library;

import 'money.dart';
import 'rules.dart';

const Map<int, String> quarterNames = {
  1: 'Q1 Jul–Sep',
  2: 'Q2 Oct–Dec',
  3: 'Q3 Jan–Mar',
  4: 'Q4 Apr–Jun',
};

const Map<int, String> quarterShort = {1: 'Q1', 2: 'Q2', 3: 'Q3', 4: 'Q4'};

const Map<int, String> quarterMonths = {
  1: 'Jul–Sep',
  2: 'Oct–Dec',
  3: 'Jan–Mar',
  4: 'Apr–Jun',
};

/// Extras labels that are amounts (as opposed to per-quarter options).
const List<String> extraFields = [
  '1C',
  '1D',
  '1E',
  '1F',
  '5A',
  '5B',
  '6A',
  '6B',
  '7',
  '7C',
  '7D',
  'G21',
  'G22',
  'G23',
  'G24',
  'T1',
  'T2',
  'T3',
  'T4',
  'T4a',
  'T7',
  'T8',
  'T9',
  'T11',
];

const List<String> fieldKeys = [
  'G1',
  'G2',
  'G3',
  'G10',
  'G11',
  '1A',
  '1B',
  'W1',
  'W2',
  'W3',
  'W4',
  'W5',
  ...extraFields,
  '8A',
  '8B',
  '9',
];

const List<String> payableKeys = [
  '1A',
  'W5',
  '5A',
  '6A',
  '7',
  '1C',
  '1E',
  '7C',
];
const List<String> receivableKeys = ['1B', '5B', '6B', '1D', '1F', '7D'];

const Map<String, String> basLabels = {
  'G1': 'Total sales',
  'G2': 'Export sales',
  'G3': 'Other GST-free sales',
  'G10': 'Capital purchases',
  'G11': 'Non-capital purchases',
  '1A': 'GST on sales',
  '1B': 'GST on purchases',
  'W1': 'Total salary and wages',
  'W2': 'Amounts withheld from W1',
  'W3': 'Other amounts withheld',
  'W4': 'Withheld, no ABN quoted',
  'W5': 'Total withheld',
  '5A': 'PAYG instalment',
  '5B': 'Credit from PAYG variation',
  '6A': 'FBT instalment',
  '6B': 'Credit from FBT variation',
  '7': 'Deferred company instalment',
  '1C': 'Wine equalisation tax',
  '1D': 'WET refundable',
  '1E': 'Luxury car tax',
  '1F': 'LCT refundable',
  '7C': 'Fuel tax credit over-claim',
  '7D': 'Fuel tax credit',
  '8A': 'Amounts you owe the ATO',
  '8B': 'Amounts the ATO owes you',
  '9': 'Payment or refund',
};

/// Groups used by the BAS screen. `other` labels only show when they matter.
class BasGroup {
  final String title;
  final String caption;
  final List<String> keys;
  const BasGroup(this.title, this.caption, this.keys);
}

const List<BasGroup> basGroups = [
  BasGroup('Sales', 'What you sold this quarter', ['G1', 'G2', 'G3', '1A']),
  BasGroup('Purchases', 'What you bought, and the GST', ['G10', 'G11', '1B']),
  BasGroup('PAYG withholding', 'Wages and amounts withheld', [
    'W1',
    'W2',
    'W3',
    'W4',
    'W5',
    '5A',
  ]),
];

const List<String> otherLabelKeys = [
  '1C',
  '1D',
  '1E',
  '1F',
  '6A',
  '6B',
  '7',
  '7C',
  '7D',
  '5B',
];

const List<String> _monthNames = [
  'jan',
  'feb',
  'mar',
  'apr',
  'may',
  'jun',
  'jul',
  'aug',
  'sep',
  'oct',
  'nov',
  'dec',
];

/// Parses ISO and common Australian date formats. Returns null if unparseable.
DateTime? parseLooseDate(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return DateTime(value.year, value.month, value.day);
  final s = value.toString().trim();
  if (s.isEmpty) return null;

  // Fast path for ISO timestamps and ISO dates.
  final iso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch(s);
  if (iso != null) {
    return _validDate(
      int.parse(iso.group(1)!),
      int.parse(iso.group(2)!),
      int.parse(iso.group(3)!),
    );
  }
  final au = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(s);
  if (au != null) {
    return _validDate(
      int.parse(au.group(3)!),
      int.parse(au.group(2)!),
      int.parse(au.group(1)!),
    );
  }
  final dash = RegExp(r'^(\d{1,2})-(\d{1,2})-(\d{4})$').firstMatch(s);
  if (dash != null) {
    return _validDate(
      int.parse(dash.group(3)!),
      int.parse(dash.group(2)!),
      int.parse(dash.group(1)!),
    );
  }
  final slashYear = RegExp(r'^(\d{4})/(\d{1,2})/(\d{1,2})$').firstMatch(s);
  if (slashYear != null) {
    return _validDate(
      int.parse(slashYear.group(1)!),
      int.parse(slashYear.group(2)!),
      int.parse(slashYear.group(3)!),
    );
  }
  final named = RegExp(r'^(\d{1,2})\s+([A-Za-z]+)\s+(\d{4})$').firstMatch(s);
  if (named != null) {
    final month = _monthNames.indexOf(
      named.group(2)!.toLowerCase().substring(0, 3),
    );
    if (month >= 0) {
      return _validDate(
        int.parse(named.group(3)!),
        month + 1,
        int.parse(named.group(1)!),
      );
    }
  }
  final compact = RegExp(r'^(\d{4})(\d{2})(\d{2})$').firstMatch(s);
  if (compact != null) {
    return _validDate(
      int.parse(compact.group(1)!),
      int.parse(compact.group(2)!),
      int.parse(compact.group(3)!),
    );
  }

  // Last resort: let Dart try the canonical format.
  final parsed = DateTime.tryParse(s.length > 10 ? s.substring(0, 10) : s);
  if (parsed != null) {
    return DateTime(parsed.year, parsed.month, parsed.day);
  }
  return null;
}

DateTime? _validDate(int year, int month, int day) {
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}

/// Quarter 1..4 of the financial year ending [fyEnd], or null if out of range.
int? quarterOf(Object? dateValue, int fyEnd) {
  final date = dateValue is DateTime
      ? DateTime(dateValue.year, dateValue.month, dateValue.day)
      : parseLooseDate(dateValue);
  if (date == null) return null;
  final startYear = fyEnd - 1;
  if (date.month >= 7) {
    if (date.year != startYear) return null;
    return date.month <= 9 ? 1 : 2;
  }
  if (date.year != fyEnd) return null;
  return date.month <= 3 ? 3 : 4;
}

String isoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

double _f(Object? value, [double fallback = 0]) {
  if (value == null) return fallback;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? fallback;
}

double _opt(List<Map<String, Object?>> extras, int quarter, String label) {
  for (final row in extras) {
    if (row['label'] == label && asInt(row['quarter']) == quarter) {
      return _f(row['amount']);
    }
  }
  return 0;
}

Map<String, double> _emptyFields() => {for (final key in fieldKeys) key: 0.0};

Map<String, double> _computeQuarter({
  required List<Map<String, Object?>> income,
  required List<Map<String, Object?>> expenses,
  required List<Map<String, Object?>> wages,
  required List<Map<String, Object?>> extras,
  required int fyEnd,
  required int quarter,
}) {
  final out = _emptyFields();

  // ---- income ----
  for (final row in income) {
    if (quarterOf(row['entry_date'], fyEnd) != quarter) continue;
    final amount = _f(row['amount']);
    final gst = _f(row['gst']);
    final type = (row['income_type'] ?? '').toString().toLowerCase();
    final noGst =
        type.contains('gst-free') ||
        type.contains('gst free') ||
        type.contains('export');
    out['G1'] = out['G1']! + amount;
    if (type.contains('export')) {
      out['G2'] = out['G2']! + amount;
    } else if (noGst) {
      out['G3'] = out['G3']! + amount;
    }
    if (!noGst) out['1A'] = out['1A']! + gst;
  }

  // ---- expenses ----
  for (final row in expenses) {
    if (quarterOf(row['entry_date'], fyEnd) != quarter) continue;
    final use = _f(row['business_use'], 100.0) / 100.0;
    final amount = _f(row['amount']);
    final businessCost = _f(row['business_amount'], amount * use);
    final gst = _f(row['gst']) * use;
    final type = (row['expense_type'] ?? '').toString().toLowerCase();
    final isCapital =
        type.contains('capital') &&
        !type.contains('non-capital') &&
        !type.contains('non capital');
    // GST-free and input-taxed purchases carry no GST credit and are left out
    // of G11 (the ATO asks for purchases that include GST).
    final noGstCredit =
        type.contains('gst-free') ||
        type.contains('gst free') ||
        type.contains('input-taxed') ||
        type.contains('input taxed');
    if (isCapital) {
      out['G10'] = out['G10']! + businessCost;
    } else if (!noGstCredit) {
      out['G11'] = out['G11']! + businessCost;
    }
    if (!noGstCredit) out['1B'] = out['1B']! + gst;
  }

  // ---- wages ----
  for (final row in wages) {
    if (quarterOf(row['entry_date'], fyEnd) != quarter) continue;
    out['W1'] = out['W1']! + _f(row['wage']);
    final withheld = _f(row['withheld']);
    final type = (row['withheld_type'] ?? '').toString().toLowerCase();
    if (type.contains('payg')) {
      out['W2'] = out['W2']! + withheld;
    } else {
      out['W3'] = out['W3']! + withheld;
    }
  }

  // ---- extras for this quarter ----
  for (final row in extras) {
    if (asInt(row['quarter']) != quarter) continue;
    final label = row['label'];
    if (label is String && (extraFields.contains(label) || label == 'W4')) {
      out[label] = (out[label] ?? 0) + _f(row['amount']);
    }
  }

  out['W5'] = out['W2']! + out['W3']! + out['W4']!;

  // ---- 5A: direct, else T9/T8/T7/T11/T1 x T2 or T3 ----
  if (out['5A'] == 0) {
    var value = _opt(extras, quarter, '5A');
    if (value == 0) {
      final t9 = _opt(extras, quarter, 'T9');
      final t8 = _opt(extras, quarter, 'T8');
      final t7 = _opt(extras, quarter, 'T7');
      final t11 = _opt(extras, quarter, 'T11');
      final t1 = _opt(extras, quarter, 'T1');
      final t2 = _opt(extras, quarter, 'T2');
      final t3 = _opt(extras, quarter, 'T3');
      if (t9 != 0) {
        value = t9;
      } else if (t8 != 0) {
        value = t8;
      } else if (t7 != 0) {
        value = t7;
      } else if (t11 != 0) {
        value = t11;
      } else if (t1 != 0 && (t2 != 0 || t3 != 0)) {
        value = t1 * ((t3 != 0 ? t3 : t2) / 100.0);
      }
    }
    out['5A'] = value;
  }

  // ---- GST option 3: report G21/G23 at 1A and leave 1B blank ----
  if (_opt(extras, quarter, 'gst_option') == 3) {
    final g23 = _opt(extras, quarter, 'G23');
    final g21 = _opt(extras, quarter, 'G21');
    out['1A'] = g23 != 0 ? g23 : g21;
    out['1B'] = 0;
  }

  out['8A'] = payableKeys.fold(0.0, (sum, key) => sum + (out[key] ?? 0));
  out['8B'] = receivableKeys.fold(0.0, (sum, key) => sum + (out[key] ?? 0));
  out['9'] = out['8A']! - out['8B']!;
  return out;
}

/// Computes every BAS field. [quarter] null means the whole financial year.
Map<String, double> computeBas({
  List<Map<String, Object?>> income = const [],
  List<Map<String, Object?>> expenses = const [],
  List<Map<String, Object?>> wages = const [],
  List<Map<String, Object?>> extras = const [],
  required int fyEnd,
  int? quarter,
}) {
  if (quarter != null) {
    final result = _computeQuarter(
      income: income,
      expenses: expenses,
      wages: wages,
      extras: extras,
      fyEnd: fyEnd,
      quarter: quarter,
    );
    return {for (final key in fieldKeys) key: roundCents(result[key] ?? 0)};
  }
  final parts = [
    for (final q in [1, 2, 3, 4])
      computeBas(
        income: income,
        expenses: expenses,
        wages: wages,
        extras: extras,
        fyEnd: fyEnd,
        quarter: q,
      ),
  ];
  return {
    for (final key in fieldKeys)
      key: roundCents(parts.fold(0.0, (sum, part) => sum + (part[key] ?? 0))),
  };
}

/// The annual view is deliberately the sum of the four quarter values.
class AnnualCheck {
  final bool ok;
  final Map<String, double> annual;
  final Map<String, double> sumOfQuarters;
  final Map<String, double> differences;
  const AnnualCheck(this.ok, this.annual, this.sumOfQuarters, this.differences);
}

AnnualCheck annualCheck({
  List<Map<String, Object?>> income = const [],
  List<Map<String, Object?>> expenses = const [],
  List<Map<String, Object?>> wages = const [],
  List<Map<String, Object?>> extras = const [],
  required int fyEnd,
}) {
  final annual = computeBas(
    income: income,
    expenses: expenses,
    wages: wages,
    extras: extras,
    fyEnd: fyEnd,
  );
  final parts = [
    for (final q in [1, 2, 3, 4])
      computeBas(
        income: income,
        expenses: expenses,
        wages: wages,
        extras: extras,
        fyEnd: fyEnd,
        quarter: q,
      ),
  ];
  final sums = {
    for (final key in annual.keys)
      key: roundCents(parts.fold(0.0, (sum, part) => sum + (part[key] ?? 0))),
  };
  final differences = {
    for (final key in annual.keys)
      if ((annual[key]! - sums[key]!).abs() > 0.005)
        key: roundCents(annual[key]! - sums[key]!),
  };
  return AnnualCheck(differences.isEmpty, annual, sums, differences);
}

/// Rows that need attention, with a visible reason.
List<String> dataWarnings({
  List<Map<String, Object?>> income = const [],
  List<Map<String, Object?>> expenses = const [],
  List<Map<String, Object?>> wages = const [],
  required int fyEnd,
}) {
  final out = <String>[];
  for (final entry in [
    ('income', income),
    ('expenses', expenses),
    ('wages', wages),
  ]) {
    final kind = entry.$1;
    for (final row in entry.$2) {
      final id = row['id'];
      final raw = row['entry_date'];
      if (raw == null || raw.toString().trim().isEmpty) {
        out.add('$kind row $id: missing date');
      } else if (parseLooseDate(raw) == null) {
        out.add('$kind row $id: cannot parse date "$raw"');
      } else if (quarterOf(raw, fyEnd) == null) {
        out.add('$kind row $id: $raw is outside FY ${fyLabel(fyEnd)}');
      }

      final amount = _f(kind == 'wages' ? row['wage'] : row['amount']);
      if (amount < 0) {
        out.add('$kind row $id: negative amount ${decimal(amount)}');
      }
      if (kind == 'expenses' && _f(row['business_use'], 100.0) == 0) {
        out.add('expenses row $id: 0% business use');
      }
      if (kind == 'income' &&
          (row['income_category'] ?? '').toString().trim().isEmpty) {
        out.add('income row $id: missing category');
      }
      if (kind == 'expenses' &&
          (row['expense_category'] ?? '').toString().trim().isEmpty) {
        out.add('expenses row $id: missing category');
      }
      if (kind == 'wages' &&
          (row['employee'] ?? '').toString().trim().isEmpty) {
        out.add('wages row $id: missing employee');
      }
    }
  }
  return out;
}

/// gst_option / PAYGtax_option for a quarter (Q1 for the annual view).
Map<String, double> optionValues(
  List<Map<String, Object?>> extras, [
  int? quarter,
]) {
  final q = quarter ?? 1;
  final out = <String, double>{};
  for (final row in extras) {
    if (asInt(row['quarter']) == q &&
        (row['label'] == 'gst_option' || row['label'] == 'PAYGtax_option')) {
      out[row['label'] as String] = _f(row['amount']);
    }
  }
  return out;
}

/// Superannuation owed on this year's wages at the statutory rate.
({double amount, double rate})? superEstimate({
  required List<Map<String, Object?>> wages,
  required int fyEnd,
  required AtoRules rules,
}) {
  final rate = rules.superRate(fyEnd);
  if (rate == null) return null;
  final total = wages.fold(0.0, (sum, row) => sum + _f(row['wage']));
  if (wages.isEmpty || total == 0) return null;
  return (amount: roundCents(total * rate), rate: rate);
}

const List<String> monthNames = [
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
];

/// GST and PAYG figures for one calendar month of the financial year.
typedef MonthFigures = ({String name, Map<String, double> values});

/// GST and PAYG figures for each month of the financial year, July first.
///
/// Each month uses the quarter rules, but only rows dated in that calendar
/// month count. The quarterly extras (W4, 5A, the GST option) are left out.
List<MonthFigures> monthlyBas({
  List<Map<String, Object?>> income = const [],
  List<Map<String, Object?>> expenses = const [],
  List<Map<String, Object?>> wages = const [],
  required int fyEnd,
}) {
  List<Map<String, Object?>> inMonth(
    List<Map<String, Object?>> rows,
    int year,
    int month,
  ) => [
    for (final row in rows)
      if (_isInMonth(row['entry_date'], year, month)) row,
  ];

  final out = <MonthFigures>[];
  for (var i = 0; i < monthNames.length; i++) {
    final month = (6 + i) % 12 + 1; // 7..12, then 1..6
    final year = month >= 7 ? fyEnd - 1 : fyEnd;
    final quarter = quarterOf(DateTime(year, month), fyEnd) ?? 1;
    out.add((
      name: monthNames[i],
      values: computeBas(
        income: inMonth(income, year, month),
        expenses: inMonth(expenses, year, month),
        wages: inMonth(wages, year, month),
        fyEnd: fyEnd,
        quarter: quarter,
      ),
    ));
  }
  return out;
}

bool _isInMonth(Object? date, int year, int month) {
  final parsed = parseLooseDate(date);
  return parsed != null && parsed.year == year && parsed.month == month;
}
