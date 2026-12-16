
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Общий вид белой карточки на главной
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

// ---------------- Питательные вещества ----------------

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

/// Четыре цветные плитки 2×2
class NutrientGrid extends StatelessWidget {
  final List<Nutrient> items;
  const NutrientGrid(this.items, {super.key});

  Widget _tile(Nutrient x) {
    final r = x.target <= 0 ? 0.0 : (x.value / x.target).clamp(0.0, 1.0);

    return Expanded(
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: softCard(),
        child: Column(
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: r),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: v,
                        strokeWidth: 7,
                        strokeCap: StrokeCap.round,
                        color: x.color,
                        backgroundColor: x.color.withValues(alpha: 0.14),
                      ),
                    ),
                  ),
                  Icon(x.icon, size: 32, color: x.color),
                ],
              ),
            ),
            SizedBox(height: 1.2.h),
            Text(
              x.name,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: x.color,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${x.value.round()} ${x.unit}',
                style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w900),
              ),
            ),
            Text(
              'из ${x.target.round()}',
              style: TextStyle(fontSize: 13.sp, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < items.length; i += 2) ...[
          if (i > 0) SizedBox(height: 3.w),
          Row(
            children: [
              _tile(items[i]),
              SizedBox(width: 3.w),
              _tile(items[i + 1]),
            ],
          ),
        ],
      ],
    );
  }
}