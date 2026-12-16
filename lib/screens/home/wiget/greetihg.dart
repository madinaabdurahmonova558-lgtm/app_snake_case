
import 'package:app_snake_case/core/constants.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Приветствие с именем и датой
class Greeting extends StatelessWidget {
 const Greeting({super.key});

  @override
  Widget build(BuildContext context) {
    final name = (FirebaseAuth.instance.currentUser?.displayName ?? '').trim();
    final letter = name.isEmpty
        ? 'Я'
        : String.fromCharCode(name.runes.first).toUpperCase();

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fmtDate(DateTime.now()),
                style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
              ),
              const SizedBox(height: 2),
              Text(
                name.isEmpty ? 'Привет!' : 'Привет, $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
        CircleAvatar(
          radius: 26,
          backgroundColor: kGreen.withValues(alpha: 0.18),
          child: Text(
            letter,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: kGreen,
            ),
          ),
        ),
      ],
    );
  }
}
