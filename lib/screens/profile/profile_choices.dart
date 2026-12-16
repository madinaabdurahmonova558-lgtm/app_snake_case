import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';
import '../home/home_styles.dart';
import 'profile_options.dart';

/// Цель: три кнопки в ряд
class GoalCard extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  const GoalCard({super.key, required this.value, required this.onChanged});

  Widget _item(Opt<int> o) {
    final on = value == o.value;

    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(o.value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: EdgeInsets.symmetric(vertical: 1.8.h, horizontal: 1.w),
          decoration: BoxDecoration(
            color: on ? kGreen : kBg,
            borderRadius: BorderRadius.circular(24),
            boxShadow: on
                ? [
                    BoxShadow(
                      color: kGreen.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Icon(
                o.icon,
                size: 30,
                color: on ? Colors.white : Colors.grey[600],
              ),
              SizedBox(height: 0.8.h),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  o.title,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w900,
                    color: on ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  o.sub,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: on ? Colors.white70 : Colors.grey[600],
                  ),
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
    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: softCard(),
      child: Column(
        children: [
          const CardTitle(Icons.flag_rounded, 'Моя цель', Colors.deepOrange),
          SizedBox(height: 1.8.h),
          Row(children: [for (final o in goalOptions) _item(o)]),
        ],
      ),
    );
  }
}

/// Одна строка выбора с иконкой и галочкой
class ChoiceRow<T> extends StatelessWidget {
  final Opt<T> opt;
  final bool selected;
  final VoidCallback onTap;
  const ChoiceRow({
    super.key,
    required this.opt,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: EdgeInsets.only(top: 1.2.h),
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: selected ? kGreen.withValues(alpha: 0.12) : kBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? kGreen : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected ? kGreen : Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                opt.icon,
                color: selected ? Colors.white : Colors.grey[600],
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    opt.title,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    opt.sub,
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: selected ? kGreen : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}

/// Карточка со списком вариантов
class ChoiceCard<T> extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final List<Opt<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  const ChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.color,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: softCard(),
      child: Column(
        children: [
          CardTitle(icon, title, color),
          for (final o in options)
            ChoiceRow<T>(
              opt: o,
              selected: value == o.value,
              onTap: () => onChanged(o.value),
            ),
        ],
      ),
    );
  }
}
