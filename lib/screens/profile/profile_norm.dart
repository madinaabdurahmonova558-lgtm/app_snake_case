import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';
import '../../models/user_profile.dart';
import '../home/home_styles.dart';

/// Норма на день и индекс массы тела, считается сразу
class NormCard extends StatelessWidget {
  final UserProfile? user;
  const NormCard({super.key, required this.user});

  /// Большая плашка с калориями: число не переносится на другую строку
  Widget _kcal(double kcal) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            kGreen.withValues(alpha: 0.20),
            kGreen.withValues(alpha: 0.07),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: kGreen.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: kGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Хватит на день',
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${kcal.round()}',
                          style: const TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                            color: kGreen,
                            height: 1.1,
                          ),
                        ),
                        TextSpan(
                          text: ' ккал',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, Color color, String value, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  (String, Color) _bmiInfo(double b) {
    if (b < 18.5) return ('Недовес', Colors.blue);
    if (b < 25) return ('Норма', kGreen);
    if (b < 30) return ('Избыток', Colors.orange);
    return ('Ожирение', Colors.redAccent);
  }

  Widget _bmi(UserProfile u) {
    final b = u.bmi.toDouble();
    final info = _bmiInfo(b);

    return Container(
      margin: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: info.$2.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(color: info.$2, shape: BoxShape.circle),
            child: const Icon(Icons.monitor_heart_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ИМТ ${b.toStringAsFixed(1)} · ${info.$1}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'Здоровый вес: ${u.healthyMin.round()}–${u.healthyMax.round()} кг',
                  style: TextStyle(fontSize: 13.5, color: Colors.grey[700]),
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
    final u = user;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(5.w),
      decoration: softCard(),
      child: u == null
          ? Text(
              'Введи правильные вес, рост и возраст, и я посчитаю норму',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey[700]),
            )
          : Column(
              children: [
                const CardTitle(
                  Icons.local_fire_department_rounded,
                  'Моя норма на день',
                  Colors.deepOrange,
                ),
                const SizedBox(height: 14),
                _kcal(u.target.toDouble()),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _tile(
                      Icons.egg_alt_rounded,
                      Colors.redAccent,
                      '${u.protein.round()} г',
                      'белки',
                    ),
                    _tile(
                      Icons.bakery_dining_rounded,
                      Colors.orange,
                      '${u.carbs.round()} г',
                      'углеводы',
                    ),
                    _tile(
                      Icons.opacity_rounded,
                      Colors.blue,
                      '${u.fat.round()} г',
                      'жиры',
                    ),
                  ],
                ),
                Row(
                  children: [
                    _tile(
                      Icons.local_drink_rounded,
                      Colors.teal,
                      '${u.calcium.round()} мг',
                      'кальций',
                    ),
                    _tile(
                      Icons.water_drop_rounded,
                      Colors.lightBlue,
                      '${u.water.round()} мл',
                      'вода',
                    ),
                  ],
                ),
                _bmi(u),
              ],
            ),
    );
  }
}
