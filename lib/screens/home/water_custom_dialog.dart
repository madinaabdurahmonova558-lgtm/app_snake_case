import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import 'dialog/water_dialogs.dart';

class _Quick {
  final int ml;
  final String label;
  final IconData icon;
  const _Quick(this.ml, this.label, this.icon);
}

const _quick = <_Quick>[
  _Quick(100, 'Глоток', Icons.water_drop_outlined),
  _Quick(200, 'Чашка', Icons.coffee_rounded),
  _Quick(250, 'Стакан', Icons.local_drink_rounded),
  _Quick(330, 'Банка', Icons.sports_bar_rounded),
  _Quick(500, 'Бутылка', Icons.liquor_rounded),
  _Quick(1000, 'Литр', Icons.water_rounded),
];

/// Окно «Сколько ты выпил?». Возвращает число миллилитров.
Future<int?> showCustomWaterDialog(
  BuildContext context, {
  required double current,
  required double norm,
}) =>
    showSoftDialog<int>(context, _CustomWaterDialog(current: current, norm: norm));

class _CustomWaterDialog extends StatefulWidget {
  final double current, norm;
  const _CustomWaterDialog({required this.current, required this.norm});

  @override
  State<_CustomWaterDialog> createState() => _CustomWaterDialogState();
}

class _CustomWaterDialogState extends State<_CustomWaterDialog> {
  final ctrl = TextEditingController();

  int get value => int.tryParse(ctrl.text) ?? 0;
  bool get valid => value > 0 && value <= 5000;

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  void _pick(int ml) {
    final t = '$ml';
    ctrl.value = TextEditingValue(
      text: t,
      selection: TextSelection.collapsed(offset: t.length),
    );
    setState(() {});
  }

  /// Подсказка под полем: сколько станет после добавления
  Widget _preview() {
    TextStyle style(Color c) =>
        TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: c);

    if (value <= 0) {
      return Text('Выбери готовое или введи своё число', style: style(Colors.grey.shade600));
    }
    if (value > 5000) {
      return Text('Слишком много за один раз (максимум 5000 мл)',
          style: style(Colors.redAccent));
    }
    final total = widget.current + value;
    if (widget.norm > 0 && total >= widget.norm) {
      return Text('Станет ${total.round()} мл. Норма выполнена! 🎉',
          style: style(Colors.green.shade600));
    }
    return Text('Станет ${total.round()} из ${widget.norm.round()} мл',
        style: style(Colors.blue.shade700));
  }

  Widget _header() {
    return Column(children: [
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 800),
        curve: Curves.elasticOut,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: Container(
          padding: EdgeInsets.all(3.8.w),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Colors.blue.shade300, Colors.blue.shade600],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(Icons.water_drop_rounded, color: Colors.white, size: 26.sp),
        ),
      ),
      SizedBox(height: 1.8.h),
      Text('Сколько ты выпил?',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800)),
    ]);
  }

  Widget _field() {
    return TextField(
      controller: ctrl,
      autofocus: true,
      textAlign: TextAlign.center,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
      ],
      onChanged: (_) => setState(() {}),
      onSubmitted: (_) {
        if (valid) Navigator.pop(context, value);
      },
      style: TextStyle(fontSize: 26.sp, fontWeight: FontWeight.w900, color: Colors.blue.shade700),
      decoration: InputDecoration(
        hintText: '0',
        hintStyle: TextStyle(fontSize: 26.sp, fontWeight: FontWeight.w900, color: Colors.blue.shade100),
        suffixText: 'мл',
        suffixStyle: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700, color: Colors.blue.shade400),
        filled: true,
        fillColor: Colors.blue.withValues(alpha: 0.08),
        contentPadding: EdgeInsets.symmetric(vertical: 1.8.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(5.w, 3.h, 5.w, 2.5.h),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _header(),
          SizedBox(height: 2.h),
          _field(),
          SizedBox(height: 1.h),
          _preview(),
          SizedBox(height: 2.h),
          LayoutBuilder(builder: (context, box) {
            final gap = 2.5.w;
            final w = (box.maxWidth - gap * 2) / 3;
            return Wrap(spacing: gap, runSpacing: gap, children: [
              for (final q in _quick)
                SizedBox(
                  width: w,
                  child: _QuickTile(q: q, selected: value == q.ml, onTap: () => _pick(q.ml)),
                ),
            ]);
          }),
          SizedBox(height: 3.h),
          DialogButtons(
            okLabel: valid ? 'Добавить $value мл' : 'Добавить',
            color: Colors.blue,
            onOk: valid ? () => Navigator.pop(context, value) : null,
            onCancel: () => Navigator.pop(context),
          ),
        ]),
      ),
    );
  }
}

/// Плитка быстрого выбора: иконка, число и подпись
class _QuickTile extends StatelessWidget {
  final _Quick q;
  final bool selected;
  final VoidCallback onTap;
  const _QuickTile({required this.q, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = Colors.blue.shade600;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(vertical: 1.2.h),
        decoration: BoxDecoration(
          color: selected ? Colors.blue.withValues(alpha: 0.12) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? c : Colors.grey.shade200, width: 2),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AnimatedScale(
            scale: selected ? 1.15 : 1,
            duration: const Duration(milliseconds: 220),
            child: Icon(q.icon, size: 21.sp, color: selected ? c : Colors.grey[500]),
          ),
          SizedBox(height: 0.4.h),
          Text('${q.ml}',
              style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: selected ? c : Colors.black87)),
          Text(q.label, style: TextStyle(fontSize: 11.5.sp, color: Colors.grey[600])),
        ]),
      ),
    );
  }
}