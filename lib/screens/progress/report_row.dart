
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class ReportRow extends StatelessWidget {
  final String label, unit;
  final double value, norm;
  final Color color;
  const ReportRow(this.label, this.value, this.norm, this.unit, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
    final ratio = norm <= 0 ? 0.0 : value / norm;
    return Padding(
      padding: EdgeInsets.only(bottom: 1.8.h),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(label, style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700)),
          ),
          Text('${value.round()} / ${norm.round()} $unit',
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[700])),
        ]),
        SizedBox(height: 0.8.h),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: ratio.clamp(0.0, 1.0)),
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
      ]),
    );
  }
}