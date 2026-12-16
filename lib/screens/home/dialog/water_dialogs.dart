import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Окно с плавным появлением: масштаб + прозрачность
Future<T?> showSoftDialog<T>(BuildContext context, Widget child) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Закрыть',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (_, _, _) => child,
    transitionBuilder: (_, anim, _, c) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(
        scale: anim.drive(CurveTween(curve: Curves.easeOutBack)),
        child: c,
      ),
    ),
  );
}

/// Две кнопки внизу окна: «Отмена» и главная
class DialogButtons extends StatelessWidget {
  final String okLabel;
  final Color color;
  final VoidCallback? onOk;
  final VoidCallback onCancel;

  const DialogButtons({
    super.key,
    required this.okLabel,
    required this.color,
    required this.onOk,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    final pad = EdgeInsets.symmetric(vertical: 1.8.h);

    return Row(children: [
      Expanded(
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(padding: pad, shape: shape),
          onPressed: onCancel,
          child: Text('Отмена',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700)),
        ),
      ),
      SizedBox(width: 3.w),
      Expanded(
        flex: 2,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            disabledBackgroundColor: color.withValues(alpha: 0.3),
            disabledForegroundColor: Colors.white70,
            elevation: 4,
            shadowColor: color.withValues(alpha: 0.5),
            padding: pad,
            shape: shape,
          ),
          onPressed: onOk,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(okLabel,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800)),
          ),
        ),
      ),
    ]);
  }
}

/// Окно «Обнулить воду?». Возвращает true, если нажали «Да, обнулить».
Future<bool?> showResetWaterDialog(BuildContext context, {required double current}) =>
    showSoftDialog<bool>(context, _ResetWaterDialog(current: current));

class _ResetWaterDialog extends StatelessWidget {
  final double current;
  const _ResetWaterDialog({required this.current});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 6.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(5.w, 3.h, 5.w, 2.5.h),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, v, child) =>
                Transform.rotate(angle: (1 - v) * -math.pi, child: child),
            child: Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.restart_alt_rounded, color: Colors.redAccent, size: 30.sp),
            ),
          ),
          SizedBox(height: 2.h),
          Text('Обнулить воду?',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800)),
          SizedBox(height: 1.h),
          Text(
            'Сейчас выпито ${current.round()} мл.\nСчётчик за сегодня станет 0 мл.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
          ),
          SizedBox(height: 3.h),
          DialogButtons(
            okLabel: 'Да, обнулить',
            color: Colors.redAccent,
            onOk: () => Navigator.pop(context, true),
            onCancel: () => Navigator.pop(context, false),
          ),
        ]),
      ),
    );
  }
}