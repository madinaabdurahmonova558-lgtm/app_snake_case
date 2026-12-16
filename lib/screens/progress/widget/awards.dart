
import 'package:app_snake_case/core/constants.dart';
import 'package:app_snake_case/screens/home/home_cards.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Награды: по три в ряд
class Awards extends StatelessWidget {
  final int streak, logged;const Awards({
  super.key,
  required this.streak,
  required this.logged,
});

  /// Круглый значок: кольцо прогресса, иконка и галочка или замок
  Widget _badge(IconData icon, Color color, int have, int need) {
    final done = have >= need;

    return SizedBox(
      width: 82,
      height: 82,
      child: Stack(
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: (have / need).clamp(0.0, 1.0),
              strokeWidth: 5,
              strokeCap: StrokeCap.round,
              color: color,
              backgroundColor: color.withValues(alpha: 0.18),
            ),
          ),
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? null : color.withValues(alpha: 0.12),
                gradient: done
                    ? LinearGradient(
                        colors: [color.withValues(alpha: 0.75), color],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
              ),
              child: Icon(icon, size: 34, color: done ? Colors.white : color),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? kGreen : Colors.grey.shade500,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(
                done ? Icons.check_rounded : Icons.lock_rounded,
                size: 14,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final awards = <(IconData, Color, String, int, int)>[
      (Icons.flag_rounded, Colors.redAccent, 'Первый шаг', logged, 1),
      (
        Icons.local_fire_department_rounded,
        Colors.deepOrange,
        '3 дня подряд',
        streak,
        3,
      ),
      (Icons.emoji_events_rounded, Colors.amber, 'Неделя подряд', streak, 7),
      (Icons.military_tech_rounded, Colors.purple, '14 дней подряд', streak, 14),
      (Icons.event_available_rounded, Colors.blue, '7 дней записей', logged, 7),
      (Icons.workspace_premium_rounded, Colors.teal, 'Месяц записей', logged, 30),
    ];

    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: softCard(),
      child: Column(
        children: [
          const CardTitle(
            Icons.emoji_events_rounded,
            'Награды',
            Colors.amber,
          ),
          for (int row = 0; row < awards.length; row += 3)
            Padding(
              padding: EdgeInsets.only(top: 2.5.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (icon, color, label, have, need)
                      in awards.sublist(row, row + 3))
                    Expanded(
                      child: Column(
                        children: [
                          _badge(icon, color, have, need),
                          const SizedBox(height: 8),
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            have >= need ? 'Получено' : '$have из $need',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: have >= need ? kGreen : Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
