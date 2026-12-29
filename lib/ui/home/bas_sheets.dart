import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bas.dart' as bas;
import '../../core/money.dart';
import '../../core/reports.dart';
import '../../data/app_controller.dart';
import '../exporters.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'extras_sheet.dart';

/// Titles for the single amounts that can be edited from the BAS tab.
const Map<String, String> editTitles = {
  '1C': 'Wine equalisation tax',
  '1D': 'Wine equalisation tax refundable',
  '1E': 'Luxury car tax',
  '1F': 'Luxury car tax refundable',
  '5B': 'Credit from PAYG instalment variation',
  '6A': 'FBT instalment',
  '6B': 'Credit from FBT instalment variation',
  '7': 'Deferred company instalment',
  '7C': 'Fuel tax credit over-claim',
  '7D': 'Fuel tax credit',
  'W4': 'Withheld, no ABN quoted',
  'G21': 'GST instalment amount',
  'G23': 'Varied GST instalment amount',
};

/// Edits one amount for one quarter. Saving zero clears it.
Future<void> showAmountEditor(
  BuildContext context,
  AppController controller, {
  required String label,
  required int quarter,
}) {
  return showBasSheet<void>(
    context,
    builder: (_) =>
        _AmountEditor(controller: controller, label: label, quarter: quarter),
  );
}

/// PAYG income tax instalment (5A) settings for one quarter: T7, T8, T9 and
/// the variation reason code T4. 5A uses T9, then T8, then T7.
Future<void> showPaygSettings(
  BuildContext context,
  AppController controller, {
  required int quarter,
}) {
  return showBasSheet<void>(
    context,
    builder: (_) => _PaygSettings(controller: controller, quarter: quarter),
  );
}

/// Read-only GST and PAYG figures for each month, with a PDF share.
Future<void> showMonthlySummary(
  BuildContext context,
  AppController controller,
) {
  return showBasSheet<void>(
    context,
    builder: (_) => _MonthlySummary(controller: controller),
  );
}

class _AmountEditor extends StatefulWidget {
  final AppController controller;
  final String label;
  final int quarter;

  const _AmountEditor({
    required this.controller,
    required this.label,
    required this.quarter,
  });

  @override
  State<_AmountEditor> createState() => _AmountEditorState();
}

class _AmountEditorState extends State<_AmountEditor> {
  late final TextEditingController _text;
  String? _error;

  @override
  void initState() {
    super.initState();
    final current = widget.controller.extraValue(widget.label, widget.quarter);
    _text = TextEditingController(text: current == 0 ? '' : decimal(current));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final raw = _text.text.trim();
    final value = raw.isEmpty ? 0.0 : parseAmount(raw);
    if (value == null || value < 0) {
      setState(() => _error = 'Enter an amount of zero or more.');
      return;
    }
    try {
      widget.controller.saveExtras(widget.quarter, {
        widget.label: roundCents(value),
      });
    } catch (error) {
      setState(() => _error = error.toString());
      return;
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${widget.label} saved for ${bas.quarterShort[widget.quarter]}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = editTitles[widget.label] ?? widget.label;
    return SheetBody(
      children: [
        SheetHeader(
          'Edit ${widget.label}',
          subtitle: '$title · ${bas.quarterNames[widget.quarter]}',
        ),
        TextField(
          key: const Key('amount-editor-field'),
          controller: _text,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [ThousandsInputFormatter()],
          decoration: const InputDecoration(
            labelText: 'Amount',
            hintText: '0.00',
            prefixText: r'$ ',
          ),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 10),
        Text(
          'Saved for this quarter only. Enter 0 to clear it.',
          style: context.text.bodySmall!.copyWith(fontSize: 11.5),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(
            _error!,
            style: context.text.bodySmall!.copyWith(
              color: context.tint.bad,
              fontSize: 12.5,
            ),
          ),
        ],
        const SizedBox(height: 16),
        _SheetActions(onSave: _save),
      ],
    );
  }
}

class _PaygSettings extends StatefulWidget {
  final AppController controller;
  final int quarter;

  const _PaygSettings({required this.controller, required this.quarter});

  @override
  State<_PaygSettings> createState() => _PaygSettingsState();
}

class _PaygSettingsState extends State<_PaygSettings> {
  late final TextEditingController _t7;
  late final TextEditingController _t8;
  late final TextEditingController _t9;
  late final TextEditingController _t4;
  late final double _direct5a;
  String? _error;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    final q = widget.quarter;
    String text(String label) {
      final value = c.extraValue(label, q);
      return value == 0 ? '' : decimal(value);
    }

    _t7 = TextEditingController(text: text('T7'));
    _t8 = TextEditingController(text: text('T8'));
    _t9 = TextEditingController(text: text('T9'));
    _t4 = TextEditingController(
      text: c.extraValue('T4', q) == 0
          ? ''
          : c.extraValue('T4', q).round().toString(),
    );
    _direct5a = c.extraValue('5A', q);
  }

  @override
  void dispose() {
    _t7.dispose();
    _t8.dispose();
    _t9.dispose();
    _t4.dispose();
    super.dispose();
  }

  double? _amount(TextEditingController field) {
    final raw = field.text.trim();
    if (raw.isEmpty) return 0;
    final value = parseAmount(raw);
    return value == null || value < 0 ? null : roundCents(value);
  }

