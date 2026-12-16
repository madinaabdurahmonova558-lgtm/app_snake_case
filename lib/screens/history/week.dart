import 'dart:math' as math;

import 'package:app_snake_case/core/constants.dart';
import 'package:app_snake_case/screens/history/history_style.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Последние 7 дней: график и итоги
class Week extends StatelessWidget {
  final Map<String, double> byDay;
  final double target;
  // ignore: use_key_in_widget_constructors
  const Week({required this.byDay, required this.target});

  Widget _stat(IconData icon, Color color, String value, String label) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 1.6.h, horizontal: 1.w),
        decoration: box(),
        child: Column(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w900),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day - 6 + i),
    );
    final values = [for (final d in days) byDay[dateKey(d)] ?? 0.0];
    final filled = values.where((v) => v > 0).toList();
    final average = filled.isEmpty
        ? 0.0
        : filled.reduce((a, b) => a + b) / filled.length;
    final good = filled
        .where((v) => target > 0 && v / target >= 0.85 && v / target <= 1.1)
        .length;
    final maxV = math.max(1.0, values.fold<double>(target, math.max));
    const barMax = 120.0;

    return Column(
      children: [
        Row(
          children: [
            _stat(
              Icons.local_fire_department_rounded,
              Colors.deepOrange,
              '${average.round()}',
              'ккал в среднем',
            ),
            SizedBox(width: 3.w),
            _stat(Icons.check_circle_rounded, kGreen, '$good', 'дней в норме'),
            SizedBox(width: 3.w),
            _stat(
              Icons.calendar_month_rounded,
              Colors.blue,
              '${filled.length}/7',
              'дней с едой',
            ),
          ],
        ),
        SizedBox(height: 2.h),
        Container(
          padding: EdgeInsets.all(5.w),
          decoration: box(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Последние 7 дней',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900),
              ),
              Text(
                'Норма: ${target.round()} ккал в день',
                style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
              ),
              SizedBox(height: 2.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (int i = 0; i < days.length; i++)
                    Expanded(
                      child: Column(
                        children: [
                          SizedBox(
                            height: 18,
                            child: FittedBox(
                              child: Text(
                                values[i] > 0 ? '${values[i].round()}' : '',
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          // серая дорожка и цветной столбик внутри
                          Container(
                            width: 24,
                            height: barMax,
                            alignment: Alignment.bottomCenter,
                            decoration: BoxDecoration(
                              color: kBg,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(
                                begin: 0,
                                end: values[i] / maxV * barMax,
                              ),
                              duration: const Duration(milliseconds: 1000),
                              curve: Curves.easeOutCubic,
                              builder: (_, h, _) => Container(
                                width: 24,
                                height: h,
                                decoration: BoxDecoration(
                                  color: normColor(values[i], target),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            weekDaysShort[days[i].weekday - 1],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: i == 6
                                  ? FontWeight.w900
                                  : FontWeight.w500,
                              color: i == 6 ? kGreen : Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              SizedBox(height: 1.5.h),
              Wrap(
                spacing: 12,
                children: [
                  for (final (color, text) in const [
                    (Colors.orange, 'мало'),
                    (kGreen, 'норма'),
                    (Colors.redAccent, 'много'),
                  ])
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(radius: 5, backgroundColor: color),
                        const SizedBox(width: 5),
                        Text(text, style: TextStyle(fontSize: 13.sp)),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
