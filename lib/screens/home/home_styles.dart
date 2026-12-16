import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Общий вид белой карточки
BoxDecoration softCard([Color color = Colors.white]) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(30),
  boxShadow: [
    BoxShadow(
      color: const Color(0xFF1B4D3E).withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
  ],
);

/// Заголовок карточки с цветным значком
class CardTitle extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Widget? trailing;
  const CardTitle(
    this.icon,
    this.text,
    this.color, {
    super.key,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800),
          ),
        ),
        trailing ?? const SizedBox.shrink(),
      ],
    );
  }
}