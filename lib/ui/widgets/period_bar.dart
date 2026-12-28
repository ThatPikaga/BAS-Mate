import 'package:material_ui/material_ui.dart';

import '../../core/bas.dart';
import '../../core/money.dart';
import '../theme/app_theme.dart';

/// Q1–Q4 + Year selector. Five compact pills scroll sideways on narrow phones.
class PeriodBar extends StatelessWidget {
  final int selected; // 0 = annual
  final ValueChanged<int> onChanged;
  final int fyEnd;

  const PeriodBar({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.fyEnd,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return SizedBox(
      height: 62,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final q in [1, 2, 3, 4])
            _PeriodPill(
              code: quarterShort[q]!,
              caption: quarterMonths[q]!,
              selected: selected == q,
              onTap: () => onChanged(q),
              onColor: scheme.onPrimary,
            ),
          _PeriodPill(
            code: 'Year',
            caption: 'FY ${fyEnd - 1}–${(fyEnd % 100).toString().padLeft(2, '0')}',
            selected: selected == 0,
            onTap: () => onChanged(0),
            onColor: scheme.onPrimary,
            wider: true,
          ),
        ],
      ),
    );
  }
}

class _PeriodPill extends StatelessWidget {
  final String code;
  final String caption;
  final bool selected;
  final VoidCallback onTap;
  final Color onColor;
  final bool wider;

  const _PeriodPill({
    required this.code,
    required this.caption,
    required this.selected,
    required this.onTap,
    required this.onColor,
    this.wider = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            width: wider ? 92 : 70,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? scheme.primary : scheme.surface,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: selected
                    ? scheme.primary
                    : context.tint.basHead.withValues(alpha: 0.7),
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: scheme.primary.withValues(alpha: 0.22),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  code,
                  style: context.text.titleMedium!.copyWith(
                    color: selected ? onColor : scheme.onSurface,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  caption,
                  maxLines: 1,
                  style: context.text.labelSmall!.copyWith(
                    fontSize: 9,
                    letterSpacing: 0.1,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? onColor.withValues(alpha: 0.8)
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Four bars showing the payment/refund in each quarter. Tap a bar to switch
/// to that quarter. Sign matters: negative bars hang below the baseline.
class QuarterChart extends StatelessWidget {
  final Map<int, double> values;
  final int selected;
  final ValueChanged<int> onSelect;
  final Color barColor;
  final Color selectedBarColor;
  final Color labelColor;
  final Color amountColor;
  final Color baselineColor;

  const QuarterChart({
    super.key,
    required this.values,
    required this.selected,
    required this.onSelect,
    required this.barColor,
    required this.selectedBarColor,
    required this.labelColor,
    required this.amountColor,
    required this.baselineColor,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            final index = ((details.localPosition.dx / width) * 4)
                .floor()
                .clamp(0, 3);
            onSelect(index + 1);
          },
          child: CustomPaint(
            size: Size(width, 96),
            painter: _QuarterPainter(
              values: values,
              selected: selected,
              barColor: barColor,
              selectedBarColor: selectedBarColor,
              labelColor: labelColor,
              amountColor: amountColor,
              baselineColor: baselineColor,
              labelStyle: context.text.labelSmall!.copyWith(
                fontSize: 9.5,
                fontFamily: 'Manrope',
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
              amountStyle: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: amountColor,
                fontFeatures: const [FontFeature.tabularFigures()],
                letterSpacing: -0.2,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuarterPainter extends CustomPainter {
  final Map<int, double> values;
  final int selected;
  final Color barColor;
  final Color selectedBarColor;
  final Color labelColor;
  final Color amountColor;
  final Color baselineColor;
  final TextStyle labelStyle;
  final TextStyle amountStyle;

  _QuarterPainter({
    required this.values,
    required this.selected,
    required this.barColor,
    required this.selectedBarColor,
    required this.labelColor,
    required this.amountColor,
    required this.baselineColor,
    required this.labelStyle,
    required this.amountStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const labelHeight = 18.0;
    final chartHeight = size.height - labelHeight;
    final slot = size.width / 4;
    final maxAbs = values.values
        .map((v) => v.abs())
        .fold<double>(0, (a, b) => a > b ? a : b);
    final hasNegative = values.values.any((v) => v < -0.005);
    final hasPositive = values.values.any((v) => v > 0.005);

    // Keep the baseline in the middle-ish so both directions have room.
    final double baseline;
    if (hasNegative && hasPositive) {
      baseline = chartHeight * 0.55;
    } else if (hasNegative) {
      baseline = chartHeight * 0.18;
    } else {
      baseline = chartHeight * 0.88;
    }

    final baselinePaint = Paint()
      ..color = baselineColor
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, baseline),
      Offset(size.width, baseline),
      baselinePaint,
    );

    for (var i = 1; i <= 4; i++) {
      final value = values[i] ?? 0;
      final centerX = slot * (i - 0.5);
      final isSelected = selected == i;
      final barWidth = (slot * 0.42).clamp(12.0, 30.0);

      var height = 3.0;
      if (maxAbs >= 0.005) {
        final available = value >= 0 ? baseline : chartHeight - baseline;
        height = (value.abs() / maxAbs) * available * 0.72;
        height = height.clamp(3.0, available * 0.78);
      }

      final rect = value >= 0
          ? Rect.fromLTWH(
              centerX - barWidth / 2, baseline - height, barWidth, height)
          : Rect.fromLTWH(
              centerX - barWidth / 2, baseline, barWidth, height);

      final radius = Radius.circular(barWidth / 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, radius),
        Paint()..color = isSelected ? selectedBarColor : barColor,
      );

      // Quarter label.
      final label = TextPainter(
        text: TextSpan(text: quarterShort[i], style: labelStyle.copyWith(color: labelColor)),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: slot);
      label.paint(
        canvas,
        Offset(centerX - label.width / 2, size.height - labelHeight + 3),
      );

      // Amount above a positive bar / below a negative bar.
      if (value.abs() >= 1) {
        final amount = TextPainter(
          text: TextSpan(
              text: compactMoney(value),
              style: amountStyle.copyWith(color: amountColor)),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: slot * 0.98);
        final y = value >= 0
            ? (baseline - height - 13).clamp(0.0, chartHeight - 12)
            : (baseline + height + 2).clamp(0.0, chartHeight - 12);
        amount.paint(
          canvas,
          Offset(centerX - amount.width / 2, y),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QuarterPainter oldDelegate) {
    return oldDelegate.selected != selected ||
        oldDelegate.values != values ||
        oldDelegate.barColor != barColor ||
        oldDelegate.selectedBarColor != selectedBarColor;
  }
}
