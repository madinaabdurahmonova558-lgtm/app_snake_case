import 'package:app_snake_case/screens/bottom/bottom_bar.dart';
import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import 'history/history_screen.dart';
import 'home/home_screen.dart';
import 'profile/profile_screen.dart';
import 'progress/progress_screen.dart';

class MainShell extends StatefulWidget {
  final UserProfile profile;
  const MainShell({super.key, required this.profile});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(profile: widget.profile),
      HistoryScreen(profile: widget.profile),
      ProgressScreen(profile: widget.profile),
      const ProfileScreen(first: false),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: KeyedSubtree(key: ValueKey(index), child: pages[index]),
      ),
      bottomNavigationBar: BottomBar(
        index: index,
        onSelect: (i) => setState(() => index = i),
      ),
    );
  }
}