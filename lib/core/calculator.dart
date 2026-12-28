/// Pure BAS calculator for the Calculator screen (a QuickBAS-style scratchpad).
library;

import 'money.dart';

class CalculatorResult {
  final Map<String, double> values;
  final String? error;
  final double taxableSales;
  final double gstRate;
  final bool g1IncludesGst;
  final String oneAWorking;
  final String oneBWorking;
  final String w5Working;

  const CalculatorResult({
    required this.values,
    required this.error,
    required this.taxableSales,
    required this.gstRate,
    required this.g1IncludesGst,
    required this.oneAWorking,
    required this.oneBWorking,
    required this.w5Working,
  });

  double operator [](String key) => values[key] ?? 0;

  bool get isRefund => this['9'] < 0;
}

CalculatorResult calculateBas({
  double g1 = 0,
  double g2 = 0,
  double g3 = 0,
  double g10 = 0,
  double g11 = 0,
  double w1 = 0,
  double w2 = 0,
  double w3 = 0,
  double w4 = 0,
  double payg5a = 0,
  int gstOption = 1,
  double g21 = 0,
  double g23 = 0,
  double gstRate = 0.10,
  bool g1IncludesGst = true,
  double wet1c = 0,
  double wetRefund1d = 0,
  double luxury1e = 0,
  double luxuryRefund1f = 0,
  double paygCredit5b = 0,
  double fbt6a = 0,
  double fbtCredit6b = 0,
  double deferred7 = 0,
  double fuelOver7c = 0,
  double fuelCredit7d = 0,
}) {
  String? error;
  if (g1 < g2 + g3) error = 'G1 must be at least G2 + G3';

  final taxableSales =
      (g1 - g2 - g3).clamp(0.0, double.infinity).toDouble();
  final purchases = g10 + g11;

  late double oneA;
  late double oneB;
  if (gstOption == 3) {
    oneA = g23 != 0 ? g23 : g21;
    oneB = 0;
  } else {
    final divisor = g1IncludesGst ? 1 + gstRate : 1.0;
    oneA = taxableSales * gstRate / divisor;
    oneB = purchases * gstRate / (1 + gstRate);
  }

  final w5 = w2 + w3 + w4;
  final eightA = oneA +
      w5 +
      payg5a +
      wet1c +
      luxury1e +
      fbt6a +
      deferred7 +
      fuelOver7c;
  final eightB = oneB +
      wetRefund1d +
      luxuryRefund1f +
      paygCredit5b +
      fbtCredit6b +
      fuelCredit7d;
  final nine = eightA - eightB;

  final oneAWorking = g1IncludesGst
      ? '(${decimal(g1)} - ${decimal(g2)} - ${decimal(g3)}) × '
          '${percent(gstRate)} ÷ (1 + ${percent(gstRate)}) = ${money(oneA)}'
      : '(${decimal(g1)} - ${decimal(g2)} - ${decimal(g3)}) × '
          '${percent(gstRate)} = ${money(oneA)}';

  return CalculatorResult(
    values: {
      'G1': roundCents(g1),
      'G2': roundCents(g2),
      'G3': roundCents(g3),
      'G10': roundCents(g10),
      'G11': roundCents(g11),
      'G12': roundCents(purchases),
      'W1': roundCents(w1),
      'W2': roundCents(w2),
      'W3': roundCents(w3),
      'W4': roundCents(w4),
      'W5': roundCents(w5),
      '5A': roundCents(payg5a),
      '5B': roundCents(paygCredit5b),
      '1A': roundCents(oneA),
      '1B': roundCents(oneB),
      '1C': roundCents(wet1c),
      '1D': roundCents(wetRefund1d),
      '1E': roundCents(luxury1e),
      '1F': roundCents(luxuryRefund1f),
      '6A': roundCents(fbt6a),
      '6B': roundCents(fbtCredit6b),
      '7': roundCents(deferred7),
      '7C': roundCents(fuelOver7c),
      '7D': roundCents(fuelCredit7d),
      '8A': roundCents(eightA),
      '8B': roundCents(eightB),
      '9': roundCents(nine),
    },
    error: error,
    taxableSales: roundCents(taxableSales),
    gstRate: gstRate,
    g1IncludesGst: g1IncludesGst,
    oneAWorking: oneAWorking,
    oneBWorking: '(${decimal(g10)} + ${decimal(g11)}) × '
        '${percent(gstRate)} ÷ (1 + ${percent(gstRate)}) = ${money(oneB)}',
    w5Working: '${decimal(w2)} + ${decimal(w3)} + ${decimal(w4)} = ${money(w5)}',
  );
}

int threeDecimals(double rate) {
  final thousandths = (rate * 1000).round();
  if (thousandths % 1000 == 0) return 0;
  if (thousandths % 100 == 0) return 1;
  return 2;
}

String percent(double fraction) =>
    '${(fraction * 100).toStringAsFixed(threeDecimals(fraction))}%';
