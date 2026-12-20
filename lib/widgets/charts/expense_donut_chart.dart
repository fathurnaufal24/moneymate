import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../providers/money_provider.dart';

/// Grafik donat kustom untuk memvisualisasikan distribusi pengeluaran per kategori.
class ExpenseDonutChart extends StatelessWidget {
  final List<CategoryBreakdown> breakdowns;
  final double totalAmount;

  const ExpenseDonutChart({
    super.key,
    required this.breakdowns,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 190,
      width: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(190, 190),
            painter: _DonutPainter(
              breakdowns: breakdowns,
              emptyColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Total Keluar',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                CurrencyFormatter.formatCompactIdr(totalAmount),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<CategoryBreakdown> breakdowns;
  final Color emptyColor;

  _DonutPainter({
    required this.breakdowns,
    required this.emptyColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 14;
    const strokeWidth = 24.0;

    if (breakdowns.isEmpty) {
      final paint = Paint()
        ..color = emptyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, radius, paint);
      return;
    }

    var startAngle = -math.pi / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    for (final item in breakdowns) {
      final sweep = (item.percentage / 100) * 2 * math.pi;
      final gap = breakdowns.length > 1 ? 0.04 : 0.0;
      final adjustedSweep = math.max(0.02, sweep - gap);

      final paint = Paint()
        ..color = item.category.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(rect, startAngle, adjustedSweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.breakdowns != breakdowns ||
        oldDelegate.emptyColor != emptyColor;
  }
}
