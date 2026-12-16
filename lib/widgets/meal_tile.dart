import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../core/constants.dart';
import '../models/meal.dart';
import '../screens/add_meal/add_meal_screen.dart';

/// Иконка по названию еды
IconData foodIcon(String name) {
  const map = <String, IconData>{
    'яйц': Icons.egg_alt_rounded,
    'пицц': Icons.local_pizza_rounded,
    'плов': Icons.rice_bowl_rounded,
    'рис': Icons.rice_bowl_rounded,
    'гречк': Icons.rice_bowl_rounded,
    'каш': Icons.rice_bowl_rounded,
    'лагман': Icons.ramen_dining_rounded,
    'суп': Icons.soup_kitchen_rounded,
    'молок': Icons.local_drink_rounded,
    'кефир': Icons.local_drink_rounded,
    'хлеб': Icons.bakery_dining_rounded,
    'мяс': Icons.kebab_dining_rounded,
    'куриц': Icons.kebab_dining_rounded,
    'рыб': Icons.set_meal_rounded,
    'банан': Icons.eco_rounded,
    'яблок': Icons.eco_rounded,
    'салат': Icons.eco_rounded,
    'бургер': Icons.lunch_dining_rounded,
    'торт': Icons.cake_rounded,
    'чай': Icons.emoji_food_beverage_rounded,
    'кофе': Icons.coffee_rounded,
  };
  final n = name.toLowerCase();
  for (final e in map.entries) {
    if (n.contains(e.key)) return e.value;
  }
  return Icons.restaurant_rounded;
}

/// Карточка «что я ел»
class MealTile extends StatelessWidget {
  final Meal meal;
  final int index;
  const MealTile({super.key, required this.meal, required this.index});

  Widget _macro(String label, double value, Color color) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${value.round()} г',
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w900,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 24,
            height: 4,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = typeColor(meal.type);
    final radius = BorderRadius.circular(32);
    final gap = EdgeInsets.only(bottom: 2.h);
    final parts = meal.name.split(' + ');

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + (index > 8 ? 8 : index) * 90),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: child),
      ),
      child: Dismissible(
        key: ValueKey(meal.id),
        direction: DismissDirection.endToStart,
        background: Container(
          margin: gap,
          alignment: Alignment.centerRight,
          padding: EdgeInsets.only(right: 7.w),
          decoration: BoxDecoration(
            color: Colors.redAccent,
            borderRadius: radius,
          ),
          child: const Icon(
            Icons.delete_rounded,
            color: Colors.white,
            size: 30,
          ),
        ),
        onDismissed: (_) => mealsCol.doc(meal.id).delete(),
        child: Container(
          margin: gap,
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.20),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            color: Colors.white,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddMealScreen(meal: meal)),
              ),
              child: Padding(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // большая картинка еды
                        Container(
                          width: 92,
                          height: 92,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                color.withValues(alpha: 0.30),
                                color.withValues(alpha: 0.10),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Icon(
                            foodIcon(parts.first),
                            size: 50,
                            color: color,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${meal.type} · ${fmtTime(meal.time)}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w800,
                                  color: color,
                                ),
                              ),
                              const SizedBox(height: 4),
                              // каждый продукт с новой строки
                              for (final part in parts)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Text(
                                    parts.length > 1 ? '• $part' : part,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: parts.length > 1
                                          ? 15.sp
                                          : 19.sp,
                                      height: 1.25,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.local_fire_department_rounded,
                                    color: kGreen,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${meal.kcal.round()} ккал',
                                    style: TextStyle(
                                      fontSize: 17.sp,
                                      fontWeight: FontWeight.w900,
                                      color: kGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.6.h),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: kBg,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          _macro('Белки', meal.p, Colors.redAccent),
                          _macro('Углеводы', meal.c, Colors.orange),
                          _macro('Жиры', meal.f, Colors.blue),
                        ],
                      ),
                    ),
                    if (meal.ca > 0) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Кальций ${meal.ca.round()} мг',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.teal,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}