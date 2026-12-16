
import 'package:app_snake_case/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Плитка выбора (пол, цель)
class ChoiceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? sub;
  final bool selected;
  final VoidCallback onTap;

  const ChoiceTile({super.key, 
    required this.icon,
    required this.title,
    this.sub,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 1.5.w),
        decoration: BoxDecoration(
          color: selected ? kGreen.withValues(alpha: 0.12) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? kGreen : Colors.grey.shade200,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: selected ? 1.15 : 1,
              duration: const Duration(milliseconds: 250),
              child: Icon(
                icon,
                color: selected ? kGreen : Colors.grey[600],
                size: 28.sp,
              ),
            ),
            SizedBox(height: 0.8.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.black87 : Colors.grey[800],
                ),
              ),
            ),
            if (sub != null) ...[
              SizedBox(height: 0.3.h),
              Text(
                sub!,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(fontSize: 15.sp, color: Colors.grey[600]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
