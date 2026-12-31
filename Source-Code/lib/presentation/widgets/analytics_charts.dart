import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/usecases/build_analytics_summary.dart';
import '../utils/expense_style.dart';
import 'app_card.dart';

/// Rounded vertical bar chart showing monthly expense totals.
class MonthlyExpenseBarChart extends StatelessWidget {
  const MonthlyExpenseBarChart({super.key, required this.points});

  final List<MonthlyExpensePoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final maxAmount = points.fold<double>(
      0.0,
      (currentMax, point) => point.amount > currentMax ? point.amount : currentMax,
    );

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart_rounded, color: colors.primary, size: 20),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Monthly expenses',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                'Last ${points.length} months',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 176,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: points.map((point) {
                final ratio = maxAmount > 0 ? point.amount / maxAmount : 0.0;
                final barHeight = maxAmount > 0 ? (ratio * 116).clamp(8.0, 116.0) : 6.0;
                final isPeak = maxAmount > 0 && point.amount == maxAmount;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            point.amount > 0
                                ? _compactCurrency(point.amount)
                                : '₹0',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isPeak
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                              fontWeight:
                                  isPeak ? FontWeight.w800 : FontWeight.w500,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: barHeight,
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8),
                              bottom: Radius.circular(4),
                            ),
                            gradient: point.amount > 0
                                ? LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: isPeak
                                        ? const [
                                            AppColors.secondary,
                                            AppColors.primaryDeep,
                                          ]
                                        : [
                                            colors.primary
                                                .withValues(alpha: 0.65),
                                            colors.primary
                                                .withValues(alpha: 0.35),
                                          ],
                                  )
                                : null,
                            color: point.amount > 0
                                ? null
                                : colors.outlineVariant.withValues(alpha: 0.35),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          point.monthLabel,
                          maxLines: 1,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isPeak
                                ? colors.onSurface
                                : colors.onSurfaceVariant,
                            fontWeight:
                                isPeak ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String _compactCurrency(double amount) {
    if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}k';
    }
    return '₹${amount.toStringAsFixed(0)}';
  }
}

/// Custom-painted donut chart displaying category-wise spending shares.
class CategoryDonutChart extends StatelessWidget {
  const CategoryDonutChart({
    super.key,
    required this.slices,
    required this.totalExpenses,
  });

  final List<CategorySpendingSlice> slices;
  final double totalExpenses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.donut_large_rounded, color: colors.primary, size: 20),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Category-wise spending',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (slices.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Text(
                  'Add expenses to view category breakdown.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else ...[
            Center(
              child: SizedBox(
                width: 156,
                height: 156,
                child: CustomPaint(
                  painter: _CategoryDonutPainter(
                    slices: slices,
                    trackColor: colors.outlineVariant.withValues(alpha: 0.3),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Total',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.format(
                                totalExpenses,
                                decimals: 0,
                              ),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            for (var i = 0; i < slices.length; i++) ...[
              _LegendRow(
                color: ExpenseStyle.categoryColor(slices[i].category),
                label: ExpenseStyle.categoryLabel(slices[i].category),
                amount: CurrencyFormatter.format(slices[i].amount, decimals: 0),
                percent: '${slices[i].percentage.toStringAsFixed(1)}%',
              ),
              if (i < slices.length - 1) const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ],
      ),
    );
  }
}

class _CategoryDonutPainter extends CustomPainter {
  const _CategoryDonutPainter({
    required this.slices,
    required this.trackColor,
  });

  final List<CategorySpendingSlice> slices;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 18.0;
    final rect = (Offset.zero & size).deflate(stroke * 0.65);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    var startAngle = -math.pi / 2;
    for (final slice in slices) {
      final sweep = (slice.percentage / 100.0) * math.pi * 2;
      if (sweep <= 0) continue;
      final paint = Paint()
        ..color = ExpenseStyle.categoryColor(slice.category)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _CategoryDonutPainter oldDelegate) =>
      oldDelegate.slices != slices || oldDelegate.trackColor != trackColor;
}

/// Horizontal proportional bar chart comparing contributions per group.
class GroupContributionChart extends StatelessWidget {
  const GroupContributionChart({super.key, required this.items});

  final List<GroupContributionItem> items;

  static const List<Color> _palette = [
    AppColors.primarySeed,
    AppColors.travel,
    AppColors.food,
    AppColors.home,
    AppColors.utilities,
    AppColors.accent,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.groups_rounded, color: colors.primary, size: 20),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Group contributions',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (items.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Text(
                  'No group contributions recorded yet.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            for (var i = 0; i < items.length; i++) ...[
              Builder(
                builder: (context) {
                  final item = items[i];
                  final tint = _palette[i % _palette.length];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.groupName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '${CurrencyFormatter.format(item.amount, decimals: 0)} (${item.percentage.toStringAsFixed(0)}%)',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: tint,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: (item.percentage / 100.0).clamp(0.0, 1.0),
                          minHeight: 8,
                          color: tint,
                          backgroundColor:
                              colors.outlineVariant.withValues(alpha: 0.35),
                        ),
                      ),
                    ],
                  );
                },
              ),
              if (i < items.length - 1) const SizedBox(height: AppSpacing.md),
            ],
        ],
      ),
    );
  }
}

/// Radial progress gauge summarizing collected vs remaining payments.
class PaymentProgressGauge extends StatelessWidget {
  const PaymentProgressGauge({super.key, required this.report});

  final AnalyticsReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;
    final fraction = report.paymentCompletionFraction;
    final percentText = '${(fraction * 100).round()}%';

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.track_changes_rounded, color: colors.primary, size: 20),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Payment progress',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 290;
              final gauge = SizedBox(
                width: 112,
                height: 112,
                child: CustomPaint(
                  painter: _RadialGaugePainter(
                    fraction: fraction,
                    activeColor: AppColors.positiveFor(brightness),
                    trackColor: colors.outlineVariant.withValues(alpha: 0.35),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          percentText,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.positiveFor(brightness),
                          ),
                        ),
                        Text(
                          'settled',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );

              final details = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StatusMetricRow(
                    color: AppColors.positiveFor(brightness),
                    label: 'Collected (${report.paidCount} paid)',
                    value: CurrencyFormatter.format(
                      report.totalPaymentCollected,
                      decimals: 0,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _StatusMetricRow(
                    color: AppColors.negativeFor(brightness),
                    label: 'Remaining (${report.unpaidCount} unpaid)',
                    value: CurrencyFormatter.format(
                      report.remainingPaymentBalance,
                      decimals: 0,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _StatusMetricRow(
                    color: colors.primary,
                    label: 'Total tracked',
                    value: CurrencyFormatter.format(
                      report.totalPaymentDue,
                      decimals: 0,
                    ),
                  ),
                ],
              );

              if (stacked) {
                return Column(
                  children: [
                    gauge,
                    const SizedBox(height: AppSpacing.lg),
                    details,
                  ],
                );
              }
              return Row(
                children: [
                  gauge,
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(child: details),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RadialGaugePainter extends CustomPainter {
  const _RadialGaugePainter({
    required this.fraction,
    required this.activeColor,
    required this.trackColor,
  });

  final double fraction;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 11.0;
    final rect = (Offset.zero & size).deflate(stroke * 0.7);
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    if (fraction <= 0) return;
    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * fraction, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _RadialGaugePainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.trackColor != trackColor;
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.amount,
    required this.percent,
  });

  final Color color;
  final String label;
  final String amount;
  final String percent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          amount,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          '($percent)',
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _StatusMetricRow extends StatelessWidget {
  const _StatusMetricRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs + 2),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          value,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
