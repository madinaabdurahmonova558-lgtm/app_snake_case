import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../add_meal/add_meal_screen.dart';

/// Главная карточка: кольцо с остатком, три показателя и кнопка «Я поел»
class HomeHero extends StatelessWidget {
  final double eaten, target;
  const HomeHero({super.key, required this.eaten, required this.target});

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ratio = target <= 0 ? 0.0 : eaten / target;
    final left = (target - eaten).round();
    final over = ratio > 1.1;
    final now = DateTime.now();
    final expected = ((now.hour + now.minute / 60 - 7) / 15).clamp(0.0, 1.0);

    final String hint;
    final IconData hintIcon;
    if (over) {
      hint = 'Больше нормы. Завтра ешь чуть легче';
      hintIcon = Icons.warning_amber_rounded;
    } else if (ratio >= 0.95) {
      hint = 'Отлично, норма набрана';
      hintIcon = Icons.emoji_events_rounded;
    } else if (ratio < expected - 0.2) {
      hint = 'Ты ешь мало, пора поесть';
      hintIcon = Icons.restaurant_rounded;
    } else {
      hint = 'Всё идёт по плану';
      hintIcon = Icons.check_circle_rounded;
    }

    final colors = over
        ? const [Color(0xFFFF8A65), Color(0xFFF4511E)]
        : const [Color(0xFF3CC47C), Color(0xFF12897A)];

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => SizedBox(
              width: 210,
              height: 210,
              child: CustomPaint(
                painter: _Ring(v.clamp(0.0, 1.0)),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 34),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          left >= 0 ? 'Осталось' : 'Лишние',
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.white70,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${left.abs()}',
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                        ),
                        const Text(
                          'ккал',
                          style: TextStyle(fontSize: 15, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(22),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _stat('${eaten.round()}', 'Съедено'),
                  VerticalDivider(
                    width: 1,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                  _stat('${target.round()}', 'Норма'),
                  VerticalDivider(
                    width: 1,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                  _stat('${(ratio * 100).round()}%', 'От нормы'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(hintIcon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: colors.last,
                shape: const StadiumBorder(),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddMealScreen()),
              ),
              icon: const Icon(Icons.add_rounded, size: 28),
              label: const Text(
                'Я поел',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Ring extends CustomPainter {
  final double progress;
  const _Ring(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.09;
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
  bool shouldRepaint(_Ring old) => old.progress != progress;
}