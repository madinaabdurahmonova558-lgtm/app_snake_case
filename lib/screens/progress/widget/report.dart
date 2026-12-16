import 'package:app_snake_case/core/constants.dart';
import 'package:app_snake_case/models/user_profile.dart';
import 'package:app_snake_case/screens/home/home_cards.dart';
import 'package:app_snake_case/screens/progress/progress_screen.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Средние значения за неделю и вывод
class Report extends StatelessWidget {
  final List<Day> week;
  final UserProfile profile;
  const Report({super.key, required this.week, required this.profile});

  Widget _ring(String label, double value, double norm, Color color) {
    final r = norm <= 0 ? 0.0 : value / norm;

    return Expanded(
      child: Column(
        children: [
          SizedBox(
            width: 82,
            height: 82,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: r.clamp(0.0, 1.0),
                    strokeWidth: 9,
                    strokeCap: StrokeCap.round,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.14),
                  ),
                ),
                Text(
                  '${(r * 100).round()}%',
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
          ),
          Text(
            '${value.round()} из ${norm.round()}',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double avg(double Function(Day) get) => week.isEmpty
        ? 0
        : week.fold<double>(0, (s, d) => s + get(d)) / week.length;
    final kcal = avg((d) => d.kcal);
    final ratio = profile.target <= 0 ? 0.0 : kcal / profile.target;
    final (String text, Color color) = ratio > 1.1
        ? ('В среднем ты ешь больше нормы', Colors.redAccent)
        : ratio < 0.85
        ? ('В среднем ты ешь меньше нормы', Colors.orange)
        : ('Калории в норме, так держать!', kGreen);

    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: softCard(),
      child: Column(
        children: [
          const CardTitle(Icons.insights_rounded, 'Отчёт за неделю', kGreen),
          SizedBox(height: 2.h),
          if (week.isEmpty)
            Text(
              'Пока мало данных. Записывай еду несколько дней.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
            )
          else ...[
            Row(
              children: [
                _ring('Калории', kcal, profile.target, Colors.orange),
                _ring(
                  'Белки, г',
                  avg((d) => d.p),
                  profile.protein,
                  Colors.redAccent,
                ),
                _ring(
                  'Кальций',
                  avg((d) => d.ca),
                  profile.calcium,
                  Colors.teal,
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Среднее за ${week.length} ${daysWord(week.length)} с записями',
              style: TextStyle(fontSize: 12.sp, color: Colors.grey[500]),
            ),
          ],
        ],
      ),
    );
  }
}
