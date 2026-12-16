import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/constants.dart';
import 'onboarding_pages.dart';
import 'onboarding_widgets.dart';

/// Два экрана после регистрации: цель и профиль
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int step = 0;
  int goal = -1;
  double activity = 1.55;
  bool male = true;
  bool saving = false;

  // пустые поля: человек вписывает свои цифры сам
  final height = TextEditingController();
  final weight = TextEditingController();
  final age = TextEditingController();

  @override
  void dispose() {
    height.dispose();
    weight.dispose();
    age.dispose();
    super.dispose();
  }

  double? _num(TextEditingController t) =>
      double.tryParse(t.text.trim().replaceAll(',', '.'));

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _finish() async {
    FocusScope.of(context).unfocus();
    final h = _num(height);
    final w = _num(weight);
    final a = _num(age);

    if (h == null || h < 100 || h > 230) {
      _snack('Заполни рост: от 100 до 230 см');
      return;
    }
    if (w == null || w < 30 || w > 250) {
      _snack('Заполни вес: от 30 до 250 кг');
      return;
    }
    if (a == null || a < 10 || a > 100) {
      _snack('Заполни возраст: от 10 до 100 лет');
      return;
    }

    setState(() => saving = true);
    try {
      await weightsCol.add({'weight': w, 'time': Timestamp.now()});
      await profileDoc.set({
        'weight': w,
        'height': h,
        'age': a.round(),
        'male': male,
        'activity': activity,
        'goal': goal,
      });
      // дальше приложение само откроет главный экран
    } catch (e) {
      if (mounted) {
        setState(() => saving = false);
        _snack('Ошибка: $e');
      }
    }
  }

  void _back() {
    if (step == 0) {
      FirebaseAuth.instance.signOut();
    } else {
      setState(() => step--);
    }
  }

  Widget _arrow() {
    return IconButton(
      onPressed: _back,
      padding: EdgeInsets.zero,
      alignment: Alignment.centerLeft,
      icon: const Icon(Icons.arrow_back_rounded, size: 28),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = step == 0
        ? GoalPage(
            key: const ValueKey(0),
            goal: goal,
            onGoal: (v) => setState(() => goal = v),
            onNext: () => setState(() => step = 1),
          )
        : ProfilePage(
            key: const ValueKey(1),
            height: height,
            weight: weight,
            age: age,
            activity: activity,
            male: male,
            saving: saving,
            onActivity: (v) => setState(() => activity = v),
            onMale: (v) => setState(() => male = v),
            onDone: _finish,
          );

    return Scaffold(
      backgroundColor: kBg,
      body: LeafBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: LayoutBuilder(
                builder: (context, box) {
                  final h = math.max(box.maxHeight, 700.0);

                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: SizedBox(
                      height: h - 24,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (step == 0)
                            _arrow()
                          else
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _arrow(),
                                const SizedBox(width: 14),
                                const Expanded(
                                  child: OnbTitle(
                                    'Ваш профиль',
                                    'Заполните данные\nдля персонального плана',
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 14),
                          Expanded(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: page,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
