import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';

/// 0 = слишком короткий, 1 = слабый, 2 = средний, 3 = надёжный
int passwordStrength(String p) {
  if (p.length < 6) return 0;
  var s = 1;
  final hasLetter = RegExp(r'[A-Za-zА-Яа-я]').hasMatch(p);
  final hasDigit = RegExp(r'\d').hasMatch(p);
  final hasOther = RegExp(r'[^A-Za-zА-Яа-я0-9]').hasMatch(p);
  if (p.length >= 8 && hasLetter && hasDigit) s = 2;
  if (p.length >= 10 && hasLetter && hasDigit && hasOther) s = 3;
  return s;
}

/// Полоска надёжности пароля
class PasswordStrengthBar extends StatelessWidget {
  final String password;
  const PasswordStrengthBar({super.key, required this.password});

  @override
  Widget build(BuildContext context) {
    final s = passwordStrength(password);
    final colors = [Colors.redAccent, Colors.orange, kGreen];
    final labels = [
      'Слишком короткий (минимум 6 символов)',
      'Слабый пароль',
      'Средний пароль',
      'Надёжный пароль',
    ];
    final color = s == 0 ? Colors.redAccent : colors[s - 1];

    return Padding(
      padding: EdgeInsets.only(bottom: 1.6.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (int i = 0; i < 3; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 6,
                    margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                    decoration: BoxDecoration(
                      color: i < s ? color : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 0.6.h),
          Text(
            password.isEmpty
                ? 'Придумай пароль минимум из 6 символов'
                : labels[s],
            style: TextStyle(
              fontSize: 12.sp,
              color: password.isEmpty ? Colors.grey[600] : color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Кнопки быстрого ввода: @, @gmail.com, @mail.ru, @yandex.ru
class EmailQuickKeys extends StatelessWidget {
  final TextEditingController ctrl;
  final FocusNode focus;
  const EmailQuickKeys({super.key, required this.ctrl, required this.focus});

  static const domains = ['@gmail.com', '@mail.ru', '@yandex.ru'];

  void _setText(String text, int cursor) {
    ctrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
    focus.requestFocus();
  }

  /// Вставляет @ там, где стоит курсор
  void _insertAt() {
    final t = ctrl.text;
    if (t.contains('@')) {
      focus.requestFocus();
      return;
    }
    var pos = t.length;
    final s = ctrl.selection;
    if (s.isValid && s.start >= 0 && s.start <= t.length) pos = s.start;
    _setText('${t.substring(0, pos)}@${t.substring(pos)}', pos + 1);
  }

  /// Заменяет всё после @ (или добавляет) на выбранный домен
  void _domain(String d) {
    final t = ctrl.text;
    final i = t.indexOf('@');
    final text = (i >= 0 ? t.substring(0, i) : t) + d;
    _setText(text, text.length);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.6.h),
      child: Wrap(
        spacing: 2.w,
        runSpacing: 0,
        children: [
          ActionChip(
            visualDensity: VisualDensity.compact,
            label: Text(
              '@',
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
            ),
            onPressed: _insertAt,
          ),
          for (final d in domains)
            ActionChip(
              visualDensity: VisualDensity.compact,
              label: Text(d, style: TextStyle(fontSize: 12.5.sp)),
              onPressed: () => _domain(d),
            ),
        ],
      ),
    );
  }
}