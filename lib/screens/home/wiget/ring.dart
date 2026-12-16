import 'dart:math' as math;

import 'package:flutter/material.dart';

class Ring extends CustomPainter {
  final double progress;

  const Ring(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.1;
    final rect = (Offset.zero & size).deflate(stroke / 2);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.22);

    canvas.drawArc(rect, 0, math.pi * 2, false, paint);

    if (progress <= 0) return;

    paint.color = Colors.white;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, paint);
  }

  @override
  bool shouldRepaint(Ring old) => old.progress != progress;
}
