import 'package:material_ui/material_ui.dart';

import '../../core/bas.dart' as bas;
import '../../core/money.dart';
import '../../core/reports.dart' as reports;
import '../../core/rules.dart';
import '../../data/app_controller.dart';
import '../exporters.dart';
import '../settings/worksheet_sheets.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'bas_sheets.dart';
import 'extras_sheet.dart';

const Color _purchaseAccent = Color(0xFFA95F26);
const Color _paygAccent = Color(0xFF8F710F);

/// GST option for one quarter. Only 2 and 3 are stored; anything else is 1.
int gstOptionFor(AppController controller, int quarter) {
  final value = controller.extraValue('gst_option', quarter).round();
  return value == 2 || value == 3 ? value : 1;
}

/// The option shared by all four quarters, or null when they differ.
int? _annualGstOption(AppController controller) {
  final options = {for (var q = 1; q <= 4; q++) gstOptionFor(controller, q)};
  return options.length == 1 ? options.first : null;
}

/// Opens the amount editor for [label] in the selected quarter. Null in the
/// annual view, where amounts are read-only.
VoidCallback? _editAmount(BuildContext context, AppController c, String label) {
  if (c.isAnnual) return null;
  return () =>
      showAmountEditor(context, c, label: label, quarter: c.selectedQuarter);
}

/// Opens the PAYG instalment (5A) settings for the selected quarter.
VoidCallback? _editPayg(BuildContext context, AppController c) {
  if (c.isAnnual) return null;
  return () => showPaygSettings(context, c, quarter: c.selectedQuarter);
}

/// The GST reporting option, chosen per quarter.
class BasOptionCard extends StatelessWidget {
  final AppController controller;

  const BasOptionCard({super.key, required this.controller});

  static const _options = [
    (1, 'Option 1 · Calculate GST and report quarterly'),
    (2, 'Option 2 · Calculate quarterly, report annually'),
    (3, 'Option 3 · Pay the GST instalment amount'),
  ];

  @override
  Widget build(BuildContext context) {
    final quarter = controller.selectedQuarter;
    final current = quarter == 0
        ? _annualGstOption(controller)
        : gstOptionFor(controller, quarter);
    return SectionCard(
      color: context.tint.bas,
      borderColor: context.tint.basHead,
      padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(
            icon: Icons.tune,
            title: 'Reporting option',
            caption: quarter == 0
                ? 'Annual view · pick a quarter to change it'
                : bas.quarterNames[quarter]!,
            background: context.scheme.surface.withValues(alpha: 0.7),
            foreground: context.scheme.primary,
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<int>(
            key: ValueKey('gst-option-$quarter-$current'),
            initialValue: current,
            isExpanded: true,
            hint: const Text('Mixed across quarters'),
            decoration: const InputDecoration(
              labelText: 'GST reporting option',
              isDense: true,
            ),
            items: [
              for (final (value, label) in _options)
                DropdownMenuItem(
                  value: value,
                  child: Text(label, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: quarter == 0
                ? null
                : (value) {
                    if (value == null) return;
                    guardAction(
                      context,
                      () async => controller.saveExtras(quarter, {
                        'gst_option': value.toDouble(),
                      }),
                    );
                  },
          ),
        ],
      ),
    );
  }
}

/// Sales: G1, G2, G3, G10 and G11, plus G21/G23 when option 3 is in use.
class BasGstCard extends StatelessWidget {
  final AppController controller;
  final Map<String, double> values;

  const BasGstCard({super.key, required this.controller, required this.values});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final option3 = c.isAnnual
        ? [for (var q = 1; q <= 4; q++) gstOptionFor(c, q)].contains(3)
        : gstOptionFor(c, c.selectedQuarter) == 3;
    return _FigureCard(
      icon: Icons.trending_up,
      title: 'GST',
      caption: 'Sales and purchases',
      background: context.tint.income,
      head: context.tint.incomeHead,
      accent: context.scheme.primary,
      note: option3
          ? 'Option 3 reports G21 (or G23 if varied) at 1A and leaves 1B blank.'
          : 'Income is stored with GST included, so G1 includes GST.',
      children: [
        BasRow(
          key: const Key('row-G1'),
          label: 'Total sales',
          code: 'G1',
          value: values['G1'] ?? 0,
        ),
        _InfoRow(label: 'Does G1 include GST?', value: 'Yes'),
        BasRow(label: 'Export sales', code: 'G2', value: values['G2'] ?? 0),
        BasRow(
          label: 'Other GST-free sales',
          code: 'G3',
          value: values['G3'] ?? 0,
        ),
        BasRow(
          label: 'Capital purchases',
          code: 'G10',
          value: values['G10'] ?? 0,
        ),
        BasRow(
          label: 'Non-capital purchases',
          code: 'G11',
          value: values['G11'] ?? 0,
        ),
        if (option3) ...[
          BasRow(
            label: 'GST instalment amount',
            code: 'G21',
            value: values['G21'] ?? 0,
            onTap: _editAmount(context, c, 'G21'),
          ),
          BasRow(
            label: 'Varied GST instalment',
            code: 'G23',
            value: values['G23'] ?? 0,
            onTap: _editAmount(context, c, 'G23'),
          ),
        ],
      ],
    );
  }
}

/// PAYG withholding: W1, W2, W4, W3 and the total W5.
class BasPaygCard extends StatelessWidget {
  final AppController controller;
  final Map<String, double> values;

