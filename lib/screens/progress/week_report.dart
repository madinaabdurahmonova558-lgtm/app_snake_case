
import 'package:app_snake_case/core/constants.dart';
import 'package:app_snake_case/models/user_profile.dart';
import 'package:app_snake_case/screens/progress/progress_screen.dart';
import 'package:app_snake_case/screens/progress/report_row.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class WeekReport extends StatelessWidget {
  final List<Day> week;
  final UserProfile profile;
  const WeekReport({super.key, required this.week, required this.profile});

  @override
  Widget build(BuildContext context) {
    double avg(double Function(Day) f) =>
        week.isEmpty ? 0 : week.fold<double>(0, (s, d) => s + f(d)) / week.length;

    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: cardDeco(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.calendar_view_week_rounded, color: kGreen, size: 26.sp),
          SizedBox(width: 2.w),
          Expanded(
            child: Text('Отчёт за неделю',
                style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.w800)),
          ),
        ]),
        SizedBox(height: 2.h),
        if (week.isEmpty)
          Text(
            'Пока мало данных. Записывай еду несколько дней, и здесь появится отчёт.',
            style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
          )
        else ...[
          ReportRow('Калории', avg((d) => d.kcal), profile.target, 'ккал', Colors.orange),
          ReportRow('Белки', avg((d) => d.p), profile.protein, 'г', Colors.redAccent),
          ReportRow('Кальций', avg((d) => d.ca), profile.calcium, 'мг', Colors.teal),
          Text(
            'Средние значения за ${week.length} ${daysWord(week.length)} с записями',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
          ),
        ],
      ]),
    );
  }
}
