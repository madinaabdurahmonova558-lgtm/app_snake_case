import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';

const _darkGreen = Color(0xFF1B8A4B);

/// Логотип (плавно покачивается), название и три значка
class AuthHeader extends StatefulWidget {
  const AuthHeader({super.key});

  @override
  State<AuthHeader> createState() => _AuthHeaderState();
}

class _AuthHeaderState extends State<AuthHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Widget _logo() {
    return AnimatedBuilder(
      animation: c,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, math.sin(c.value * 2 * math.pi) * 6),
        child: child,
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.elasticOut,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: Container(
          padding: EdgeInsets.all(2.2.w),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.7),
            boxShadow: [
              BoxShadow(
                color: kGreen.withValues(alpha: 0.35),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Container(
            padding: EdgeInsets.all(5.w),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [kGreen, kTeal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(Icons.eco_rounded, size: 34.sp, color: Colors.white),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _logo(),
        SizedBox(height: 2.h),
        ShaderMask(
          shaderCallback: (r) =>
              const LinearGradient(colors: [_darkGreen, kTeal]).createShader(r),
          child: Text(
            'Питание',
            style: TextStyle(
              fontSize: 26.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(height: 0.6.h),
        Text(
          'Следи за едой, водой и весом',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14.5.sp, color: Colors.grey[600]),
        ),
        SizedBox(height: 1.8.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          alignment: WrapAlignment.center,
          children: const [
            _Feature(Icons.restaurant_rounded, Colors.orange, 'Еда'),
            _Feature(Icons.water_drop_rounded, Colors.blue, 'Вода'),
            _Feature(Icons.monitor_weight_rounded, kGreen, 'Вес'),
          ],
        ),
      ],
    );
  }
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  const _Feature(this.icon, this.color, this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 0.7.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 15.sp),
          SizedBox(width: 1.5.w),
          Text(
            text,
            style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Заголовок карточки, который плавно меняется: вход / регистрация
class AuthTitle extends StatelessWidget {
  final bool register;
  const AuthTitle({super.key, required this.register});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.centerLeft,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.2),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        ),
        child: Column(
          key: ValueKey(register),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              register ? 'Создай аккаунт' : 'С возвращением! 👋',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 0.4.h),
            Text(
              register ? 'Это займёт меньше минуты' : 'Войди, чтобы продолжить',
              style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Строка внизу экрана
class AuthFooter extends StatelessWidget {
  const AuthFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.lock_outline_rounded, size: 14.sp, color: Colors.grey[500]),
        SizedBox(width: 1.5.w),
        Flexible(
          child: Text(
            'Твои данные защищены и видны только тебе',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[500]),
          ),
        ),
      ],
    );
  }
}