  const BasPaygCard({
    super.key,
    required this.controller,
    required this.values,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return _FigureCard(
      icon: Icons.people_outline,
      title: 'PAYG withholding',
      caption: 'Wages and amounts withheld',
      background: context.tint.wages,
      head: context.tint.wagesHead,
      accent: _paygAccent,
      note: 'W1 to W3 come from your wage rows. W4 is entered for the quarter.',
      children: [
        BasRow(
          label: 'Total wages and salary',
          code: 'W1',
          value: values['W1'] ?? 0,
        ),
        BasRow(
          label: 'Amount withheld from W1',
          code: 'W2',
          value: values['W2'] ?? 0,
        ),
        BasRow(
          label: 'Withheld, no ABN quoted',
          code: 'W4',
          value: values['W4'] ?? 0,
          onTap: _editAmount(context, c, 'W4'),
        ),
        BasRow(
          label: 'Other amounts withheld',
          code: 'W3',
          value: values['W3'] ?? 0,
        ),
        const DividerLine(),
        BasRow(
          label: 'Total withheld (W2 + W3 + W4)',
          code: 'W5',
          value: values['W5'] ?? 0,
          emphasis: true,
        ),
      ],
    );
  }
}

/// Amounts you owe the ATO: 1A, 1C, 1E, 4 (W5), 5A, 6A, 7 and 7C.
class BasOweCard extends StatelessWidget {
  final AppController controller;
  final Map<String, double> values;

  const BasOweCard({super.key, required this.controller, required this.values});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return _FigureCard(
      icon: Icons.north_east,
      title: 'Amounts you owe the ATO',
      caption: 'Added into 8A',
      background: context.tint.expense,
      head: context.tint.expenseHead,
      accent: _purchaseAccent,
      note: c.isAnnual
          ? 'The annual view adds the four quarters. Pick a quarter to edit.'
          : 'Tap a row with the pencil to change it for this quarter.',
      children: [
        BasRow(label: 'GST on sales', code: '1A', value: values['1A'] ?? 0),
        BasRow(
          label: 'Wine equalisation tax',
          code: '1C',
          value: values['1C'] ?? 0,
          onTap: _editAmount(context, c, '1C'),
        ),
        BasRow(
          label: 'Luxury car tax',
          code: '1E',
          value: values['1E'] ?? 0,
          onTap: _editAmount(context, c, '1E'),
        ),
        BasRow(label: 'PAYG tax withheld', code: '4', value: values['W5'] ?? 0),
        BasRow(
          label: 'PAYG income tax instalment',
          code: '5A',
          value: values['5A'] ?? 0,
          onTap: _editPayg(context, c),
        ),
        BasRow(
          label: 'FBT instalment',
          code: '6A',
          value: values['6A'] ?? 0,
          onTap: _editAmount(context, c, '6A'),
        ),
        BasRow(
          label: 'Deferred company instalment',
          code: '7',
          value: values['7'] ?? 0,
          onTap: _editAmount(context, c, '7'),
        ),
        BasRow(
          label: 'Fuel tax credit over-claim',
          code: '7C',
          value: values['7C'] ?? 0,
          onTap: _editAmount(context, c, '7C'),
        ),
        const DividerLine(),
        BasRow(
          label: 'Total amounts you owe',
          code: '8A',
          value: values['8A'] ?? 0,
          emphasis: true,
        ),
      ],
    );
  }
}

/// Amounts the ATO owes you: 1B, 1D, 1F, 5B, 6B and 7D.
class BasOwedCard extends StatelessWidget {
  final AppController controller;
  final Map<String, double> values;

