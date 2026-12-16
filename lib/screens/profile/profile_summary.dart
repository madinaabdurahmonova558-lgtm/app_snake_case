import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';
import '../../models/user_profile.dart';
import '../home/home_styles.dart';
import 'profile_account.dart';
import 'profile_options.dart';

/// Мои данные кратко и кнопка перехода на экран редактирования
class SummaryCard extends StatelessWidget {
  final UserProfile? user;
  final VoidCallback onEdit;
  const SummaryCard({super.key, required this.user, required this.onEdit});

  String _f(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

  Widget _stat(
    IconData icon,
    Color color,
    String value,
    String unit,
    String label,
  ) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        SizedBox(height: 1.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.black87,
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _strip(UserProfile u) {
    final cols = [
      _stat(Icons.monitor_weight_rounded, kTeal, _f(u.weight), 'кг', 'Вес'),
      _stat(Icons.height_rounded, Colors.blue, _f(u.height), 'см', 'Рост'),
      _stat(Icons.cake_rounded, Colors.pink, '${u.age}', 'лет', 'Возраст'),
    ];

    return Container(
      padding: EdgeInsets.symmetric(vertical: 1.8.h),
      decoration: BoxDecoration(
        color: kBg,
        borderRadius: BorderRadius.circular(26),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (int i = 0; i < cols.length; i++) ...[
              Expanded(child: cols[i]),
              if (i < cols.length - 1)
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: Colors.grey.shade300,
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _editButton() {
    return GestureDetector(
      onTap: onEdit,
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(top: 2.h),
        padding: EdgeInsets.symmetric(vertical: 1.6.h),
        decoration: BoxDecoration(
          color: kGreen.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.edit_rounded, color: kGreen, size: 22),
            const SizedBox(width: 10),
            Text(
              'Обновить данные',
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
                color: kGreen,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: kGreen),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = user;

    Widget body;
    if (u == null) {
      body = Padding(
        padding: EdgeInsets.only(top: 1.6.h),
        child: Text(
          'Данных пока нет. Заполни их, чтобы посчитать норму.',
          style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
        ),
      );
    } else {
      final goal = goalOptions.firstWhere(
        (o) => o.value == u.goal,
        orElse: () => goalOptions[1],
      );
      final act = activityOptions.firstWhere(
        (o) => o.value == u.activity,
        orElse: () => activityOptions[1],
      );

      body = Column(
        children: [
          SizedBox(height: 2.h),
          _strip(u),
          InfoRow(
            icon: u.male ? Icons.male_rounded : Icons.female_rounded,
            color: Colors.cyan,
            label: 'Пол',
            value: u.male ? 'Мужчина' : 'Женщина',
          ),
          InfoRow(
            icon: goal.icon,
            color: Colors.deepOrange,
            label: 'Цель',
            value: goal.title,
          ),
          InfoRow(
            icon: act.icon,
            color: Colors.blue,
            label: 'Активность',
            value: act.title,
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(5.w),
      decoration: softCard(),
      child: Column(
        children: [
          const CardTitle(Icons.badge_rounded, 'Мои данные', kGreen),
          body,
          _editButton(),
        ],
      ),
    );
  }
}