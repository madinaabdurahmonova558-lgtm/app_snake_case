import 'package:flutter/material.dart';

import '../../core/constants.dart';
import 'history_style.dart';

/// Лента дней: листай вбок и нажимай на нужный день
class DayStrip extends StatelessWidget {
  final List<DateTime> days; // от новых к старым
  final String selected;
  final Map<String, double> byDay;
  final double target;
  final ValueChanged<String> onSelect;
  const DayStrip({
    super.key,
    required this.days,
    required this.selected,
    required this.byDay,
    required this.target,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        reverse: true, // сегодня справа, листаешь назад в прошлое
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        itemCount: days.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final d = days[i];
          final key = dateKey(d);
          final on = key == selected;
          final total = byDay[key] ?? 0;
          final dot = total > 0
              ? normColor(total, target)
              : Colors.grey.shade300;

          return GestureDetector(
            onTap: () => onSelect(key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 62,
              decoration: BoxDecoration(
                color: on ? kGreen : Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: (on ? kGreen : const Color(0xFF1B4D3E)).withValues(
                      alpha: on ? 0.35 : 0.08,
                    ),
                    blurRadius: on ? 14 : 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    weekDaysShort[d.weekday - 1],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: on ? Colors.white70 : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${d.day}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: on ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: on && total > 0 ? Colors.white : dot,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}