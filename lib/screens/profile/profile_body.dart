import 'package:app_snake_case/screens/home/dialog/numder_dialog.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';
import '../home/home_styles.dart';

/// Пол, вес, рост и возраст: кнопки "−" и "+" или нажми на число
class BodyCard extends StatelessWidget {
  final bool male;
  final ValueChanged<bool> onMale;
  final double weight, height;
  final int age;
  final ValueChanged<double> onWeight, onHeight;
  final ValueChanged<int> onAge;
  const BodyCard({
    super.key,
    required this.male,
    required this.onMale,
    required this.weight,
    required this.height,
    required this.age,
    required this.onWeight,
    required this.onHeight,
    required this.onAge,
  });

  String _f(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

  Widget _gender(String title, IconData icon, bool value) {
    final on = male == value;

    return Expanded(
      child: GestureDetector(
        onTap: () => onMale(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: EdgeInsets.symmetric(vertical: 1.5.h),
          decoration: BoxDecoration(
            color: on ? kGreen : kBg,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: on ? Colors.white : Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: on ? Colors.white : Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _btn(IconData icon, Color color, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: color.withValues(alpha: 0.3),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(icon, color: color, size: 26),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String label,
    required String unit,
    required double value,
    required double min,
    required double max,
    required double step,
    required ValueChanged<double> onChanged,
  }) {
    void change(double v) => onChanged(v.clamp(min, max).toDouble());

    return Container(
      margin: EdgeInsets.only(top: 1.4.h),
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.3.h),
      decoration: BoxDecoration(
        color: kBg,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                final v = await showDialog<double>(
                  context: context,
                  builder: (_) => NumberDialog(
                    icon: icon,
                    color: color,
                    title: label,
                    suffix: unit,
                    min: min,
                    max: max,
                    step: step,
                    initial: value,
                  ),
                );
                if (v != null) onChanged(v);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: _f(value),
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.black87,
                            ),
                          ),
                          TextSpan(
                            text: ' $unit',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _btn(Icons.remove_rounded, color, () => change(value - step)),
          SizedBox(width: 2.5.w),
          _btn(Icons.add_rounded, color, () => change(value + step)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: softCard(),
      child: Column(
        children: [
          const CardTitle(Icons.badge_rounded, 'Вес, рост, возраст', kGreen),
          SizedBox(height: 2.h),
          Row(
            children: [
              _gender('Мужчина', Icons.male_rounded, true),
              SizedBox(width: 3.w),
              _gender('Женщина', Icons.female_rounded, false),
            ],
          ),
          _row(
            context,
            icon: Icons.monitor_weight_rounded,
            color: kTeal,
            label: 'Вес',
            unit: 'кг',
            value: weight,
            min: 30,
            max: 250,
            step: 0.5,
            onChanged: onWeight,
          ),
          _row(
            context,
            icon: Icons.height_rounded,
            color: Colors.blue,
            label: 'Рост',
            unit: 'см',
            value: height,
            min: 100,
            max: 230,
            step: 1,
            onChanged: onHeight,
          ),
          _row(
            context,
            icon: Icons.cake_rounded,
            color: Colors.pink,
            label: 'Возраст',
            unit: 'лет',
            value: age.toDouble(),
            min: 10,
            max: 100,
            step: 1,
            onChanged: (v) => onAge(v.round()),
          ),
          SizedBox(height: 1.2.h),
          Text(
            'Нажми на число, чтобы ввести точно',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
