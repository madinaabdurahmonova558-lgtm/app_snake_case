import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants.dart';
import 'onboarding_widgets.dart';

/// Экран 1: выбор цели
class GoalPage extends StatelessWidget {
  final int goal;
  final ValueChanged<int> onGoal;
  final VoidCallback onNext;
  const GoalPage({
    super.key,
    required this.goal,
    required this.onGoal,
    required this.onNext,
  });

  static const _items = <(int, String, String, IconData, Color, Color)>[
    (
      1,
      'Набрать вес',
      '+ мышцы, сила\nи энергия',
      Icons.fitness_center_rounded,
      Color(0xFFF4F9E4),
      Color(0xFFE6F3D6),
    ),
    (
      -1,
      'Похудение',
      'Стройность\nи здоровье',
      Icons.local_fire_department_rounded,
      Color(0xFFE9F7EA),
      Color(0xFFDDF3E2),
    ),
    (
      0,
      'Поддержание',
      'Баланс и хорошее\nсамочувствие',
      Icons.balance_rounded,
      Color(0xFFEFEEFC),
      Color(0xFFE4E2F8),
    ),
  ];

  Widget _radio(bool on) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? kGreen : Colors.white,
        border: Border.all(
          color: on ? kGreen : Colors.grey.shade400,
          width: 1.5,
        ),
      ),
      child: on
          ? Center(
              child: Transform.rotate(
                angle: 0.785,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _card((int, String, String, IconData, Color, Color) x) {
    final on = goal == x.$1;

    return GestureDetector(
      onTap: () => onGoal(x.$1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [x.$5, x.$6]),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: on ? kGreen : x.$6, width: on ? 2 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: kGreen.withValues(alpha: 0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(x.$4, size: 34, color: kGreen),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    x.$2,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    x.$3,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.25,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
            ),
            _radio(on),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const OnbTitle(
          'Выберите цель',
          'Это поможет настроить\nваши рекомендации',
        ),
        const SizedBox(height: 22),
        for (final x in _items) _card(x),
        const Spacer(),
        GreenButton('Далее', onPressed: onNext),
      ],
    );
  }
}

/// Уровни активности (значение для формулы и подпись)
const _levels = <(double, String)>[
  (1.2, 'Сидячая'),
  (1.375, 'Лёгкая'),
  (1.55, 'Умеренная'),
  (1.725, 'Высокая'),
];

BoxDecoration _box() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: Colors.grey.shade200),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ],
);

/// Строка, куда пишут число с клавиатуры (нажать можно в любом месте строки)
class _NumRow extends StatefulWidget {
  final IconData icon;
  final String label;
  final TextEditingController ctrl;
  final bool decimal, last;
  const _NumRow({
    required this.icon,
    required this.label,
    required this.ctrl,
    required this.decimal,
    required this.last,
  });

  @override
  State<_NumRow> createState() => _NumRowState();
}

class _NumRowState extends State<_NumRow> {
  final focus = FocusNode();

  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: focus.requestFocus,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: _box(),
        child: Row(
          children: [
            Icon(widget.icon, size: 28, color: kGreen),
            const SizedBox(width: 16),
            Text(
              widget.label,
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),
            Expanded(
              child: TextField(
                controller: widget.ctrl,
                focusNode: focus,
                textAlign: TextAlign.right,
                keyboardType: TextInputType.numberWithOptions(
                  decimal: widget.decimal,
                ),
                textInputAction: widget.last
                    ? TextInputAction.done
                    : TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    widget.decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
                  ),
                  LengthLimitingTextInputFormatter(5),
                ],
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
                decoration: InputDecoration(
                  hintText: '0',
                  hintStyle: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Colors.grey[350],
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Экран 2: ваш профиль
class ProfilePage extends StatelessWidget {
  final TextEditingController height, weight, age;
  final double activity;
  final bool male, saving;
  final ValueChanged<double> onActivity;
  final ValueChanged<bool> onMale;
  final VoidCallback onDone;
  const ProfilePage({
    super.key,
    required this.height,
    required this.weight,
    required this.age,
    required this.activity,
    required this.male,
    required this.saving,
    required this.onActivity,
    required this.onMale,
    required this.onDone,
  });

  Widget _gender(String text, IconData icon, bool value) {
    final on = male == value;

    return Expanded(
      child: GestureDetector(
        onTap: () => onMale(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: on ? const Color(0xFFDDF7D6) : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: on ? const Color(0xFF8ED88A) : Colors.grey.shade200,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: on ? Colors.black : Colors.grey[800],
                ),
              ),
              const SizedBox(width: 6),
              Icon(icon, size: 20, color: Colors.black87),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _NumRow(
          icon: Icons.height_rounded,
          label: 'Рост (см)',
          ctrl: height,
          decimal: false,
          last: false,
        ),
        _NumRow(
          icon: Icons.monitor_weight_outlined,
          label: 'Вес (кг)',
          ctrl: weight,
          decimal: true,
          last: false,
        ),
        _NumRow(
          icon: Icons.cake_outlined,
          label: 'Возраст (лет)',
          ctrl: age,
          decimal: false,
          last: true,
        ),
        const SizedBox(height: 2),
        const Text(
          'Пол',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _gender('Мужской', Icons.male_rounded, true),
            const SizedBox(width: 12),
            _gender('Женский', Icons.female_rounded, false),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Уровень активности',
          style: TextStyle(fontSize: 16, color: Colors.grey[800]),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: _box(),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<double>(
              value: activity,
              isExpanded: true,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.grey[700],
              ),
              borderRadius: BorderRadius.circular(20),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
              items: [
                for (final l in _levels)
                  DropdownMenuItem(value: l.$1, child: Text(l.$2)),
              ],
              onChanged: (v) {
                if (v != null) onActivity(v);
              },
            ),
          ),
        ),
        const Spacer(),
        const SizedBox(height: 16),
        GreenButton('Готово', onPressed: onDone, loading: saving),
      ],
    );
  }
}