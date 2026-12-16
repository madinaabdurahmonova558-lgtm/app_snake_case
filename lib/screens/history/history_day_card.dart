import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/meal.dart';
import '../../models/user_profile.dart';
import 'history_style.dart';

/// Итоги выбранного дня: кольцо калорий и белки, жиры, углеводы
class DayCard extends StatelessWidget {
  final DateTime date;
  final List<Meal> meals;
  final UserProfile profile;
  const DayCard({
    super.key,
    required this.date,
    required this.meals,
    required this.profile,
  });

  Widget _macro(String label, double value, double goal, Color color) {
    final ratio = goal <= 0 ? 0.0 : (value / goal).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
              const Spacer(),
              Text(
                '${value.round()} / ${goal.round()} г',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            color: color,
            backgroundColor: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final target = profile.target.toDouble();
    final total = meals.fold<double>(0, (s, m) => s + m.kcal);
    final p = meals.fold<double>(0, (s, m) => s + m.p);
    final f = meals.fold<double>(0, (s, m) => s + m.f);
    final c = meals.fold<double>(0, (s, m) => s + m.c);

    final empty = meals.isEmpty;
    final color = empty ? Colors.grey.shade400 : normColor(total, target);
    final ratio = target <= 0 ? 0.0 : (total / target).clamp(0.0, 1.0);
    final r = target <= 0 ? 0.0 : total / target;
    final status = empty
        ? 'Нет записей'
        : (r > 1.1 ? 'Многовато' : (r >= 0.85 ? 'В норме' : 'Маловато'));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: historyBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dayLabel(date),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (empty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  children: [
                    Icon(
                      Icons.restaurant_rounded,
                      size: 54,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'В этот день ничего не записано',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Добавь еду на вкладке «Сегодня»',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            )
          else
            Row(
              children: [
                SizedBox(
                  width: 128,
                  height: 128,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 128,
                        height: 128,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: ratio),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, _) => CircularProgressIndicator(
                            value: v,
                            strokeWidth: 13,
                            strokeCap: StrokeCap.round,
                            color: color,
                            backgroundColor: color.withValues(alpha: 0.15),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${total.round()}',
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w900,
                                  height: 1.1,
                                ),
                              ),
                            ),
                            Text(
                              'из ${target.round()}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              'ккал',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    children: [
                      _macro('Белки', p, profile.protein.toDouble(),
                          Colors.redAccent),
                      _macro('Жиры', f, profile.fat.toDouble(), Colors.blue),
                      _macro('Углеводы', c, profile.carbs.toDouble(),
                          Colors.orange),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}