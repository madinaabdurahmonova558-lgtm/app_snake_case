import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../core/advice.dart';
import '../core/constants.dart';

class AdviceCard extends StatelessWidget {
  final List<Advice> items;
  final String title;
  final IconData icon;

  const AdviceCard({
    super.key,
    required this.items,
    this.title = 'Советы по питанию',
    this.icon = Icons.lightbulb_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: cardDeco(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: Colors.amber, size: 26.sp),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(title, style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.w800)),
          ),
        ]),
        SizedBox(height: 2.h),
        for (int i = 0; i < items.length; i++) _AdviceRow(advice: items[i], index: i),
      ]),
    );
  }
}

class _AdviceRow extends StatelessWidget {
  final Advice advice;
  final int index;
  const _AdviceRow({required this.advice, required this.index});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + (index > 5 ? 5 : index) * 150),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(24 * (1 - v), 0), child: child),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: 2.h),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: EdgeInsets.all(2.8.w),
            decoration: BoxDecoration(
              color: advice.color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(advice.icon, color: advice.color, size: 24.sp),
          ),
          SizedBox(width: 3.5.w),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(advice.title,
                  style: TextStyle(
                      fontSize: 17.sp, fontWeight: FontWeight.w800, color: advice.color)),
              SizedBox(height: 0.4.h),
              Text(advice.text, style: TextStyle(fontSize: 14.sp, color: Colors.black87)),
            ]),
          ),
        ]),
      ),
    );
  }
}