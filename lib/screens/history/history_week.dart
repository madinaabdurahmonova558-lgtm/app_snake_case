import 'package:flutter/material.dart';

import '../../core/constants.dart';
import 'history_style.dart';

/// Итоги последних 7 дней
class WeekSummary extends StatelessWidget {
  final Map<String, double> byDay;
  final double target;
  const WeekSummary({super.key, required this.byDay, required this.target});

  Widget _stat(IconData icon, Color color, String value, String label) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, color: Colors.grey[600]),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final values = [
      for (int i = 0; i < 7; i++)
        byDay[dateKey(DateTime(now.year, now.month, now.day - i))] ?? 0.0,
    ];
    final filled = values.where((v) => v > 0).toList();
    final average = filled.isEmpty
        ? 0.0
        : filled.reduce((a, b) => a + b) / filled.length;
    final good = filled
        .where((v) => target > 0 && v / target >= 0.85 && v / target <= 1.1)
        .length;

    final cols = [
      _stat(
        Icons.local_fire_department_rounded,
        Colors.deepOrange,
        '${average.round()}',
        'ккал в среднем',
      ),
      _stat(Icons.check_circle_rounded, kGreen, '$good', 'дней в норме'),
      _stat(
        Icons.calendar_month_rounded,
        Colors.blue,
        '${filled.length}/7',
        'дней с едой',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: historyBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Итоги недели',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              children: [
                for (int i = 0; i < cols.length; i++) ...[
                  Expanded(child: cols[i]),
                  if (i < cols.length - 1)
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: Colors.grey.shade200,
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}