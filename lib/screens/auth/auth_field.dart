import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';

const _border = Color(0xFFE3E8EF);

OutlineInputBorder _b(Color c, double w) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w),
    );

/// Поле входа: подпись сверху, светлая рамка, при фокусе всё становится зелёным
class AuthField extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final IconData icon;
  final String? hint;
  final TextInputType? type;
  final bool obscure, autocorrect;
  final Widget? suffix;
  final FocusNode? focus;
  final TextInputAction action;
  final TextCapitalization cap;
  final ValueChanged<String>? onChanged, onSubmitted;

  const AuthField({
    super.key,
    required this.label,
    required this.ctrl,
    required this.icon,
    this.hint,
    this.type,
    this.obscure = false,
    this.autocorrect = true,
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
      padding: EdgeInsets.only(bottom: 1.8.h),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: TextStyle(
                fontSize: 13.sp, fontWeight: FontWeight.w700, color: Colors.grey[800])),
        SizedBox(height: 0.8.h),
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
          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
                fontSize: 14.sp, color: Colors.grey[400], fontWeight: FontWeight.w400),
            prefixIcon: Icon(icon),
            prefixIconColor: WidgetStateColor.resolveWith(
              (s) => s.contains(WidgetState.focused) ? kGreen : Colors.grey.shade600,
            ),
            suffixIcon: suffix,
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.9.h),
            border: _b(_border, 1.5),
            enabledBorder: _b(_border, 1.5),
            focusedBorder: _b(kGreen, 2),
          ),
        ),
      ]),
    );
  }
}

/// «Пароли совпадают ✓» или «Пароли не совпадают»
class PasswordMatchHint extends StatelessWidget {
  final String pass, pass2;
  const PasswordMatchHint({super.key, required this.pass, required this.pass2});

  @override
  Widget build(BuildContext context) {
    if (pass2.isEmpty) return const SizedBox.shrink();
    final ok = pass == pass2;
    final color = ok ? kGreen : Colors.redAccent;
    return Padding(
      padding: EdgeInsets.only(bottom: 1.2.h),
      child: Row(children: [
        Icon(ok ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 16.sp, color: color),
        SizedBox(width: 1.5.w),
        Text(ok ? 'Пароли совпадают' : 'Пароли не совпадают',
            style: TextStyle(fontSize: 12.5.sp, color: color)),
      ]),
    );
  }
}