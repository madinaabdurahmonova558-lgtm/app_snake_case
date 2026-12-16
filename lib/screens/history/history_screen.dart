import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/meal.dart';
import '../../models/user_profile.dart';
import '../../widgets/fade_slide.dart';
import '../../widgets/meal_tile.dart';
import 'history_day_card.dart';
import 'history_strip.dart';
import 'history_week.dart';

class HistoryScreen extends StatefulWidget {
  final UserProfile profile;
  const HistoryScreen({super.key, required this.profile});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late String selected = dateKey(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final target = widget.profile.target.toDouble();
    final now = DateTime.now();
    // 30 дней, от новых к старым
    final days = List.generate(
      30,
      (i) => DateTime(now.year, now.month, now.day - i),
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE3F7EC), kBg],
          begin: Alignment.topCenter,
          end: Alignment.center,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: StreamBuilder<QuerySnapshot>(
          stream: mealsCol
              .orderBy('time', descending: true)
              .limit(400)
              .snapshots(),
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(
                child: Text(
                  'Ошибка: ${snap.error}',
                  textAlign: TextAlign.center,
                ),
              );
            }
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final meals = snap.data!.docs.map((d) => Meal.fromDoc(d)).toList();

            final groups = <String, List<Meal>>{};
            for (final m in meals) {
              groups.putIfAbsent(dateKey(m.time), () => []).add(m);
            }
            final byDay = <String, double>{
              for (final e in groups.entries)
                e.key: e.value.fold<double>(0, (s, m) => s + m.kcal),
            };

            final day = days.firstWhere(
              (d) => dateKey(d) == selected,
              orElse: () => days.first,
            );
            // внутри дня по порядку: утро, потом вечер
            final list = (groups[selected] ?? <Meal>[]).reversed.toList();

            final blocks = <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'История',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'Выбери день, чтобы посмотреть, что ты ел',
                      style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              DayStrip(
                days: days,
                selected: selected,
                byDay: byDay,
                target: target,
                onSelect: (k) => setState(() => selected = k),
              ),
              DayCard(
                date: day,
                meals: list,
                profile: widget.profile,
              ),
              if (list.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 4, top: 4),
                  child: Text(
                    'Приёмы пищи · ${list.length}',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
            ];

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
                  children: [
                    for (int i = 0; i < blocks.length; i++) ...[
                      FadeSlide(index: i, child: blocks[i]),
                      const SizedBox(height: 16),
                    ],
                    for (int i = 0; i < list.length; i++)
                      MealTile(meal: list[i], index: i),
                    const SizedBox(height: 16),
                    WeekSummary(byDay: byDay, target: target),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}