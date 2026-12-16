import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';

/// Понятное сообщение для кода ошибки Firebase Auth
String authMessage(String code) {
  switch (code) {
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'Неверный email или пароль. Нажми «Забыли пароль?»';
    case 'invalid-email':
      return 'Неверный формат email';
    case 'email-already-in-use':
      return 'Этот email уже зарегистрирован';
    case 'weak-password':
      return 'Пароль слишком простой (минимум 6 символов)';
    case 'network-request-failed':
      return 'Нет интернета';
    case 'too-many-requests':
      return 'Слишком много попыток. Подожди немного';
    case 'operation-not-allowed':
      return 'Вход по email не включён в Firebase';
    default:
      return 'Ошибка входа ($code)';
  }
}

/// Поле входа с подписью сверху
class LoginField extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final IconData icon;
  final String? hint;
  final TextInputType? type;
  final bool obscure, autocorrect, tight;
  final Widget? suffix;
  final FocusNode? focus;
  final TextInputAction action;
  final TextCapitalization cap;
  final ValueChanged<String>? onChanged, onSubmitted;

  const LoginField({
    super.key,
    required this.label,
    required this.ctrl,
    required this.icon,
    this.hint,
    this.type,
    this.obscure = false,
    this.autocorrect = true,
    this.tight = false,
    this.suffix,
    this.focus,
    this.action = TextInputAction.next,
    this.cap = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final fix = autocorrect && !obscure;
    return Padding(
      padding: EdgeInsets.only(bottom: tight ? 0.6.h : 1.6.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 0.7.h),
          TextField(
            controller: ctrl,
            focusNode: focus,
            obscureText: obscure,
            enableSuggestions: fix,
            autocorrect: fix,
            keyboardType: type,
            textInputAction: action,
            textCapitalization: cap,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            style: TextStyle(fontSize: 15.sp),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(fontSize: 14.sp, color: Colors.grey[400]),
              prefixIcon: Icon(icon),
              suffixIcon: suffix,
              filled: true,
              fillColor: kBg,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 4.w,
                vertical: 1.8.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: kGreen, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Глаз: пароль скрыт = перечёркнутый глаз
class EyeButton extends StatelessWidget {
  final bool hidden;
  final VoidCallback onTap;
  const EyeButton({super.key, required this.hidden, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        hidden ? Icons.visibility_off_rounded : Icons.visibility_rounded,
      ),
      onPressed: onTap,
    );
  }
}

/// Красная плашка с ошибкой
class ErrorBox extends StatelessWidget {
  final String text;
  const ErrorBox(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.5.w),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.redAccent),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13.sp, color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }
}