  void _save() {
    final t7 = _amount(_t7);
    final t8 = _amount(_t8);
    final t9 = _amount(_t9);
    if (t7 == null || t8 == null || t9 == null) {
      setState(() => _error = 'Enter amounts of zero or more.');
      return;
    }
    final t4 = int.tryParse(_t4.text.trim()) ?? 0;
    final values = <String, double>{
      'T7': t7,
      'T8': t8,
      'T9': t9,
      'T4': t4.toDouble(),
      // A direct 5A amount is replaced by these settings, as on desktop.
      if (_direct5a != 0) '5A': 0,
    };
    try {
      widget.controller.saveExtras(widget.quarter, values);
    } catch (error) {
      setState(() => _error = error.toString());
      return;
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'PAYG instalment settings saved for ${bas.quarterShort[widget.quarter]}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SheetBody(
      children: [
        SheetHeader(
          'PAYG instalment settings',
          subtitle: bas.quarterNames[widget.quarter],
        ),
        SectionCard(
          color: context.tint.warningBg,
          padding: const EdgeInsets.all(13),
          child: Text(
            'Enter the instalment the ATO supplied (T7). If you vary it, enter '
            'T8 or T9. 5A uses T9 if it is set, then T8, then T7.',
            style: context.text.bodySmall!.copyWith(
              color: context.tint.warningFg,
              fontSize: 12,
            ),
          ),
        ),
        if (_direct5a != 0) ...[
          const SizedBox(height: 10),
          Text(
            'A direct 5A amount of ${money(_direct5a)} is stored for this '
            'quarter. Saving replaces it with these settings.',
            style: context.text.bodySmall!.copyWith(
              color: context.tint.warningFg,
              fontSize: 12,
            ),
          ),
        ],
        const SizedBox(height: 14),
        _field(_t7, 'T7 · PAYG income tax instalment', 'pay-t7'),
        const SizedBox(height: 10),
        _field(_t8, 'T8 · Estimated tax for the year', 'pay-t8'),
        const SizedBox(height: 10),
        _field(_t9, 'T9 · Varied amount for the quarter', 'pay-t9'),
        const SizedBox(height: 10),
        TextField(
          key: const Key('pay-t4'),
          controller: _t4,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: 'T4 · Reason code (0 or blank for none)',
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(
            _error!,
            style: context.text.bodySmall!.copyWith(
              color: context.tint.bad,
              fontSize: 12.5,
            ),
          ),
        ],
        const SizedBox(height: 16),
        _SheetActions(onSave: _save),
      ],
    );
  }

  Widget _field(TextEditingController controller, String label, String key) {
    return TextField(
      key: Key(key),
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [ThousandsInputFormatter()],
      decoration: InputDecoration(
        labelText: label,
        hintText: '0.00',
        prefixText: r'$ ',
      ),
    );
  }
}

class _MonthlySummary extends StatelessWidget {
  final AppController controller;

  const _MonthlySummary({required this.controller});

  static const _keys = ['G1', '1A', '1B', 'W1', 'W5'];
  static const _headers = [
    'Month',
    'G1 Total sales',
    '1A GST on sales',
    '1B GST on purchases',
    'W1 Wages',
    'W5 Withheld',
  ];

  @override
  Widget build(BuildContext context) {
    final ws = controller.worksheet!;
    final months = bas.monthlyBas(
      income: controller.income,
      expenses: controller.expenses,
      wages: controller.wages,
      fyEnd: ws.taxYear,
    );
    final annual = bas.computeBas(
      income: controller.income,
      expenses: controller.expenses,
      wages: controller.wages,
      extras: controller.extras,
      fyEnd: ws.taxYear,
    );
    final rows = <List<String>>[
      for (final month in months)
        [month.name, for (final key in _keys) money(month.values[key] ?? 0)],
      ['Year', for (final key in _keys) money(annual[key] ?? 0)],
    ];
    final report = ReportResult(
      title: 'Monthly GST and PAYG summary',
      subtitle: 'FY ${ws.fy}',
      headers: _headers,
      rows: rows,
      boldRows: {rows.length - 1},
    );

    return SheetBody(
      children: [
        SheetHeader(
          'Monthly summary',
          subtitle: 'FY ${ws.fy} · GST and PAYG by month',
        ),
        Text(
          'Monthly figures are a guide for businesses that report monthly. '
          'They are not part of the quarterly BAS and are not sent anywhere.',
          style: context.text.bodySmall!.copyWith(
            color: context.tint.warningFg,
            fontSize: 11.5,
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            key: const Key('monthly-table'),
            columnSpacing: 18,
            headingRowHeight: 44,
            dataRowMinHeight: 34,
            dataRowMaxHeight: 34,
            columns: [
              for (var i = 0; i < _headers.length; i++)
                DataColumn(label: Text(_headers[i]), numeric: i > 0),
            ],
            rows: [
              for (var r = 0; r < rows.length; r++)
                DataRow(
                  cells: [
                    for (final cell in rows[r])
                      DataCell(
                        Text(
                          cell,
                          style: TextStyle(
                            fontWeight: r == rows.length - 1
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('monthly-share-pdf'),
                onPressed: () => guardAction(
                  context,
                  () => shareReportPdfFile(controller, report),
                ),
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: const Text('Share PDF'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SheetActions extends StatelessWidget {
  final VoidCallback onSave;

  const _SheetActions({required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton.icon(
            key: const Key('sheet-save'),
            onPressed: onSave,
            icon: const Icon(Icons.check, size: 18),
            label: const Text('Save'),
          ),
        ),
      ],
    );
  }
}
