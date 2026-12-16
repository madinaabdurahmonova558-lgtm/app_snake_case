import 'package:app_snake_case/screens/home/box/tips_box.dart';
import 'package:app_snake_case/screens/home/box/water_box.dart';
import 'package:app_snake_case/screens/home/box/weight_box.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/advice.dart';
import '../../core/constants.dart';
import '../../models/meal.dart';
import '../../models/user_profile.dart';
import '../../widgets/fade_slide.dart';
import 'home_cards.dart';
import 'home_hero.dart';

class HomeScreen extends StatelessWidget {
  final UserProfile profile;
  const HomeScreen({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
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
          stream: mealsCol.where('date', isEqualTo: todayKey()).snapshots(),
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(
                child: Text(
                  'Ошибка: ${snap.error}',
                  textAlign: TextAlign.center,
                ),
              );
            }
            final meals =
                (snap.data?.docs ?? []).map((d) => Meal.fromDoc(d)).toList();
            double sum(double Function(Meal) get) =>
                meals.fold<double>(0, (s, m) => s + get(m));
            final kcal = sum((m) => m.kcal);
            final p = sum((m) => m.p);
            final c = sum((m) => m.c);
            final f = sum((m) => m.f);
            final ca = sum((m) => m.ca);

            final advice = buildAdvice(
              profile,
              kcal: kcal,
              p: p,
              c: c,
              f: f,
              ca: ca,
              mealsCount: meals.length,
            );

            final blocks = <Widget>[
              const _Greeting(),
              HomeHero(eaten: kcal, target: profile.target),
              NutrientGrid([
                Nutrient(Icons.egg_alt_rounded, 'Белки', p, profile.protein,
                    'г', Colors.redAccent),
                Nutrient(Icons.bakery_dining_rounded, 'Углеводы', c,
                    profile.carbs, 'г', Colors.orange),
                Nutrient(Icons.opacity_rounded, 'Жиры', f, profile.fat, 'г',
                    Colors.blue),
                Nutrient(Icons.local_drink_rounded, 'Кальций', ca,
                    profile.calcium, 'мг', Colors.teal),
              ]),
              WaterBox(profile: profile),
              WeightBox(profile: profile),
              TipsBox(items: advice),
            ];

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                  children: [
                    for (int i = 0; i < blocks.length; i++) ...[
                      FadeSlide(index: i, child: blocks[i]),
                      const SizedBox(height: 16),
                    ],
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

/// Приветствие с именем и датой
class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    var name = (user?.displayName ?? '').trim();
    if (name.isEmpty) {
      final mail = user?.email ?? '';
      if (mail.contains('@')) name = mail.split('@').first;
    }
    final letter = name.isEmpty
        ? 'Я'
        : String.fromCharCode(name.runes.first).toUpperCase();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fmtDate(DateTime.now()),
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                const SizedBox(height: 2),
                Text(
                  name.isEmpty ? 'Привет!' : 'Привет, $name',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: kGreen.withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              letter,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w900,
                color: kGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}