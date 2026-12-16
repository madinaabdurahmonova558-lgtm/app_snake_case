import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../core/constants.dart';
import '../../../models/user_profile.dart';
import '../water_custom_dialog.dart';
import '../dialog/water_dialogs.dart';

class WaterCard extends StatelessWidget {
  final UserProfile profile;
  const WaterCard({super.key, required this.profile});

  DocumentReference<Map<String, dynamic>> get _doc => waterCol.doc(todayKey());

  /// Прибавляет воду. increment считает сервер, поэтому
  /// два быстрых нажатия всегда дают сумму обоих.
  Future<void> _add(double ml) async {
    try {
      await _doc.set(
        {'ml': FieldValue.increment(ml), 'date': todayKey()},
        SetOptions(merge: true),
      );
    } catch (_) {}
  }

  Future<void> _setZero() async {
    try {
      await _doc.set({'ml': 0.0, 'date': todayKey()});
    } catch (_) {}
  }

  Future<void> _undo(double current) async {
    if (current <= 0) return;
    if (current < 250) {
      await _setZero();
    } else {
      await _add(-250);
    }
  }

  Future<void> _custom(BuildContext context, double current) async {
    final v = await showCustomWaterDialog(context, current: current, norm: profile.water);
    if (v != null && v > 0) await _add(v.toDouble());
  }

  Future<void> _reset(BuildContext context, double current) async {
    final ok = await showResetWaterDialog(context, current: current);
    if (ok == true) await _setZero();
  }

  Widget _addButton(String label, VoidCallback onTap) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 1.6.h),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onPressed: onTap,
      icon: Icon(Icons.local_drink_rounded, size: 19.sp),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800)),
      ),
    );
  }

  Widget _smallButton(String label, IconData icon, Color color, VoidCallback? onTap) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        padding: EdgeInsets.symmetric(vertical: 1.3.h, horizontal: 1.w),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 18.sp),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w600)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _doc.snapshots(),
      builder: (context, snap) {
        final ml = ((snap.data?.data()?['ml']) as num?)?.toDouble() ?? 0.0;
        final norm = profile.water;
        final ratio = norm <= 0 ? 0.0 : ml / norm;
        final done = ratio >= 1;
        final left = norm - ml;

        return Container(
          padding: EdgeInsets.all(5.w),
          decoration: cardDeco(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.water_drop_rounded, color: Colors.blue, size: 22.sp),
              SizedBox(width: 2.w),
              Expanded(
                child: Text('Вода',
                    style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w800)),
              ),
              Text(
                '${ml.round()} / ${norm.round()} мл',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700, color: Colors.blue),
              ),
            ]),
            SizedBox(height: 1.8.h),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: ratio.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(
                  value: v,
                  minHeight: 14,
                  color: Colors.blue,
                  backgroundColor: Colors.blue.withValues(alpha: 0.15),
                ),
              ),
            ),
            SizedBox(height: 1.2.h),
            Text(
              done
                  ? 'Норма воды выполнена! 💧'
                  : 'Осталось ${left.round()} мл, это около ${(left / 250).ceil()} стаканов',
              style: TextStyle(fontSize: 13.5.sp, color: Colors.grey[700]),
            ),
            SizedBox(height: 2.h),
            Row(children: [
              Expanded(child: _addButton('+250 мл', () => _add(250))),
              SizedBox(width: 3.w),
              Expanded(child: _addButton('+500 мл', () => _add(500))),
            ]),
            SizedBox(height: 1.2.h),
            SizedBox(
              width: double.infinity,
              child: _smallButton(
                'Своё количество',
                Icons.edit_rounded,
                Colors.blue,
                () => _custom(context, ml),
              ),
            ),
            SizedBox(height: 1.2.h),
            Row(children: [
              Expanded(
                child: _smallButton(
                  'Убрать 250 мл',
                  Icons.undo_rounded,
                  Colors.blueGrey,
                  ml > 0 ? () => _undo(ml) : null,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _smallButton(
                  'Обнулить',
                  Icons.restart_alt_rounded,
                  Colors.redAccent,
                  ml > 0 ? () => _reset(context, ml) : null,
                ),
              ),
            ]),
          ]),
        );
      },
    );
  }
}