import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../providers/money_provider.dart';

/// Tap a day to inspect its totals, even when both amounts are zero.
class CashflowBarChart extends StatefulWidget {
  final List<DailyCashflowPoint> points;

  const CashflowBarChart({super.key, required this.points});

  @override
  State<CashflowBarChart> createState() => _CashflowBarChartState();
}

class _CashflowBarChartState extends State<CashflowBarChart> {
  DateTime? selected;
  static const _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final points = widget.points;
    if (points.isEmpty) return const SizedBox.shrink();
    final active = points.firstWhere(
      (p) => DateUtils.isSameDay(p.day, selected),
      orElse: () => points.last,
    );
    final peak = points.fold<double>(
      0,
      (maximum, p) => math.max(maximum, math.max(p.income, p.expense)),
    );
    final income = AppTheme.income(context);
    final expense = theme.colorScheme.error;
    Widget bar(double amount, Color color) => Flexible(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        width: 12,
        height: peak == 0 || amount == 0 ? 0 : math.max(3, 100 * amount / peak),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
    Widget total(String label, Color color, double amount) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.circle, size: 9, color: color),
              const SizedBox(width: 6),
              Flexible(child: Text(label, style: theme.textTheme.bodySmall)),
            ],
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              CurrencyFormatter.formatIdr(amount),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Arus kas 7 hari',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  DateFormatter.formatDayMonth(active.day),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                total('Pemasukan', income, active.income),
                const SizedBox(width: 8),
                total('Pengeluaran', expense, active.expense),
              ],
            ),
            const SizedBox(height: 14),
            Stack(
              children: [
                const Positioned(top: 10, left: 0, right: 0, child: Divider()),
                const Positioned(top: 60, left: 0, right: 0, child: Divider()),
                const Positioned(top: 110, left: 0, right: 0, child: Divider()),
                Row(
                  children: [
                    for (final point in points)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: point == active,
                          label: DateFormatter.formatFullDate(point.day),
                          child: InkWell(
                            onTap: () => setState(() => selected = point.day),
                            borderRadius: BorderRadius.circular(12),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.fromLTRB(4, 10, 4, 7),
                              decoration: BoxDecoration(
                                color: point == active
                                    ? theme.colorScheme.primary.withValues(
                                        alpha: .09,
                                      )
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  SizedBox(
                                    height: 100,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        bar(point.income, income),
                                        const SizedBox(width: 3),
                                        bar(point.expense, expense),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      _days[point.day.weekday - 1],
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: point == active
                                                ? theme.colorScheme.primary
                                                : theme
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