  const BasOwedCard({
    super.key,
    required this.controller,
    required this.values,
  });

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return _FigureCard(
      icon: Icons.south_west,
      title: 'Amounts the ATO owes you',
      caption: 'Added into 8B',
      background: context.tint.income,
      head: context.tint.incomeHead,
      accent: context.scheme.primary,
      note: '1B is the business share of GST on G10 and G11.',
      children: [
        BasRow(label: 'GST on purchases', code: '1B', value: values['1B'] ?? 0),
        BasRow(
          label: 'Wine equalisation tax refundable',
          code: '1D',
          value: values['1D'] ?? 0,
          onTap: _editAmount(context, c, '1D'),
        ),
        BasRow(
          label: 'Luxury car tax refundable',
          code: '1F',
          value: values['1F'] ?? 0,
          onTap: _editAmount(context, c, '1F'),
        ),
        BasRow(
          label: 'Credit from PAYG instalment variation',
          code: '5B',
          value: values['5B'] ?? 0,
          onTap: _editAmount(context, c, '5B'),
        ),
        BasRow(
          label: 'Credit from FBT instalment variation',
          code: '6B',
          value: values['6B'] ?? 0,
          onTap: _editAmount(context, c, '6B'),
        ),
        BasRow(
          label: 'Fuel tax credit',
          code: '7D',
          value: values['7D'] ?? 0,
          onTap: _editAmount(context, c, '7D'),
        ),
        const DividerLine(),
        BasRow(
          label: 'Total amounts the ATO owes you',
          code: '8B',
          value: values['8B'] ?? 0,
          emphasis: true,
        ),
      ],
    );
  }
}

/// Is 8A more than 8B, the payment or refund at 9, and the workings.
class BasPaymentCard extends StatelessWidget {
  final Map<String, double> values;

  const BasPaymentCard({super.key, required this.values});

