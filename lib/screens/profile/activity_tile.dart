
import 'package:app_snake_case/core/constants.dart';
import 'package:app_snake_case/screens/profile/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Плитка активности (на всю ширину)
class ActivityTile extends StatelessWidget {
  final Opt<double> opt;
  final bool selected;
  final VoidCallback onTap;

  const ActivityTile({super.key, 
    required this.opt,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.2.h),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: selected ? kGreen.withValues(alpha: 0.12) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? kGreen : Colors.grey.shade200,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: EdgeInsets.all(2.8.w),
                decoration: BoxDecoration(
                  color: selected ? kGreen : Colors.grey.shade200,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  opt.icon,
                  color: selected ? Colors.white : Colors.grey[700],
                  size: 22.sp,
                ),
              ),
              SizedBox(width: 3.5.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      opt.title,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 0.2.h),
                    Text(
                      opt.sub,
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.check_circle_rounded,
                  color: kGreen,
                  size: 24.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}