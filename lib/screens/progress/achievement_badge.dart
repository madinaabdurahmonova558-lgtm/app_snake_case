
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class AchievementBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool earned;

  const AchievementBadge({
    super.key,
    required this.icon,
    required this.label,
    required this.earned,
  });

  @override
  Widget build(BuildContext context) {
    final color = earned
        ? Colors.amber.shade700
        : Colors.grey.shade400;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: SizedBox(
        width: 24.w,
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(3.5.w),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: color,
                size: 26.sp,
              ),
            ),
            SizedBox(height: 0.6.h),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: earned
                    ? Colors.black87
                    : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
