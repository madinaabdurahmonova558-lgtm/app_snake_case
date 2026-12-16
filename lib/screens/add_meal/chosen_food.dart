import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../widgets/meal_tile.dart' show foodIcon;

/// Продукт, который выбрал пользователь, и сколько штук
class ChosenFood {
  final String emoji, name;
  final double kcal, p, c, f, ca;
  int count = 1;

  ChosenFood(this.emoji, this.name, this.kcal, this.p, this.c, this.f, this.ca);

  String get label => count > 1 ? '$name ×$count' : name;
}

/// Панель «Ты выбрал»: список с кнопками − и +, внизу итог
class ChosenPanel extends StatelessWidget {
  final List<ChosenFood> items;
  final void Function(String name, int delta) onChange;
  final VoidCallback onClear;
  const ChosenPanel({
    super.key,
    required this.items,
    required this.onChange,
    required this.onClear,
  });

  Widget _round(IconData icon, VoidCallback onTap) {
    return Material(
      color: kGreen.withValues(alpha: 0.13),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 20, color: kGreen),
        ),
      ),
    );
  }

  Widget _row(ChosenFood x) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: kGreen.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(
              x.emoji == '⭐' ? Icons.star_rounded : foodIcon(x.name),
              color: kGreen,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  x.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${(x.kcal * x.count).round()} ккал',
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          _round(Icons.remove_rounded, () => onChange(x.name, -1)),
          SizedBox(
            width: 34,
            child: Text(
              '${x.count}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
          ),
          _round(Icons.add_rounded, () => onChange(x.name, 1)),
        ],
      ),
    );
  }

  Widget _total(String label, double v, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${v.round()} г',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Text(label, style: TextStyle(fontSize: 12, color: color)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double sum(double Function(ChosenFood) g) =>
        items.fold<double>(0, (s, x) => s + g(x) * x.count);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: kGreen.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: kGreen.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: kGreen, size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Ты выбрал · ${items.length}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              TextButton(
                onPressed: onClear,
                child: const Text(
                  'Очистить',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          for (final x in items) _row(x),
          const SizedBox(height: 16),
          Row(
            children: [
              _total('белки', sum((x) => x.p), Colors.redAccent),
              _total('углеводы', sum((x) => x.c), Colors.orange),
              _total('жиры', sum((x) => x.f), Colors.blue),
            ],
          ),
        ],
      ),
    );
  }
}