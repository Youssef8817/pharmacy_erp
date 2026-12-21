import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:front/core/theme/app_colors.dart';

/// Weekly sales comparison bar chart (This Week vs Last Week) matching the PharmaPro mockup.
class WeeklySalesBarChart extends StatelessWidget {
  const WeeklySalesBarChart({
    super.key,
    required this.thisWeek,
    required this.lastWeek,
  });

  static const _days = ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];

  final List<double> thisWeek;
  final List<double> lastWeek;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasData = thisWeek.any((v) => v > 0) || lastWeek.any((v) => v > 0);

    if (!hasData) {
      return _EmptyChart(message: 'لا توجد بيانات مبيعات لهذا الأسبوع');
    }

    final maxThis = thisWeek.reduce(math.max);
    final maxLast = lastWeek.reduce(math.max);
    final maxValue = math.max(maxThis, maxLast).clamp(1.0, double.infinity);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'المبيعات الأسبوعية',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const Spacer(),
            _LegendDot(color: AppColors.electricTeal, label: 'هذا الأسبوع'),
            const SizedBox(width: 12),
            _LegendDot(
              color: isDark ? AppColors.darkBorder : const Color(0xFFBDEBE4),
              label: 'الأسبوع الماضي',
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 170,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(_days.length, (i) {
              final thisVal = i < thisWeek.length ? thisWeek[i] : 0.0;
              final lastVal = i < lastWeek.length ? lastWeek[i] : 0.0;
              final thisFraction = maxValue > 0 ? (thisVal / maxValue).clamp(0.08, 1.0) : 0.08;
              final lastFraction = maxValue > 0 ? (lastVal / maxValue).clamp(0.08, 1.0) : 0.08;
              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _Bar(
                            fraction: thisFraction,
                            color: AppColors.electricTeal,
                          ),
                          const SizedBox(width: 4),
                          _Bar(
                            fraction: lastFraction,
                            color: isDark
                                ? AppColors.darkBorder
                                : const Color(0xFFBDEBE4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _days[i],
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

/// Payment methods donut chart matching the PharmaPro mockup.
class PaymentMethodsDonutChart extends StatelessWidget {
  const PaymentMethodsDonutChart({
    super.key,
    required this.totalLabel,
    required this.segments,
    this.labels = const [],
  });

  final String totalLabel;
  final List<(double, Color)> segments;

  /// Legend text per segment, same order as [segments].
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final hasData = segments.isNotEmpty && segments.any((s) => s.$1 > 0);

    if (!hasData) {
      return const _EmptyChart(title: 'طرق الدفع', message: 'لا توجد بيانات طرق الدفع');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'طرق الدفع',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
        const SizedBox(height: 16),
        Center(
          child: SizedBox(
            width: 148,
            height: 148,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(148, 148),
                  painter: _DonutPainter(segments: segments),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      totalLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                      ),
                    ),
                    const Text(
                      'ج.م',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (labels.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < segments.length && i < labels.length; i++)
                _LegendDot(
                  color: segments[i].$2,
                  label: '${labels[i]} ${(segments[i].$1 * 100).toStringAsFixed(0)}%',
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: fraction.clamp(0.08, 1.0),
      child: Container(
        width: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.segments});

  final List<(double, Color)> segments;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    const stroke = 20.0;
    final rect = Rect.fromCircle(center: center, radius: radius);

    double startAngle = -math.pi / 2;
    for (final (fraction, color) in segments) {
      if (fraction <= 0) continue;
      final sweep = fraction * 2 * math.pi - 0.08;
      canvas.drawArc(
        rect,
        startAngle,
        sweep,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
      startAngle += fraction * 2 * math.pi;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    if (oldDelegate is _DonutPainter) {
      return oldDelegate.segments != segments;
    }
    return true;
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart({this.title = 'المبيعات الأسبوعية', required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 170,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.bar_chart_rounded,
                  size: 48,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textMuted,
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}