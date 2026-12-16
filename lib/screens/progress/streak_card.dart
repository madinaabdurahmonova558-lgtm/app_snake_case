
import 'package:app_snake_case/core/constants.dart';
import 'package:app_snake_case/screens/progress/progress_screen.dart';
import 'package:app_snake_case/screens/progress/achievement_badge.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class StreakCard extends StatelessWidget {
  final int streak, logged;
  final double target;
  const StreakCard({super.key, required this.streak, required this.logged, required this.target});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: cardDeco(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: EdgeInsets.all(5.w),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF9F43), Color(0xFFFF6B6B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Icon(Icons.local_fire_department_rounded, size: 46.sp, color: Colors.white),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: streak.toDouble()),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => Text('${v.round()}',
                      style: TextStyle(
                          fontSize: 36.sp, fontWeight: FontWeight.w900, color: Colors.white)),
                ),
                Text('${daysWord(streak)} подряд в норме',
                    style: TextStyle(fontSize: 15.sp, color: Colors.white)),
                SizedBox(height: 0.4.h),
                Text('Норма: 85–110% от ${target.round()} ккал',
                    style: TextStyle(fontSize: 12.sp, color: Colors.white70)),
              ]),
            ),
          ]),
        ),
        SizedBox(height: 2.5.h),
        Text('Достижения', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800)),
        SizedBox(height: 1.5.h),
       
Wrap(
  spacing: 2.w,
  runSpacing: 2.h,
  alignment: WrapAlignment.center,
  children: [
    AchievementBadge(
      icon: Icons.flag_rounded,
      label: 'Первый шаг',
      earned: logged >= 1,
    ),
    AchievementBadge(
      icon: Icons.local_fire_department_rounded,
      label: '3 дня подряд',
      earned: streak >= 3,
    ),
    AchievementBadge(
      icon: Icons.emoji_events_rounded,
      label: 'Неделя подряд',
      earned: streak >= 7,
    ),
    AchievementBadge(
      icon: Icons.military_tech_rounded,
      label: '14 дней подряд',
      earned: streak >= 14,
    ),
    AchievementBadge(
      icon: Icons.edit_calendar_rounded,
      label: '7 дней записей',
      earned: logged >= 7,
    ),
    AchievementBadge(
      icon: Icons.workspace_premium_rounded,
      label: 'Месяц записей',
      earned: logged >= 30,
    ),
  ],
),

      ]),
    );
  }
}

