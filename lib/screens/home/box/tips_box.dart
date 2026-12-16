
import 'package:app_snake_case/core/advice.dart';
import 'package:app_snake_case/screens/home/home_cards.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class TipsBox extends StatelessWidget {
  final List<Advice> items;
  const TipsBox({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: softCard(),
      child: Column(
        children: [
          const CardTitle(
            Icons.lightbulb_rounded,
            'Советы для тебя',
            Colors.amber,
          ),
          for (final a in items)
            Container(
              width: double.infinity,
              margin: EdgeInsets.only(top: 1.5.h),
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: a.color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(a.icon, color: a.color, size: 28),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.title,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          a.text,
                          style: TextStyle(
                            fontSize: 14.sp,
                            height: 1.35,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
