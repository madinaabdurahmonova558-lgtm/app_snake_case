import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../core/constants.dart';

class StatusCard extends StatelessWidget {
  final double eaten, target;
  const StatusCard({super.key, required this.eaten, required this.target});

  @override
  Widget build(BuildContext context) {
    final ratio = target == 0 ? 0.0 : eaten / target;
    final left = (target - eaten).round();
    final now = DateTime.now();
    final hourFrac = now.hour + now.minute / 60;
    final expected = ((hourFrac - 7) / 15).clamp(0.0, 1.0); // сколько уже "должен" был съесть

    String title, text;
    IconData icon;
    Color color;

    if (ratio > 1.1) {
      title = 'Слишком много!';
      text = 'Ты съел на ${(-left)} ккал больше нормы. '
          'Больше не ешь сегодня, а завтра съешь чуть меньше, чтобы вес не рос.';
      icon = Icons.warning_amber_rounded;
      color = Colors.redAccent;
    } else if (ratio >= 0.95) {
      title = 'Отлично!';
      text = 'Норма набрана. Это хорошо, больше есть не нужно.';
      icon = Icons.emoji_events_rounded;
      color = kGreen;
    } else if (ratio < expected - 0.2) {
      title = 'Ты ешь мало';
      text = 'Нужно поесть побольше. Осталось примерно $left ккал.';
      icon = Icons.arrow_upward_rounded;
      color = Colors.orange;
    } else {
      title = 'Всё хорошо';
      text = 'Ты идёшь по плану. Осталось примерно $left ккал.';
      icon = Icons.check_circle_rounded;
      color = kGreen;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.2), end: Offset.zero).animate(anim),
          child: child,
        ),
      ),
      child: Container(
        key: ValueKey(title),
        padding: EdgeInsets.all(5.w),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
        ),
        child: Row(children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28.sp),
            ),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w800, color: color)),
              SizedBox(height: 0.6.h),
              Text(text, style: TextStyle(fontSize: 15.sp, color: Colors.black87)),
            ]),
          ),
        ]),
      ),
    );
  }
}