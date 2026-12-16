
import 'package:app_snake_case/core/constants.dart';
import 'package:app_snake_case/models/user_profile.dart';
import 'package:app_snake_case/screens/home/home_cards.dart';
import 'package:app_snake_case/screens/home/dialog/numder_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class WaterBox extends StatelessWidget {
  final UserProfile profile;
  const WaterBox({super.key, required this.profile});

  DocumentReference<Map<String, dynamic>> get _doc => waterCol.doc(todayKey());

  Future<void> _add(double ml) async {
    try {
      await _doc.set({
        'ml': FieldValue.increment(ml),
        'date': todayKey(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('WATER: $e');
    }
  }

  Future<void> _remove(double current) async {
    if (current >= 250) return _add(-250);
    try {
      await _doc.set({'ml': 0.0, 'date': todayKey()});
    } catch (e) {
      debugPrint('WATER: $e');
    }
  }

  Future<void> _custom(BuildContext context) async {
    final v = await showDialog<double>(
      context: context,
      builder: (_) => const NumberDialog(
        icon: Icons.water_drop_rounded,
        color: Color(0xFF1E6FD9),
        quick: [100, 200, 330, 500],
        step: 50,
        title: 'Сколько ты выпил?',
        suffix: 'мл',
        min: 1,
        max: 5000,
      ),
    );
    if (v != null) await _add(v);
  }

  Widget _button(String text, VoidCallback? onTap) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF1E6FD9),
            disabledBackgroundColor: Colors.white.withValues(alpha: 0.35),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: const StadiumBorder(),
          ),
          onPressed: onTap,
          child: FittedBox(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _doc.snapshots(),
      builder: (context, snap) {
        final ml = (snap.data?.data()?['ml'] as num?)?.toDouble() ?? 0.0;
        final norm = profile.water;
        final r = norm <= 0 ? 0.0 : (ml / norm).clamp(0.0, 1.0);

        return Container(
          padding: EdgeInsets.all(5.w),
          decoration: softCard().copyWith(
            gradient: const LinearGradient(
              colors: [Color(0xFF4FB3FF), Color(0xFF1E6FD9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.water_drop_rounded, color: Colors.white),
                  SizedBox(width: 2.w),
                  Text(
                    'Вода',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Своё количество',
                    onPressed: () => _custom(context),
                    icon: const Icon(Icons.edit_rounded, color: Colors.white),
                  ),
                ],
              ),
              Text(
                '${ml.round()} мл',
                style: TextStyle(
                  fontSize: 30.sp,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              Text(
                'из ${norm.round()} мл',
                style: TextStyle(fontSize: 14.sp, color: Colors.white70),
              ),
              SizedBox(height: 1.6.h),
              LinearProgressIndicator(
                value: r,
                minHeight: 14,
                color: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(10),
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  _button('− 250', ml > 0 ? () => _remove(ml) : null),
                  _button('+ 250', () => _add(250)),
                  _button('+ 500', () => _add(500)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}