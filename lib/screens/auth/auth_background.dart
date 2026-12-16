import 'package:flutter/material.dart';

import '../../core/constants.dart';

/// Мягкий светлый фон с цветными кругами
class AuthBackground extends StatelessWidget {
  final Widget child;
  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [kGreen.withValues(alpha: 0.14), kBg, kBg],
            stops: const [0, 0.45, 1],
          ),
        ),
      ),
      Positioned(top: -60, left: -50, child: _Blob(180, kGreen.withValues(alpha: 0.16))),
      Positioned(top: 120, right: -70, child: _Blob(160, kTeal.withValues(alpha: 0.14))),
      Positioned(bottom: -70, left: -40, child: _Blob(200, kGreen.withValues(alpha: 0.10))),
      child,
    ]);
  }
}

class _Blob extends StatelessWidget {
  final double size;
  final Color color;
  const _Blob(this.size, this.color);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}