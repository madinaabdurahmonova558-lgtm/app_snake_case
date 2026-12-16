import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';

const _darkGreen = Color(0xFF1B8A4B);

/// Переключатель «Войти / Регистрация» с плавно скользящей плашкой
class AuthTabs extends StatelessWidget {
  Future<void> googleSignIn() async {
  try {
    await FirebaseAuth.instance.signInWithProvider(GoogleAuthProvider());
  } catch (e) {
    debugPrint('GOOGLE: $e');
  }
}
  final bool register;
  final ValueChanged<bool> onChanged;
  const AuthTabs({super.key, required this.register, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(1.2.w),
      decoration: BoxDecoration(
        color: kBg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: SizedBox(
        height: 6.2.h,
        child: Stack(children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: register ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(children: [
            Expanded(
              child: _Tab('Войти', Icons.login_rounded, !register, () => onChanged(false)),
            ),
            Expanded(
              child: _Tab('Регистрация', Icons.person_add_alt_1_rounded, register,
                  () => onChanged(true)),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _Tab(this.label, this.icon, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    final color = selected ? _darkGreen : Colors.grey.shade600;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 17.sp, color: color),
            SizedBox(width: 1.5.w),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: color),
              child: Text(label),
            ),
          ]),
        ),
      ),
    );
  }
}