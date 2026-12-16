import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';

class MacroBar extends StatelessWidget {
  final String name;
  final double value, target;
  final Color color;
  final String unit;
  const MacroBar(
    this.name,
    this.value,
    this.target,
    this.color, {
    super.key,
    this.unit = 'г',
  });

  @override
  Widget build(BuildContext context) {
    final r = target == 0 ? 0.0 : (value / target).clamp(0.0, 1.0);

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              SizedBox(width: 1.5.w),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15.sp, color: Colors.grey[700]),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '${v.round()} $unit',
                style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          SizedBox(height: 1.3.h),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: r),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 10,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
            ),
          ),
          SizedBox(height: 0.8.h),
          Text(
            'из ${target.round()}',
            style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
