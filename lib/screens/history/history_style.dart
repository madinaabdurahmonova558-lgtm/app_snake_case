import 'package:flutter/material.dart';

import '../../core/constants.dart';

/// Цвет по тому, насколько выполнена норма
Color normColor(double total, double target) {
  final r = target <= 0 ? 0.0 : total / target;
  if (r > 1.1) return Colors.redAccent;
  if (r >= 0.85) return kGreen;
  return Colors.orange;
}

/// Белая карточка для истории
BoxDecoration historyBox() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(30),
  boxShadow: [
    BoxShadow(
      color: const Color(0xFF1B4D3E).withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
  ],
);

/// Старое название, чтобы старые файлы не ломались
BoxDecoration box() => historyBox();
