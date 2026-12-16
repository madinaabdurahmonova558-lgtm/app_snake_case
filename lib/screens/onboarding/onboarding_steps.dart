import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../home/home_styles.dart';

/// Большая иконка, заголовок и подпись шага
class StepHeader extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, subtitle;
  const StepHeader({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [color.withValues(alpha: 0.65), color],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 52),
        ),
        const SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
        const SizedBox(height: 22),
      ],
    );
  }
}

/// Выбор пола: две большие карточки
class GenderStep extends StatelessWidget {
  final bool male;
  final ValueChanged<bool> onMale;
  const GenderStep({super.key, required this.male, required this.onMale});

  Widget _card(String title, IconData icon, Color color, bool value) {
    final on = male == value;

    return Expanded(
      child: GestureDetector(
        onTap: () => onMale(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 28),
          decoration: softCard(on ? color.withValues(alpha: 0.12) : Colors.white)
              .copyWith(
            border: Border.all(
              color: on ? color : Colors.transparent,
              width: 3,
            ),
          ),
          child: Column(
            children: [
              AnimatedScale(
                scale: on ? 1.15 : 1,
                duration: const Duration(milliseconds: 250),
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on ? color : color.withValues(alpha: 0.14),
                  ),
                  child: Icon(
                    icon,
                    size: 48,
                    color: on ? Colors.white : color,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _card('Мужчина', Icons.male_rounded, const Color(0xFF3D8BFD), true),
        const SizedBox(width: 14),
        _card('Женщина', Icons.female_rounded, const Color(0xFFE9568F), false),
      ],
    );
  }
}

/// Карточка с большим числом, кнопками − + и ползунком
class SliderRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label, unit;
  final double value, min, max, step;
  final ValueChanged<double> onChanged;
  const SliderRow({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.unit,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
  });

  String get _text =>
      value == value.roundToDouble() ? '${value.round()}' : value.toStringAsFixed(1);

  void _set(double v) => onChanged(v.clamp(min, max).toDouble());

  Widget _round(IconData i, VoidCallback onTap) => IconButton(
    onPressed: onTap,
    icon: Icon(i, size: 26),
    style: IconButton.styleFrom(
      backgroundColor: color.withValues(alpha: 0.13),
      foregroundColor: color,
      fixedSize: const Size(48, 48),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: softCard(),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _round(Icons.remove_rounded, () => _set(value - step)),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      _text,
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      unit,
                      style: TextStyle(fontSize: 17, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              _round(Icons.add_rounded, () => _set(value + step)),
            ],
          ),
          Slider(
            value: value.clamp(min, max).toDouble(),
            min: min,
            max: max,
            divisions: ((max - min) / step).round(),
            activeColor: color,
            inactiveColor: color.withValues(alpha: 0.18),
            onChanged: (v) => _set((v / step).round() * step),
          ),
        ],
      ),
    );
  }
}

/// Шаг «Вес, рост, возраст»
class BodyStep extends StatelessWidget {
  final double weight, height, age;
  final ValueChanged<double> onWeight, onHeight, onAge;
  const BodyStep({
    super.key,
    required this.weight,
    required this.height,
    required this.age,
    required this.onWeight,
    required this.onHeight,
    required this.onAge,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SliderRow(
          icon: Icons.monitor_weight_rounded,
          color: kTeal,
          label: 'Вес',
          unit: 'кг',
          value: weight,
          min: 30,
          max: 200,
          step: 0.5,
          onChanged: onWeight,
        ),
        SliderRow(
          icon: Icons.height_rounded,
          color: const Color(0xFF3D8BFD),
          label: 'Рост',
          unit: 'см',
          value: height,
          min: 100,
          max: 220,
          step: 1,
          onChanged: onHeight,
        ),
        SliderRow(
          icon: Icons.cake_rounded,
          color: const Color(0xFFE9568F),
          label: 'Возраст',
          unit: 'лет',
          value: age,
          min: 10,
          max: 90,
          step: 1,
          onChanged: onAge,
        ),
      ],
    );
  }
}