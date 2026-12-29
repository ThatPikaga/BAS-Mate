import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bas.dart' as bas;
import '../../core/calculator.dart' as calc;
import '../../core/money.dart';
import '../../data/app_controller.dart';
import '../share.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class CalculatorScreen extends StatefulWidget {
  final AppController controller;

  const CalculatorScreen({super.key, required this.controller});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  static const _coreKeys = [
    'G1', 'G2', 'G3', 'G10', 'G11', 'W1', 'W2', 'W3', 'W4',
  ];
  static const _moreKeys = [
    '1C', '1D', '1E', '1F', '5A', '5B', '6A', '6B', '7', '7C', '7D',
    'G21', 'G23',
  ];
  final Map<String, TextEditingController> _fields = {};
  bool _g1IncludesGst = true;
  int _gstOption = 1;
  bool _showMore = false;

  @override
  void initState() {
    super.initState();
    for (final key in [..._coreKeys, ..._moreKeys]) {
      _fields[key] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  double _v(String key) => parseAmount(_fields[key]!.text) ?? 0;

  calc.CalculatorResult get _result => calc.calculateBas(
        g1: _v('G1'),
        g2: _v('G2'),
        g3: _v('G3'),
        g10: _v('G10'),
        g11: _v('G11'),
        w1: _v('W1'),
        w2: _v('W2'),
        w3: _v('W3'),
        w4: _v('W4'),
        payg5a: _v('5A'),
        gstOption: _gstOption,
        g21: _v('G21'),
        g23: _v('G23'),
        gstRate: widget.controller.atoRules.gstRate,
        g1IncludesGst: _g1IncludesGst,
        wet1c: _v('1C'),
        wetRefund1d: _v('1D'),
        luxury1e: _v('1E'),
        luxuryRefund1f: _v('1F'),
        paygCredit5b: _v('5B'),
        fbt6a: _v('6A'),
        fbtCredit6b: _v('6B'),
        deferred7: _v('7'),
        fuelOver7c: _v('7C'),
        fuelCredit7d: _v('7D'),
      );

  @override
  Widget build(BuildContext context) {
    final r = _result;
    final ws = widget.controller.worksheet;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('BAS calculator'),
            Text(
              ws == null ? 'Scratchpad' : 'Scratchpad · not saved to ${ws.businessName}',
              style: context.text.bodySmall!.copyWith(fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Load from worksheet',
            icon: const Icon(Icons.download_outlined),
            onPressed: ws == null ? null : _loadFromWorksheet,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz),
            onSelected: (value) {
              if (value == 'clear') _clear();
              if (value == 'copy') _copySummary(r);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'copy', child: Text('Copy summary')),
              PopupMenuItem(value: 'clear', child: Text('Clear all fields')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                _introCard(context),
                const SizedBox(height: 14),
                _gstCard(context, r),
                const SizedBox(height: 12),
                _paygCard(context, r),
                const SizedBox(height: 12),
                _moreCard(context),
                const SizedBox(height: 12),
                Text(
                  'Purchase figures are treated as GST-inclusive, matching how '
                  'OpenAusBAS stores expenses. The rate follows the ATO table '
                  '(${(widget.controller.atoRules.gstRate * 100).toStringAsFixed(0)}%).',
                  style: context.text.bodySmall!.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          _resultPanel(context, r),
        ],
      ),
    );
  }

  Widget _introCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: context.tint.bas,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.calculate_outlined,
              size: 19, color: context.scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'A QuickBAS-style calculator. Nothing here changes your .qbs file. '
              'Use “Load from worksheet” to start from the current period.',
              style: context.text.bodySmall!.copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gstCard(BuildContext context, calc.CalculatorResult r) {
    return SectionCard(
      color: context.tint.income,
      borderColor: context.tint.incomeHead,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            context,
            Icons.receipt_outlined,
            'GST',
            'Sales and purchases',
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            initialValue: _gstOption,
            isDense: true,
            decoration: const InputDecoration(
              labelText: 'GST reporting option',
              isDense: true,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: const [
              DropdownMenuItem(
                  value: 1, child: Text('Option 1 · calculate GST')),
              DropdownMenuItem(
                  value: 3, child: Text('Option 3 · PAYG instalment')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _gstOption = value);
            },
          ),
          const SizedBox(height: 12),
          _fieldGrid([
            _field('G1', 'Total sales'),
            _field('G2', 'Export sales'),
            _field('G3', 'Other GST-free'),
            _field('G10', 'Capital purchases'),
            _field('G11', 'Non-capital'),
          ]),
          SwitchListTile.adaptive(
            value: _g1IncludesGst,
            onChanged: (value) => setState(() => _g1IncludesGst = value),
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text('G1 includes GST',
                style: context.text.bodySmall!.copyWith(fontSize: 12.5)),
            activeTrackColor: context.scheme.primary,
          ),
          if (_gstOption == 3)
            _fieldGrid([
              _field('G21', 'Instalment amount'),
              _field('G23', 'Varied instalment'),
            ]),
          const DividerLine(),
          _computedRow(context, '1A', 'GST on sales', r['1A'], emphasize: true),
          _computedRow(context, '1B', 'GST on purchases', r['1B']),
        ],
      ),
    );
  }

  Widget _paygCard(BuildContext context, calc.CalculatorResult r) {
    return SectionCard(
      color: context.tint.wages,
      borderColor: context.tint.wagesHead,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            context,
            Icons.people_outline,
            'PAYG withholding',
            'Wages and amounts withheld',
          ),
          const SizedBox(height: 10),
          _fieldGrid([
            _field('W1', 'Total wages'),
            _field('W2', 'Withheld from W1'),
            _field('W3', 'Other withheld'),
            _field('W4', 'No ABN quoted'),
          ]),
          const DividerLine(),
          _computedRow(context, 'W5', 'Total withheld', r['W5'], emphasize: true),
        ],
      ),
    );
  }

  Widget _moreCard(BuildContext context) {
    final r = _result;
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => setState(() => _showMore = !_showMore),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                child: Row(
                  children: [
                    Icon(Icons.tune, size: 20, color: context.scheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('More ATO labels',
                              style: context.text.titleMedium!
                                  .copyWith(fontSize: 14)),
                          Text(
                            'WET, LCT, FBT, fuel credits, PAYG instalment',
                            style: context.text.bodySmall!
                                .copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    if (r['8A'] != 0 || r['8B'] != 0)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text(
                          '8A ${money(r['8A'])} · 8B ${money(r['8B'])}',
                          style: context.text.labelSmall!.copyWith(
                            fontSize: 9,
                            letterSpacing: 0,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    Icon(_showMore ? Icons.expand_less : Icons.expand_more,
                        size: 20),
                  ],
                ),
              ),
            ),
          ),
          if (_showMore)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DividerLine(),
                  const SizedBox(height: 12),
                  Text('AMOUNTS YOU OWE',
                      style: context.text.labelSmall!
                          .copyWith(letterSpacing: 1, color: context.scheme.primary)),
                  const SizedBox(height: 8),
                  _fieldGrid([
                    _field('1C', 'WET'),
                    _field('1E', 'Luxury car tax'),
                    _field('5A', 'PAYG instalment'),
                    _field('6A', 'FBT instalment'),
                    _field('7', 'Deferred instalment'),
                    _field('7C', 'Fuel over-claim'),
                  ]),
                  const SizedBox(height: 6),
                  Text('AMOUNTS THE ATO OWES YOU',
                      style: context.text.labelSmall!
                          .copyWith(letterSpacing: 1, color: context.scheme.primary)),
                  const SizedBox(height: 8),
                  _fieldGrid([
                    _field('1D', 'WET refundable'),
                    _field('1F', 'LCT refundable'),
                    _field('5B', 'PAYG variation'),
                    _field('6B', 'FBT variation'),
                    _field('7D', 'Fuel tax credit'),
                  ]),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _cardHeader(
      BuildContext context, IconData icon, String title, String caption) {
    return Row(
      children: [
        IconBadge(
          icon: icon,
          background: context.scheme.surface.withValues(alpha: 0.7),
          foreground: context.scheme.primary,
          size: 38,
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: context.text.titleMedium!.copyWith(fontSize: 15)),
              const SizedBox(height: 1),
              Text(caption, style: context.text.bodySmall!.copyWith(fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fieldGrid(List<Widget> fields) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final two = constraints.maxWidth > 350;
        if (!two) {
          return Column(
            children: [
              for (final field in fields)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: field,
                ),
            ],
          );
        }
        return Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            for (final field in fields)
              SizedBox(
                width: (constraints.maxWidth - 9) / 2,
                child: field,
              ),
          ],
        );
      },
    );
  }

  Widget _field(String key, String label) {
    return TextField(
      controller: _fields[key],
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
      ],
      onChanged: (_) => setState(() {}),
      style: context.text.bodyMedium!.copyWith(
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      decoration: InputDecoration(
        labelText: '$key · $label',
        labelStyle: context.text.bodySmall!.copyWith(fontSize: 10.5),
        hintText: '0.00',
        prefixText: r'$ ',
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
      ),
    );
  }

  Widget _computedRow(
    BuildContext context,
    String code,
    String label,
    double value, {
    bool emphasize = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label, style: context.text.bodyMedium!.copyWith(fontSize: 13)),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: context.scheme.surface.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(code,
                style: context.text.labelSmall!
                    .copyWith(fontSize: 9, letterSpacing: 0.3)),
          ),
          const Spacer(),
          Text(
            money(value),
            style: moneyStyle(context,
                size: emphasize ? 16 : 14,
                weight: FontWeight.w800,
                color: emphasize ? context.scheme.primary : null),
          ),
        ],
      ),
    );
  }

  Widget _resultPanel(BuildContext context, calc.CalculatorResult r) {
    final owes = r['9'] > 0.005;
    final refund = r['9'] < -0.005;
    final color = owes
        ? context.scheme.error
        : refund
            ? context.tint.ok
            : context.scheme.onSurface;
    return Material(
      color: context.scheme.surface,
      child: InkWell(
        onTap: () => _showWorkings(r),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: context.scheme.outlineVariant),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (r.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline,
                          size: 15, color: context.scheme.error),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(r.error!,
                            style: context.text.bodySmall!.copyWith(
                                color: context.scheme.error, fontSize: 11.5)),
                      ),
                    ],
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          owes
                              ? 'PAYMENT TO THE ATO'
                              : refund
                                  ? 'REFUND TO YOU'
                                  : 'PAYMENT OR REFUND',
                          style: context.text.labelSmall!.copyWith(
                            fontSize: 9,
                            letterSpacing: 1.2,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          money(r['9'].abs()),
                          style: context.text.displayMedium!.copyWith(
                            fontSize: 34,
                            height: 1.05,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _miniPair(context, '8A you owe', r['8A']),
                      const SizedBox(height: 3),
                      _miniPair(context, '8B ATO owes', r['8B']),
                    ],
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.keyboard_arrow_up,
                      size: 18, color: context.scheme.onSurfaceVariant),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniPair(BuildContext context, String label, double value) {
    return Row(
      children: [
        Text(label,
            style: context.text.bodySmall!.copyWith(fontSize: 10)),
        const SizedBox(width: 5),
        Text(money(value),
            style: moneyStyle(context, size: 11.5, weight: FontWeight.w700)),
      ],
    );
  }

  Future<void> _showWorkings(calc.CalculatorResult r) async {
    final lines = [
      '1A = ${r.oneAWorking}',
      '1B = ${r.oneBWorking}',
      'W5 = ${r.w5Working}',
      '8A = ${money(r['8A'])}',
      '8B = ${money(r['8B'])}',
      '9 = 8A ${money(r['8A'])} - 8B ${money(r['8B'])} = ${money(r['9'])}',
    ];
    await showBasSheet<void>(
      context,
      builder: (ctx) => SheetBody(
        children: [
          SheetHeader(
            'How the numbers work',
            subtitle: 'Scratch calculation — nothing is saved',
          ),
          SectionCard(
            color: ctx.tint.bas,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: Text(
                      line,
                      style: ctx.text.bodySmall!.copyWith(
                        fontSize: 12.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _copySummary(r);
            },
            icon: const Icon(Icons.content_copy, size: 18),
            label: const Text('Copy summary'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await shareText(
                lines.join('\n'),
                subject: 'BAS calculator summary',
              );
            },
            icon: const Icon(Icons.ios_share, size: 18),
            label: const Text('Share workings'),
          ),
        ],
      ),
    );
  }

  Future<void> _copySummary(calc.CalculatorResult r) async {
    final text = [
      'BAS calculator',
      '1A GST on sales: ${money(r['1A'])}',
      '1B GST on purchases: ${money(r['1B'])}',
      'W5 Total withheld: ${money(r['W5'])}',
      '8A Amounts you owe: ${money(r['8A'])}',
      '8B Amounts the ATO owes: ${money(r['8B'])}',
      '9 Payment or refund: ${money(r['9'])}',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Calculator summary copied')),
      );
    }
  }

  Future<void> _loadFromWorksheet() async {
    final controller = widget.controller;
    final ws = controller.worksheet!;
    final values = controller.basValues;
    setState(() {
      for (final key in ['G1', 'G2', 'G3', 'G10', 'G11', 'W1', 'W2', 'W3', 'W4']) {
        final value = values[key] ?? 0;
        _fields[key]!.text = value == 0 ? '' : decimal(value);
      }
      for (final key in _moreKeys) {
        final value = controller.selectedQuarter == 0
            ? (values[key] ?? 0)
            : controller.extraValue(key, controller.selectedQuarter);
        _fields[key]!.text = value == 0 ? '' : decimal(value);
      }
      final option = controller.selectedQuarter > 0
          ? controller.extraValue('gst_option', controller.selectedQuarter)
          : 0;
      _gstOption = option.round() == 3 ? 3 : 1;
      _g1IncludesGst = true;
    });
    if (mounted) {
      final period = controller.isAnnual
          ? 'Annual'
          : bas.quarterShort[controller.selectedQuarter];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Loaded $period from FY ${ws.fy}')),
      );
    }
  }

  void _clear() {
    setState(() {
      for (final c in _fields.values) {
        c.clear();
      }
      _gstOption = 1;
      _g1IncludesGst = true;
      _showMore = false;
    });
  }
}
