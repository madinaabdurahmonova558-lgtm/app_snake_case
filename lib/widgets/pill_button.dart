import 'package:flutter/material.dart';

/// Зелёная кнопка-таблетка: как "Сохранить" на макете
class PillButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;

  const PillButton(
    this.text, {
    super.key,
    this.icon,
    this.onPressed,
    this.loading = false,
  });

  static const _green = Color(0xFF66CC7A);

  @override
  Widget build(BuildContext context) {
    final off = onPressed == null || loading;

    return SizedBox(
      width: double.infinity,
      height: 58,
      child: Material(
        color: off ? _green.withValues(alpha: 0.6) : _green,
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
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: Colors.white, size: 24),
                        const SizedBox(width: 10),
                      ],
                      Text(
                        text,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}