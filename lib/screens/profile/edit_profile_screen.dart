import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';
import '../../models/user_profile.dart';
import '../../widgets/fade_slide.dart';
import '../../widgets/pill_button.dart';
import 'profile_body.dart';
import 'profile_choices.dart';
import 'profile_norm.dart';
import 'profile_options.dart';

/// Отдельный экран: меняем данные и нажимаем "Обновить"
class EditProfileScreen extends StatefulWidget {
  final UserProfile? initial;
  const EditProfileScreen({super.key, required this.initial});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late double weight = widget.initial?.weight ?? 70;
  late double height = widget.initial?.height ?? 175;
  late int age = widget.initial?.age ?? 25;
  late bool male = widget.initial?.male ?? true;
  late double activity = widget.initial?.activity ?? 1.375;
  late int goal = widget.initial?.goal ?? 0;
  bool saving = false;

  UserProfile preview() =>
      UserProfile(weight, height, age, male, activity, goal);

  bool get dirty {
    final o = widget.initial;
    if (o == null) return true;
    return o.weight != weight ||
        o.height != height ||
        o.age != age ||
        o.male != male ||
        o.activity != activity ||
        o.goal != goal;
  }

  Future<void> save() async {
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final u = preview();
    setState(() => saving = true);
    try {
      await profileDoc.set({
        'weight': u.weight,
        'height': u.height,
        'age': u.age,
        'male': u.male,
        'activity': u.activity,
        'goal': u.goal,
      });
      // записываем вес в историю, если он изменился
      if (widget.initial == null || widget.initial!.weight != u.weight) {
        await weightsCol.add({'weight': u.weight, 'time': Timestamp.now()});
      }
      messenger.showSnackBar(
        const SnackBar(content: Text('Данные обновлены')),
      );
      nav.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Ошибка: $e')));
      if (mounted) setState(() => saving = false);
    }
  }

  Widget _topBar() {
    return Row(
      children: [
        Material(
          color: Colors.white,
          shape: const CircleBorder(),
          elevation: 3,
          shadowColor: Colors.black26,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.of(context).pop(),
            child: const SizedBox(
              width: 46,
              height: 46,
              child: Icon(Icons.arrow_back_rounded),
            ),
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          'Обновить данные',
          style: TextStyle(fontSize: 21.sp, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final blocks = <Widget>[
      BodyCard(
        male: male,
        onMale: (v) => setState(() => male = v),
        weight: weight,
        height: height,
        age: age,
        onWeight: (v) => setState(() => weight = v),
        onHeight: (v) => setState(() => height = v),
        onAge: (v) => setState(() => age = v),
      ),
      GoalCard(value: goal, onChanged: (v) => setState(() => goal = v)),
      ChoiceCard<double>(
        icon: Icons.directions_run_rounded,
        title: 'Активность',
        color: Colors.blue,
        options: activityOptions,
        value: activity,
        onChanged: (v) => setState(() => activity = v),
      ),
      NormCard(user: preview()),
    ];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: EdgeInsets.fromLTRB(5.w, 2.h, 5.w, 3.h),
              children: [
                _topBar(),
                SizedBox(height: 2.h),
                for (int i = 0; i < blocks.length; i++) ...[
                  FadeSlide(index: i, child: blocks[i]),
                  SizedBox(height: 2.h),
                ],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(5.w, 1.h, 5.w, 1.6.h),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: PillButton(
              'Обновить',
              icon: Icons.check_rounded,
              onPressed: dirty ? save : null,
              loading: saving,
            ),
          ),
        ),
      ),
    );
  }
}