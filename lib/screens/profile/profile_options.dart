import 'package:flutter/material.dart';

class Opt<T> {
  final T value;
  final String title, sub;
  final IconData icon;
  const Opt(this.value, this.title, this.sub, this.icon);
}

const activityOptions = <Opt<double>>[
  Opt(1.2, 'Сижу целый день', 'Почти нет движения', Icons.chair_rounded),
  Opt(
    1.375,
    'Немного двигаюсь',
    'Прогулки, лёгкая активность',
    Icons.directions_walk_rounded,
  ),
  Opt(1.55, 'Тренируюсь', '3-5 раз в неделю', Icons.fitness_center_rounded),
  Opt(
    1.725,
    'Очень активный',
    'Тяжёлая работа или спорт каждый день',
    Icons.bolt_rounded,
  ),
];

const goalOptions = <Opt<int>>[
  Opt(-1, 'Похудеть', '−400 ккал', Icons.trending_down_rounded),
  Opt(0, 'Держать', 'как есть', Icons.drag_handle_rounded),
  Opt(1, 'Набрать', '+400 ккал', Icons.trending_up_rounded),
];