import 'package:flutter/material.dart';

/// Плавное появление: прозрачность + сдвиг снизу.
/// index задаёт задержку, чтобы блоки появлялись по очереди.
class FadeSlide extends StatelessWidget {
  final Widget child;
  final int index;
  final double dy;

  const FadeSlide({
    super.key,
    required this.child,
    this.index = 0,
    this.dy = 30,
  });

  @override
  Widget build(BuildContext context) {
    final i = index > 8 ? 8 : index;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + i * 110),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, dy * (1 - v)), child: c),
      ),
      child: child,
    );
  }
}