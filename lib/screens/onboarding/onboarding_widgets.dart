import 'package:flutter/material.dart';

import '../../core/constants.dart';

/// Фон как на остальных экранах: светло-зелёный сверху и мягкое сияние
class LeafBackground extends StatelessWidget {
  final Widget child;
  const LeafBackground({super.key, required this.child});

  Widget _glow(double size, Color color) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFD3F3E1), Color(0xFFE6F8EE), kBg],
                stops: [0.0, 0.35, 0.75],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
        Positioned(
          top: -90,
          right: -70,
          child: _glow(320, kGreen.withValues(alpha: 0.28)),
        ),
        Positioned(
          bottom: -120,
          left: -90,
          child: _glow(340, kGreen.withValues(alpha: 0.16)),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

/// Большой заголовок и подпись под ним
class OnbTitle extends StatelessWidget {
  final String title, subtitle;
  const OnbTitle(this.title, this.subtitle, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w900,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(fontSize: 17, height: 1.3, color: Colors.grey[700]),
        ),
      ],
    );
  }
}

/// Зелёная кнопка-таблетка ("Далее", "Готово")
class GreenButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool loading;
  const GreenButton(
    this.text, {
    super.key,
    this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final off = onPressed == null || loading;

    return SizedBox(
      width: double.infinity,
      height: 58,
      child: Material(
        color: off ? kGreen.withValues(alpha: 0.6) : kGreen,
        borderRadius: BorderRadius.circular(40),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: off ? null : onPressed,
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
