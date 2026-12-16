import 'package:app_snake_case/screens/progress/widget/awards.dart';
import 'package:app_snake_case/screens/progress/widget/report.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';
import '../../models/meal.dart';
import '../../models/user_profile.dart';
import '../../widgets/fade_slide.dart';
import '../home/home_cards.dart';
import 'weight_chart.dart';

/// Итоги одного дня
class Day {
  double kcal = 0, p = 0, ca = 0;
}

String daysWord(int n) {
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 == 1 && m100 != 11) return 'день';
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'дня';
  return 'дней';
}

class ProgressScreen extends StatelessWidget {
  final UserProfile profile;
  const ProgressScreen({super.key, required this.profile});

  /// Сколько дней подряд калории были в пределах 85–110% от нормы
  int _streak(Map<String, Day> totals) {
    bool ok(Day? d) {
      if (d == null || profile.target <= 0) return false;
      final r = d.kcal / profile.target;
      return r >= 0.85 && r <= 1.1;
    }

    final n = DateTime.now();
    var day = DateTime(n.year, n.month, n.day);
    if (!ok(totals[dateKey(day)])) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var s = 0;
    while (ok(totals[dateKey(day)])) {
      s++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return s;
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFEBD9), kBg],
          begin: Alignment.topCenter,
          end: Alignment.center,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: StreamBuilder<QuerySnapshot>(
          stream: mealsCol
              .orderBy('time', descending: true)
              .limit(600)
              .snapshots(),
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(
                child: Text(
                  'Ошибка: ${snap.error}',
                  textAlign: TextAlign.center,
                ),
              );
            }
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final totals = <String, Day>{};
            for (final doc in snap.data!.docs) {
              final m = Meal.fromDoc(doc);
              final d = totals.putIfAbsent(dateKey(m.time), () => Day());
              d.kcal += m.kcal;
              d.p += m.p;
              d.ca += m.ca;
            }

            final now = DateTime.now();
            final week = <Day>[];
            for (int i = 0; i < 7; i++) {
              final d =
                  totals[dateKey(DateTime(now.year, now.month, now.day - i))];
              if (d != null) week.add(d);
            }

            final blocks = <Widget>[
              Streak(streak: _streak(totals), target: profile.target),
              Awards(streak: _streak(totals), logged: totals.length),
              Report(week: week, profile: profile),
              const WeightChart(),
            ];

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(5.w, 2.h, 5.w, 3.h),
                  children: [
                    Text(
                      'Прогресс',
                      style: TextStyle(
                        fontSize: 27.sp,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'Твои успехи и привычки',
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                    for (int i = 0; i < blocks.length; i++) ...[
                      SizedBox(height: 2.h),
                      FadeSlide(index: i, child: blocks[i]),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Большая карточка «дней подряд»
class Streak extends StatelessWidget {
  final int streak;
  final double target;
  const Streak({super.key, required this.streak, required this.target});

  @override
  Widget build(BuildContext context) {
    final next = streak < 3 ? 3 : (streak < 7 ? 7 : (streak < 14 ? 14 : 30));
    final r = (streak / next).clamp(0.0, 1.0);

    return Container(
      padding: EdgeInsets.all(6.w),
      decoration: softCard().copyWith(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFB347), Color(0xFFFF5E62)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              width: 96,
              height: 96,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.22),
              ),
              child: const Icon(
                Icons.local_fire_department_rounded,
                size: 62,
                color: Colors.white,
              ),
            ),
          ),
          Text(
            '$streak',
            style: TextStyle(
              fontSize: 40.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          Text(
            '${daysWord(streak)} подряд в норме',
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 2.h),
          LinearProgressIndicator(
            value: r,
            minHeight: 12,
            color: Colors.white,
            backgroundColor: Colors.white.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(10),
          ),
          SizedBox(height: 1.h),
          Text(
            'Следующая цель: $next ${daysWord(next)}\n'
            'Норма: 85–110% от ${target.round()} ккал',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.sp, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
