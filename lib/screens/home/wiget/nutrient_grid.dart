import 'package:app_snake_case/screens/home/home_cards.dart';
import 'package:flutter/material.dart';

class Nutrient {
  final IconData icon;
  final String name, unit;
  final double value, target;
  final Color color;
  const Nutrient(
    this.icon,
    this.name,
    this.value,
    this.target,
    this.unit,
    this.color,
  );
}

/// Одна карточка с четырьмя полосками: белки, углеводы, жиры, кальций
class NutrientGrid extends StatelessWidget {
  final List<Nutrient> items;
  const NutrientGrid(this.items, {super.key});

  Widget _row(Nutrient x) {
    final r = x.target <= 0 ? 0.0 : (x.value / x.target).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: x.color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(x.icon, color: x.color, size: 25),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      x.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${x.value.round()}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          TextSpan(
                            text: ' / ${x.target.round()} ${x.unit}',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: r),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => LinearProgressIndicator(
                    value: v,
                    minHeight: 9,
                    color: x.color,
                    backgroundColor: x.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
      decoration: softCard(),
      child: Column(
        children: [
          const CardTitle(
            Icons.pie_chart_rounded,
            'Питательные вещества',
            Colors.deepPurple,
          ),
          for (final x in items) _row(x),
        ],
      ),
    );
  }
}