  @override
  Widget build(BuildContext context) {
    final tint = context.tint;
    final scheme = context.scheme;
    final nine = values['9'] ?? 0;
    final owes = nine > 0.005;
    final refund = nine < -0.005;
    final tone = owes
        ? tint.bad
        : refund
        ? tint.ok
        : scheme.onSurface;
    final muted = scheme.onSurfaceVariant;
    final a = values['8A'] ?? 0;
    final b = values['8B'] ?? 0;

    return SectionCard(
      color: tint.bas,
      borderColor: tint.basHead,
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Payment or refund?',
            style: context.text.titleMedium!.copyWith(fontSize: 14.5),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Is 8A more than 8B?',
                      style: context.text.labelMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Yes. 8A - 8B is shown at 9 and is payable to the ATO.',
                      style: context.text.bodySmall!.copyWith(
                        fontSize: 11.5,
                        color: owes ? tone : muted,
                        fontWeight: owes ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'No. 8B - 8A is shown at 9 and is refundable to you.',
                      style: context.text.bodySmall!.copyWith(
                        fontSize: 11.5,
                        color: refund ? tone : muted,
                        fontWeight: refund ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    owes
                        ? 'Amount owing to ATO'
                        : refund
                        ? 'Refund due to you'
                        : 'Nothing owing or refundable',
                    style: context.text.labelSmall!.copyWith(
                      fontSize: 10,
                      color: muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    money(nine.abs()),
                    key: const Key('payment-9'),
                    style: moneyStyle(
                      context,
                      size: 26,
                      weight: FontWeight.w800,
                      color: tone,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const DividerLine(),
          Text(
            '9 = 8A - 8B = ${money(a)} - ${money(b)} = ${money(nine)}\n'
            '8A = 1A + 4 + 5A + 6A + 7 + 1C + 1E + 7C = ${money(a)}\n'
            '8B = 1B + 5B + 6B + 1D + 1F + 7D = ${money(b)}',
            style: context.text.bodySmall!.copyWith(
              fontSize: 11,
              height: 1.5,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// PDF, CSV and TSV of the period on screen.
class BasExportRow extends StatelessWidget {
  final AppController controller;

  const BasExportRow({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'EXPORT THIS BAS',
          style: context.text.labelSmall!.copyWith(
            letterSpacing: 1.1,
            color: context.scheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('export-pdf'),
                onPressed: () => guardAction(context, () => shareBasPdfFile(c)),
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: const Text('PDF'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('export-csv'),
                onPressed: () => guardAction(
                  context,
                  () => shareBasTable(c, reports.TableFormat.csv),
                ),
                icon: const Icon(Icons.table_chart_outlined, size: 18),
                label: const Text('CSV'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('export-tsv'),
                onPressed: () => guardAction(
                  context,
                  () => shareBasTable(c, reports.TableFormat.tsv),
                ),
                icon: const Icon(Icons.table_rows_outlined, size: 18),
                label: const Text('TSV'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Copy the summary or share the .qbs file from the share icon.',
          style: context.text.bodySmall!.copyWith(fontSize: 11),
        ),
      ],
    );
  }
}

/// Link to the Other ATO labels sheet (all labels, GST option 3, PAYG method).
class BasOtherLabelsRow extends StatelessWidget {
  final AppController controller;

  const BasOtherLabelsRow({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: EdgeInsets.zero,
      onTap: () => showExtrasSheet(
        context,
        controller,
        initialQuarter: controller.selectedQuarter > 0
            ? controller.selectedQuarter
            : (controller.currentQuarter ?? 1),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 12, 10, 12),
        child: Row(
          children: [
            Icon(Icons.tune, size: 18, color: context.scheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Other ATO labels',
                    style: context.text.titleMedium!.copyWith(fontSize: 13.5),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'PAYG method T1-T11, GST instalments and every label',
                    style: context.text.bodySmall!.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 19,
              color: context.scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// Data health summary: annual against quarters and row warnings.
class BasQualityCard extends StatelessWidget {
  final AppController controller;

  const BasQualityCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final check = controller.annualCheck;
    final ok = check?.ok ?? true;
    final warnings = controller.warnings.length;
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      onTap: () => showDataHealthSheet(context, controller),
      child: Row(
        children: [
          IconBadge(
            icon: ok
                ? Icons.check_circle_outline
                : Icons.report_problem_outlined,
            background: ok ? context.tint.income : context.tint.warningBg,
            foreground: ok ? context.tint.ok : context.tint.warningFg,
            size: 34,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ok
                      ? 'Annual matches the four quarters'
                      : 'Annual does not match the quarters',
                  style: context.text.bodyMedium!.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  warnings == 0
                      ? 'No data problems found'
                      : '$warnings row${warnings == 1 ? '' : 's'} or label${warnings == 1 ? '' : 's'} need a check',
                  style: context.text.bodySmall!.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            size: 19,
            color: context.scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

/// Superannuation estimate on this year's wages.
class BasSuperCard extends StatelessWidget {
  final AppController controller;

  const BasSuperCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final estimate = controller.superEstimate;
    final ws = controller.worksheet!;
    if (estimate == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          'No superannuation rate in the table for FY ${fyLabel(ws.taxYear)}, '
          'or no wages recorded.',
          style: context.text.bodySmall!.copyWith(fontSize: 10.8),
        ),
      );
    }
    return SectionCard(
      color: context.tint.wages,
      borderColor: context.tint.wagesHead,
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
      child: Row(
        children: [
          IconBadge(
            icon: Icons.savings_outlined,
            background: context.tint.wagesHead.withValues(alpha: 0.6),
            foreground: _paygAccent,
            size: 34,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Super estimate',
                  style: context.text.bodyMedium!.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${(estimate.rate * 100).toStringAsFixed(1)}% of total wages '
                  '(W1) for FY ${ws.fy}',
                  style: context.text.bodySmall!.copyWith(fontSize: 10.8),
                ),
              ],
            ),
          ),
          MoneyText(estimate.amount, size: 16),
        ],
      ),
    );
  }
}

/// A coloured card with a title row, figure rows and an optional note.
class _FigureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String caption;
  final Color background;
  final Color head;
  final Color accent;
  final String? note;
  final List<Widget> children;

  const _FigureCard({
    required this.icon,
    required this.title,
    required this.caption,
    required this.background,
    required this.head,
    required this.accent,
    required this.children,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      color: background,
      borderColor: head,
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(
            icon: icon,
            title: title,
            caption: caption,
            background: head.withValues(alpha: context.isDark ? 0.7 : 0.6),
            foreground: accent,
          ),
          const SizedBox(height: 8),
          ...children,
          if (note != null) ...[
            const DividerLine(),
            Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Text(
                note!,
                style: context.text.bodySmall!.copyWith(fontSize: 10.5),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String caption;
  final Color background;
  final Color foreground;

  const _CardTitle({
    required this.icon,
    required this.title,
    required this.caption,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconBadge(
          icon: icon,
          background: background,
          foreground: foreground,
          size: 34,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.text.titleMedium!.copyWith(fontSize: 14.5),
              ),
              const SizedBox(height: 1),
              Text(
                caption,
                style: context.text.bodySmall!.copyWith(fontSize: 10.8),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A read-only figure row such as "Does G1 include GST? Yes".
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: context.text.bodyMedium!.copyWith(
                color: context.scheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: context.text.bodyMedium!.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
