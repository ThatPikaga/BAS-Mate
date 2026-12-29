import 'package:material_ui/material_ui.dart';

import '../../core/bas.dart' as bas;
import '../../core/money.dart';
import '../../core/rules.dart';
import '../../data/app_controller.dart';
import '../exporters.dart';
import '../home/extras_sheet.dart';
import '../records/add_transaction_flow.dart';
import '../settings/worksheet_sheets.dart';
import 'insights.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/period_bar.dart';

class BasScreen extends StatelessWidget {
  final AppController controller;
  final VoidCallback? onOpenRecords;

  const BasScreen({super.key, required this.controller, this.onOpenRecords});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final ws = controller.worksheet;
        if (ws == null) {
          return const Scaffold(
            body: EmptyState(
              icon: Icons.folder_off_outlined,
              title: 'No worksheet',
              message: 'Open or create a worksheet to see the BAS.',
            ),
          );
        }
        final v = controller.basValues;
        final hasRows = controller.income.isNotEmpty ||
            controller.expenses.isNotEmpty ||
            controller.wages.isNotEmpty;
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 66,
            leadingWidth: 58,
            leading: Padding(
              padding: const EdgeInsets.only(left: 14, top: 10, bottom: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.asset('assets/branding/icon.png',
                    fit: BoxFit.cover),
              ),
            ),
            title: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => showWorksheetPicker(context, controller),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            ws.businessName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleMedium!.copyWith(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(left: 2),
                          child: Icon(Icons.expand_more, size: 17),
                        ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'FY ${ws.fy}  ·  ${controller.isAnnual ? 'Annual' : bas.quarterShort[controller.selectedQuarter]}'
                      '  ·  ${controller.income.length + controller.expenses.length + controller.wages.length} rows',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall!.copyWith(fontSize: 10.8),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              Badge(
                isLabelVisible: controller.warnings.isNotEmpty,
                label: Text('${controller.warnings.length}'),
                backgroundColor: context.tint.warningFg,
                child: IconButton(
                  tooltip: 'Data health',
                  icon: const Icon(Icons.monitor_heart_outlined),
                  onPressed: () => showDataHealthSheet(context, controller),
                ),
              ),
              IconButton(
                tooltip: 'Share BAS',
                icon: const Icon(Icons.ios_share),
                onPressed: () => showBasShareSheet(context, controller),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              const SizedBox(height: 4),
              PeriodBar(
                selected: controller.selectedQuarter,
                onChanged: controller.setQuarter,
                fyEnd: ws.taxYear,
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _HeroCard(controller: controller, values: v),
                        const SizedBox(height: 10),
                        DeadlineCard(controller: controller),
                        const SizedBox(height: 14),
                        _quickActions(context),
                        if (!hasRows) ...[
                          const SizedBox(height: 14),
                          _firstRowsHint(context),
                        ],
                        if (controller.warnings.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          WarningBanner(
                            title:
                                '${controller.warnings.length} row${controller.warnings.length == 1 ? '' : 's'} need a check',
                            message:
                                'Dates outside the year, missing categories, 0% business use or negative amounts.',
                            onTap: () =>
                                showDataHealthSheet(context, controller),
                          ),
                        ],
                        const SizedBox(height: 10),
                        SmartChecksCard(controller: controller),
                        for (final group in bas.basGroups)
                          _GroupCard(
                            controller: controller,
                            group: group,
                            values: v,
                          ),
                        _OtherLabelsCard(controller: controller),
                        const SizedBox(height: 12),
                        _QualityCard(controller: controller),
                        const SizedBox(height: 12),
                        _SuperCard(controller: controller),
                        const SizedBox(height: 18),
                        _footer(context, ws),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _quickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            key: const Key('quick-income'),
            icon: Icons.south_west,
            label: 'Income',
            tint: context.tint.income,
            ink: context.scheme.primary,
            onTap: () => openAddTransactionFlow(
              context,
              controller,
              kind: 'income',
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickAction(
            key: const Key('quick-expense'),
            icon: Icons.north_east,
            label: 'Expense',
            tint: context.tint.expense,
            ink: const Color(0xFFA95F26),
            onTap: () => openAddTransactionFlow(
              context,
              controller,
              kind: 'expenses',
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickAction(
            key: const Key('quick-wages'),
            icon: Icons.person_add_alt_1_outlined,
            label: 'Wage',
            tint: context.tint.wages,
            ink: const Color(0xFF8F710F),
            onTap: () => openAddTransactionFlow(
              context,
              controller,
              kind: 'wages',
            ),
          ),
        ),
      ],
    );
  }

  Widget _firstRowsHint(BuildContext context) {
    return SectionCard(
      color: context.tint.bas,
      borderColor: context.tint.basHead,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(
            icon: Icons.auto_awesome_outlined,
            background: context.scheme.surface.withValues(alpha: 0.7),
            foreground: context.scheme.primary,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your BAS starts with one row',
                    style: context.text.titleMedium!.copyWith(fontSize: 14)),
                const SizedBox(height: 3),
                Text(
                  'Add income, an expense or a wage — G1, 1A, 1B, W1 and 9 '
                  'work themselves out as you go.',
                  style: context.text.bodySmall!.copyWith(fontSize: 11.8),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: onOpenRecords,
                  icon: const Icon(Icons.list_alt, size: 17),
                  label: const Text('Open records'),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context, dynamic ws) {
    final rules = controller.atoRules;
    final checked = rules.checkedOn.isEmpty
        ? 'bundled rates'
        : 'rate table checked ${_shortDate(rules.checkedOn)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Calculated from your .qbs data and the ATO $checked. '
          'Every edit makes a timestamped backup inside the app.',
          style: context.text.bodySmall!.copyWith(fontSize: 10.8),
        ),
        const SizedBox(height: 6),
        Text(
          'Not tax advice. OpenAusBAS does not lodge anything — check every '
          'figure against the ATO or your accountant.',
          style: context.text.bodySmall!.copyWith(
            fontSize: 10.8,
            color: context.tint.warningFg,
          ),
        ),
      ],
    );
  }

  String _shortDate(String iso) {
    final date = DateTime.tryParse(iso);
    if (date == null) return iso;
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _HeroCard extends StatelessWidget {
  final AppController controller;
  final Map<String, double> values;

  const _HeroCard({required this.controller, required this.values});

  @override
  Widget build(BuildContext context) {
    final nine = values['9'] ?? 0;
    final owes = nine > 0.005;
    final refund = nine < -0.005;
    final zero = !owes && !refund;
    final tint = context.tint;
    final scheme = context.scheme;
    final quarter = controller.selectedQuarter;
    final fy = controller.worksheet!.taxYear;
    final periodText = quarter == 0
        ? 'FY ${fy - 1}–${(fy % 100).toString().padLeft(2, '0')}'
        : _range(quarter, fy);

    final ink = zero ? scheme.onSurface : tint.heroInk;
    final muted = ink.withValues(alpha: zero ? 0.6 : 0.72);

    final gradient = zero
        ? LinearGradient(colors: [tint.bas, tint.bas])
        : owes
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: context.isDark
                    ? [const Color(0xFF2A3542), const Color(0xFF182028)]
                    : [const Color(0xFF33475F), const Color(0xFF1C2A3A)],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [tint.heroStart, tint.heroEnd],
              );

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: zero
              ? tint.basHead.withValues(alpha: context.isDark ? 1 : 0.7)
              : Colors.transparent,
        ),
        boxShadow: zero
            ? null
            : [
                BoxShadow(
                  color: (owes ? const Color(0xFF1C2A3A) : tint.heroEnd)
                      .withValues(alpha: context.isDark ? 0.28 : 0.3),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: zero
                      ? tint.sunken
                      : owes
                          ? const Color(0xFFF0B64C)
                          : tint.heroInk,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      owes
                          ? Icons.north_east
                          : refund
                              ? Icons.south_west
                              : Icons.check,
                      size: 12,
                      color: zero
                          ? scheme.onSurface
                          : owes
                              ? const Color(0xFF33230A)
                              : tint.heroEnd,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      owes
                          ? 'PAYMENT DUE'
                          : refund
                              ? 'REFUND TO YOU'
                              : 'ALL SQUARE',
                      style: context.text.labelSmall!.copyWith(
                        fontSize: 8.8,
                        letterSpacing: 0.9,
                        color: zero
                            ? scheme.onSurface
                            : owes
                                ? const Color(0xFF33230A)
                                : tint.heroEnd,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  periodText,
                  textAlign: TextAlign.right,
                  style: context.text.bodySmall!.copyWith(
                    fontSize: 10.5,
                    color: muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            money(nine.abs()),
            style: context.text.displayLarge!.copyWith(
              fontSize: 46,
              color: ink,
              height: 1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            owes
                ? 'You owe the ATO'
                : refund
                    ? 'The ATO owes you'
                    : 'Nothing to pay or refund',
            style: context.text.bodyMedium!.copyWith(
              color: muted,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Payment or refund (9)',
            style: context.text.labelSmall!.copyWith(
              color: muted.withValues(alpha: 0.85),
              fontSize: 9,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: zero
                  ? tint.sunken
                  : tint.heroInk.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: StatPair(
                    label: '8A  YOU OWE',
                    value: money(values['8A'] ?? 0),
                    valueColor: ink,
                  ),
                ),
                Container(
                  width: 1,
                  height: 26,
                  color: muted.withValues(alpha: 0.25),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatPair(
                    label: '8B  ATO OWES',
                    value: money(values['8B'] ?? 0),
                    valueColor: ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          QuarterChart(
            values: controller.quarterNet,
            selected: quarter,
            onSelect: controller.setQuarter,
            barColor: muted.withValues(alpha: 0.35),
            selectedBarColor: zero ? scheme.primary : tint.heroInk,
            labelColor: muted,
            amountColor: muted.withValues(alpha: 0.9),
            baselineColor: muted.withValues(alpha: 0.25),
          ),
        ],
      ),
    );
  }

  String _range(int quarter, int fy) => switch (quarter) {
        1 => 'Jul–Sep ${fy - 1}',
        2 => 'Oct–Dec ${fy - 1}',
        3 => 'Jan–Mar $fy',
        _ => 'Apr–Jun $fy',
      };
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color tint;
  final Color ink;
  final VoidCallback onTap;

  const _QuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.tint,
    required this.ink,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.tint.basHead.withValues(alpha: context.isDark ? 1 : 0.35),
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 19, color: ink),
              const SizedBox(height: 4),
              Text(
                label,
                style: context.text.labelMedium!.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final AppController controller;
  final bas.BasGroup group;
  final Map<String, double> values;

  const _GroupCard({
    required this.controller,
    required this.group,
    required this.values,
  });

  @override
  Widget build(BuildContext context) {
    final tint = context.tint;
    final (background, head, accent, icon) = switch (group.title) {
      'Sales' => (tint.income, tint.incomeHead, context.scheme.primary,
          Icons.trending_up),
      'Purchases' => (tint.expense, tint.expenseHead, const Color(0xFFA95F26),
          Icons.shopping_bag_outlined),
      _ => (tint.wages, tint.wagesHead, const Color(0xFF8F710F),
          Icons.people_outline),
    };
    final quarter = controller.selectedQuarter;
    final gstOption = quarter > 0
        ? controller.extraValue('gst_option', quarter)
        : 0;
    final rows = <Widget>[];
    for (final key in group.keys) {
      if (key == 'W4' && (values[key] ?? 0).abs() < 0.005) continue;
      final isExtra = key == '5A';
      rows.add(
        BasRow(
          label: bas.basLabels[key] ?? key,
          code: key,
          value: values[key] ?? 0,
          emphasis: key == '1A' || key == '1B' || key == 'W5',
          onTap: isExtra
              ? () => showExtrasSheet(
                    context,
                    controller,
                    initialQuarter:
                        quarter > 0 ? quarter : controller.currentQuarter ?? 1,
                  )
              : null,
        ),
      );
    }

    final note = switch (group.title) {
      'Sales' => gstOption.round() == 3
          ? 'GST option 3 is set: 1A uses the instalment amount, not G1 ÷ 11.'
          : '1A is the GST inside G1 − G2 − G3 (one eleventh).',
      'Purchases' =>
        '1B is the business share of the GST paid on G10 and G11.',
      _ =>
        'W5 = W2 + W3 + W4. Tap 5A to enter the PAYG instalment.',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: head.withValues(alpha: context.isDark ? 1 : 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(
                icon: icon,
                background: head.withValues(alpha: context.isDark ? 0.7 : 0.6),
                foreground: accent,
                size: 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(group.title,
                        style: context.text.titleMedium!.copyWith(fontSize: 14.5)),
                    const SizedBox(height: 1),
                    Text(group.caption,
                        style: context.text.bodySmall!.copyWith(fontSize: 10.8)),
                  ],
                ),
              ),
              if (group.title == 'Sales')
                Text(
                  money(values['G1'] ?? 0),
                  style: moneyStyle(context,
                      size: 15, weight: FontWeight.w800, color: accent),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ...rows,
          DividerLine(),
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Text(note,
                style: context.text.bodySmall!.copyWith(fontSize: 10.3)),
          ),
        ],
      ),
    );
  }
}

class _OtherLabelsCard extends StatelessWidget {
  final AppController controller;

  const _OtherLabelsCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final values = controller.basValues;
    final shown = [
      for (final key in bas.otherLabelKeys)
        if ((values[key] ?? 0).abs() > 0.005) key,
    ];
    final quarter = controller.selectedQuarter;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
      decoration: BoxDecoration(
        color: context.scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.tune, size: 18, color: context.scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Other ATO labels',
                    style: context.text.titleMedium!.copyWith(fontSize: 14)),
              ),
              TextButton(
                onPressed: () => showExtrasSheet(
                  context,
                  controller,
                  initialQuarter: quarter > 0
                      ? quarter
                      : (controller.currentQuarter ?? 1),
                ),
                child: const Text('Adjust'),
              ),
            ],
          ),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 26, bottom: 2),
              child: Text(
                'None recorded. WET, LCT, FBT, fuel credits and PAYG '
                'instalments live here when you need them.',
                style: context.text.bodySmall!.copyWith(fontSize: 10.8),
              ),
            )
          else
            for (final key in shown)
              BasRow(
                label: bas.basLabels[key] ?? key,
                code: key,
                value: values[key] ?? 0,
                onTap: () => showExtrasSheet(
                  context,
                  controller,
                  initialQuarter: quarter > 0
                      ? quarter
                      : (controller.currentQuarter ?? 1),
                ),
              ),
        ],
      ),
    );
  }
}

class _QualityCard extends StatelessWidget {
  final AppController controller;

  const _QualityCard({required this.controller});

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
            icon: ok ? Icons.check_circle_outline : Icons.report_problem_outlined,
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
                      fontSize: 13, fontWeight: FontWeight.w700),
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
          Icon(Icons.chevron_right,
              size: 19, color: context.scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

class _SuperCard extends StatelessWidget {
  final AppController controller;

  const _SuperCard({required this.controller});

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
            foreground: const Color(0xFF8F710F),
            size: 34,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Super estimate',
                    style: context.text.bodyMedium!.copyWith(
                        fontSize: 13, fontWeight: FontWeight.w700)),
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
