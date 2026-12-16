
import 'package:app_snake_case/core/constants.dart';
import 'package:app_snake_case/models/user_profile.dart';
import 'package:app_snake_case/screens/home/home_cards.dart';
import 'package:app_snake_case/screens/home/dialog/numder_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class WeightBox extends StatelessWidget {
  final UserProfile profile;
  const WeightBox({super.key, required this.profile});

  Future<void> _update(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final v = await showDialog<double>(
      context: context,
      builder: (_) => NumberDialog(
        icon: Icons.monitor_weight_rounded,
        color: const Color(0xFF12897A),
        initial: profile.weight,
        step: 0.5,
        title: 'Твой вес сейчас',
        suffix: 'кг',
        min: 20,
        max: 300,
      ),
    );
    if (v == null) return;
    try {
      await weightsCol.add({'weight': v, 'time': Timestamp.now()});
      await profileDoc.update({'weight': v});
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Не удалось сохранить вес: $e')),
      );
    }
  }

  Widget _stat(String label, String value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: EdgeInsets.symmetric(vertical: 1.6.h, horizontal: 1.w),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bmi = profile.bmi;
    final (String title, Color color) = bmi < 18.5
        ? ('Вес ниже нормы', Colors.blue)
        : bmi < 25
        ? ('Вес в норме', kGreen)
        : bmi < 30
        ? ('Вес выше нормы', Colors.orange)
        : ('Вес сильно выше нормы', Colors.redAccent);

    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: softCard(),
      child: Column(
        children: [
          CardTitle(
            Icons.monitor_weight_rounded,
            'Мой вес',
            kGreen,
            trailing: FilledButton.tonal(
              onPressed: () => _update(context),
              child: const Text('Обновить'),
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              _stat('вес, кг', profile.weight.toStringAsFixed(1), kTeal),
              _stat('ИМТ', bmi.toStringAsFixed(1), color),
              _stat(
                'норма, кг',
                '${profile.healthyMin.round()}–${profile.healthyMax.round()}',
                Colors.blueGrey,
              ),
            ],
          ),
          SizedBox(height: 1.6.h),
          Text(
            title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            'ИМТ — это ориентир, а не диагноз',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
