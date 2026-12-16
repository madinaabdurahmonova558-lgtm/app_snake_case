import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';

/// Значок и название приложения
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1100),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: Container(
            padding: EdgeInsets.all(4.w),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [kGreen, kTeal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(Icons.eco_rounded, size: 32.sp, color: Colors.white),
          ),
        ),
        SizedBox(height: 1.8.h),
        Text(
          'Питание',
          style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w900),
        ),
        SizedBox(height: 0.6.h),
        Text(
          'Следи за едой, водой и весом',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.5.sp, color: Colors.grey[600]),
        ),
      ],
    );
  }
}

/// Кнопка «Войти» или «Создать аккаунт»
class LoginButton extends StatelessWidget {
  final bool register, loading;
  final VoidCallback onPressed;
  const LoginButton({
    super.key,
    required this.register,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 7.h,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: kGreen,
          foregroundColor: Colors.white,
          elevation: 6,
          shadowColor: kGreen.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: loading ? null : onPressed,
        child: loading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                register ? 'Создать аккаунт' : 'Войти',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }
}

/// Подсказка: совпадают ли пароли
class MatchHint extends StatelessWidget {
  final String first, second;
  const MatchHint({super.key, required this.first, required this.second});

  @override
  Widget build(BuildContext context) {
    if (second.isEmpty) return const SizedBox.shrink();
    final ok = first == second;
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: 1.2.h),
        child: Text(
          ok ? 'Пароли совпадают ✓' : 'Пароли не совпадают',
          style: TextStyle(
            fontSize: 12.5.sp,
            color: ok ? kGreen : Colors.redAccent,
          ),
        ),
      ),
    );
  }
}
