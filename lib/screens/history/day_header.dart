
import 'package:app_snake_case/core/constants.dart';
import 'package:app_snake_case/screens/history/history_style.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Заголовок дня: число в квадрате, калории и полоска нормы
class DayHeader extends StatelessWidget {
  final DateTime date;
  final int count;
  final double total, target;
const DayHeader({
  super.key,
  required this.date,
  required this.count,
  required this.total,
  required this.target,
});

  @override
  Widget build(BuildContext context) {
    final color = normColor(total, target);
    final ratio = target <= 0 ? 0.0 : (total / target).clamp(0.0, 1.0);

    return Padding(
      padding: EdgeInsets.only(top: 3.h, bottom: 1.6.h),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 68,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${date.day}',
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Text(
                  weekDaysShort[date.weekday - 1],
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(fontSize: 13, color: Colors.white),
                ),
              ],
            ),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dayLabel(date),
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900),
                ),
                Text(
                  '${total.round()} из ${target.round()} ккал · записей: $count',
                  style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
                ),
                const SizedBox(height: 7),
                LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
