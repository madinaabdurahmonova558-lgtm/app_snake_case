import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../core/constants.dart';
import '../../../models/user_profile.dart';

class WeightCard extends StatelessWidget {
  final UserProfile profile;
  const WeightCard({super.key, required this.profile});

  Future<void> _update(BuildContext context) async {
    final ctrl = TextEditingController(text: profile.weight.toStringAsFixed(1));
    final v = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Твой вес сейчас'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: TextStyle(fontSize: 18.sp),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(suffixText: 'кг'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, double.tryParse(ctrl.text.replaceAll(',', '.'))),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    if (v == null || v < 20 || v > 300) return;
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await weightsCol.add({'weight': v, 'time': Timestamp.now()});
      await profileDoc.update({'weight': v});
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Не удалось сохранить вес: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = profile;
    final bmi = u.bmi;

    Color color;
    String title, text;
    if (bmi < 18.5) {
      color = Colors.blue;
      title = 'Вес ниже нормы';
      text = 'Тебе нужно набрать около ${(u.healthyMin - u.weight).toStringAsFixed(1)} кг. '
          'Ешь чуть больше и выбирай полезную еду.'
          '${u.goal == 1 ? '' : ' Выбери цель «Набрать» в профиле.'}';
    } else if (bmi < 25) {
      color = kGreen;
      title = 'Вес в норме';
      text = 'Так держать! Следи, чтобы вес не менялся резко.';
    } else if (bmi < 30) {
      color = Colors.orange;
      title = 'Лишний вес';
      text = 'Тебе нужно немного сбросить: около ${(u.weight - u.healthyMax).toStringAsFixed(1)} кг. '
          'Меньше сладкого, больше движения.'
          '${u.goal == -1 ? '' : ' Выбери цель «Похудеть» в профиле.'}';
    } else {
      color = Colors.redAccent;
      title = 'Большой лишний вес';
      text = 'Нужно сбросить около ${(u.weight - u.healthyMax).toStringAsFixed(1)} кг. '
          'Лучше обсудить план питания с врачом.';
    }

    return StreamBuilder<QuerySnapshot>(
      stream: weightsCol.orderBy('time', descending: true).limit(2).snapshots(),
      builder: (context, snap) {
        String trend = 'Обнови вес через неделю, и я покажу, как он меняется.';
        Color trendColor = Colors.grey.shade600;
        IconData trendIcon = Icons.info_outline_rounded;

        final docs = snap.data?.docs ?? [];
        if (docs.length >= 2) {
          final a = docs[0].data() as Map<String, dynamic>;
          final b = docs[1].data() as Map<String, dynamic>;
          final diff = (a['weight'] as num).toDouble() - (b['weight'] as num).toDouble();
          final prev = (b['time'] as Timestamp?)?.toDate();
          final since = prev == null ? '' : ' с ${fmtDateShort(prev)}';
          final x = diff.abs().toStringAsFixed(1);

          if (diff >= 0.5) {
            trendIcon = Icons.trending_up_rounded;
            if (bmi >= 25) {
              trend = 'Вес вырос на $x кг$since. Нужно чуть сбросить!';
              trendColor = Colors.redAccent;
            } else if (bmi < 18.5) {
              trend = 'Вес вырос на $x кг$since. Это хорошо, ты набираешь!';
              trendColor = kGreen;
            } else {
              trend = 'Вес вырос на $x кг$since. Следи за калориями.';
              trendColor = Colors.orange;
            }
          } else if (diff <= -0.5) {
            trendIcon = Icons.trending_down_rounded;
            if (bmi >= 25) {
              trend = 'Ты сбросил $x кг$since. Молодец!';
              trendColor = kGreen;
            } else if (bmi < 18.5) {
              trend = 'Вес снизился на $x кг$since. Нужно есть чуть больше.';
              trendColor = Colors.orange;
            } else {
              trend = 'Вес снизился на $x кг$since.';
              trendColor = Colors.blueGrey;
            }
          } else {
            trendIcon = Icons.trending_flat_rounded;
            trend = 'Вес почти не изменился$since.';
            trendColor = Colors.blueGrey;
          }
        }

        return Container(
          padding: EdgeInsets.all(5.w),
          decoration: cardDeco(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.monitor_weight_rounded, color: kGreen, size: 26.sp),
              SizedBox(width: 2.w),
              Expanded(
                child: Text('Мой вес',
                    style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.w800)),
              ),
              TextButton.icon(
                onPressed: () => _update(context),
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: Text('Обновить', style: TextStyle(fontSize: 14.sp)),
              ),
            ]),
            SizedBox(height: 1.5.h),
            Row(children: [
              _stat('Вес', '${u.weight.toStringAsFixed(1)} кг'),
              _stat('ИМТ', bmi.toStringAsFixed(1)),
              _stat('Норма, кг', '${u.healthyMin.round()}–${u.healthyMax.round()}'),
            ]),
            SizedBox(height: 2.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 18.sp, fontWeight: FontWeight.w800, color: color)),
                SizedBox(height: 0.6.h),
                Text(text, style: TextStyle(fontSize: 14.sp, color: Colors.black87)),
              ]),
            ),
            SizedBox(height: 1.8.h),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(trendIcon, color: trendColor, size: 22.sp),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(trend,
                    style: TextStyle(
                        fontSize: 14.sp, fontWeight: FontWeight.w600, color: trendColor)),
              ),
            ]),
            SizedBox(height: 1.5.h),
            Text(
              'ИМТ — это ориентир, а не диагноз. Если сомневаешься, спроси врача.',
              style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
            ),
          ]),
        );
      },
    );
  }

  Widget _stat(String label, String value) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 13.sp, color: Colors.grey[600])),
          SizedBox(height: 0.4.h),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800)),
        ]),
      );
}