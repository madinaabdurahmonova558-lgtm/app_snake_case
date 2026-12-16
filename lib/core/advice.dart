import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import 'constants.dart';

class Advice {
  final IconData icon;
  final Color color;
  final String title, text;
  const Advice(this.icon, this.color, this.title, this.text);
}

/// Анализ питания за день: что лишнее и чего не хватает
List<Advice> buildAdvice(
  UserProfile u, {
  required double kcal,
  required double p,
  required double c,
  required double f,
  required double ca,
  required int mealsCount,
}) {
  if (mealsCount == 0) {
    return [
      const Advice(
        Icons.edit_note_rounded,
        Colors.blueGrey,
        'Пока нет данных',
        'Добавь, что ты съел, и я дам советы по питанию.',
      ),
    ];
  }

  final now = DateTime.now();
  final hour = now.hour + now.minute / 60;
  final expected = ((hour - 7) / 15).clamp(0.0, 1.0);
  final late = hour >= 13;

  double r(double v, double t) => t <= 0 ? 0.0 : v / t;
  final rk = r(kcal, u.target);
  final rp = r(p, u.protein);
  final rc = r(c, u.carbs);
  final rf = r(f, u.fat);
  final rca = r(ca, u.calcium);

  bool low(double ratio) => late && ratio < expected * 0.6;

  final list = <Advice>[];

  // ---- Слишком много ----
  if (rk > 1.1) {
    list.add(Advice(
      Icons.trending_up_rounded,
      Colors.redAccent,
      'Слишком много калорий',
      'Ты съел на ${(kcal - u.target).round()} ккал больше нормы. '
          'Если так будет каждый день, вес начнёт расти. '
          'Завтра съешь чуть меньше и пройдись пешком.',
    ));
  }
  if (rf > 1.2) {
    list.add(Advice(
      Icons.water_drop_rounded,
      Colors.redAccent,
      'Много жиров',
      'Жиров ${f.round()} г при норме ${u.fat.round()} г. '
          'Ешь меньше жареного, фастфуда и жирного мяса.',
    ));
  }
  if (rc > 1.2) {
    list.add(Advice(
      Icons.bakery_dining_rounded,
      Colors.orange,
      'Много углеводов',
      'Углеводов ${c.round()} г при норме ${u.carbs.round()} г. '
          'Ешь меньше сладкого, булок и сладких напитков.',
    ));
  }

  // ---- Не хватает ----
  if (low(rp)) {
    list.add(Advice(
      Icons.egg_alt_rounded,
      Colors.orange,
      'Не хватает белка',
      'Съедено ${p.round()} из ${u.protein.round()} г. '
          'Добавь яйца, курицу, рыбу или творог.',
    ));
  }
  if (low(rca)) {
    list.add(Advice(
      Icons.local_drink_rounded,
      Colors.teal,
      'Не хватает кальция',
      'Съедено ${ca.round()} из ${u.calcium.round()} мг. '
          'Выпей молока или кефира, съешь творог, сыр или йогурт.',
    ));
  }

  if (list.isEmpty) {
    list.add(const Advice(
      Icons.thumb_up_rounded,
      kGreen,
      'Всё хорошо',
      'Пока всё идёт по плану. Продолжай в том же духе!',
    ));
  }

  return list;
}