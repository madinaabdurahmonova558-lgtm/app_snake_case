import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../core/constants.dart';

class RingCard extends StatelessWidget {
  final double eaten, target;
  const RingCard({super.key, required this.eaten, required this.target});

  @override
  Widget build(BuildContext context) {
    final ratio = target == 0 ? 0.0 : eaten / target;
    final color = ratio > 1.1
        ? Colors.redAccent
        : (ratio > 0.95 ? kGreen : Colors.orange);
    final size = math.min(66.w, 300.0);

    return Container(
      padding: EdgeInsets.symmetric(vertical: 3.5.h),
      decoration: cardDeco(),
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: ratio),
          duration: const Duration(milliseconds: 1400),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            final int shown = target == 0 ? 0 : (value * target).round();
            return SizedBox(
              width: size,
              height: size,
              child: CustomPaint(
                painter: _RingPainter(value.clamp(0.0, 1.0), color),
                child: Center(
                  child: SizedBox(
                    width: size * 0.90,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_fire_department_rounded,
                          color: color,
                          size: 24.sp,
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '$shown',
                            style: TextStyle(
                              fontSize: 33.sp,
                              fontWeight: FontWeight.w900,
                              color: color,
                            ),
                          ),
                        ),
                        Text(
                          'из ${target.round()} ккал',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          '${(ratio * 100).round()}%',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  _RingPainter(this.progress, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.075;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );

    final bg = Paint()
      ..color = Colors.grey.shade200
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, bg);

    if (progress <= 0) return;

    final fg = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, fg);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}
