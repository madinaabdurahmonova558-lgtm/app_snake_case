import 'package:app_snake_case/core/constants.dart';
import 'package:app_snake_case/screens/onboarding/onboarding_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../models/user_profile.dart';
import '../../widgets/fade_slide.dart';
import 'edit_profile_screen.dart';
import 'profile_account.dart';
import 'profile_header.dart';
import 'profile_norm.dart';
import 'profile_options.dart';
import 'profile_summary.dart';

// activity_tile.dart берёт Opt отсюда
export 'profile_options.dart' show Opt;

/// Профиль: только обзор. Менять данные можно на отдельном экране.
class ProfileScreen extends StatelessWidget {
  final bool first;
  const ProfileScreen({super.key, required this.first});

  /// Маленькое окошко: "Выйти из аккаунта?"
  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(28),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: Colors.redAccent,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Выйти из аккаунта?',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  'Войти снова можно по почте и паролю',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: const Color(0xFFF1F2F6),
                            foregroundColor: Colors.black87,
                            shape: const StadiumBorder(),
                          ),
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text(
                            'Отмена',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                            shape: const StadiumBorder(),
                          ),
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text(
                            'Выйти',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true) await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    if (first) return const OnboardingScreen();

    return Scaffold(
      body: SafeArea(
        child: StreamBuilder(
          stream: profileDoc.snapshots(),
          builder: (context, snap) {
            final d = snap.data;
            final map = (d != null && d.exists) ? d.data() : null;
            final UserProfile? u = map == null
                ? null
                : UserProfile.fromMap(map);

            final goal = goalOptions.firstWhere(
              (o) => o.value == (u?.goal ?? 0),
              orElse: () => goalOptions[1],
            );

            final blocks = <Widget>[
              ProfileHeader(
                goalText: goal.title,
                goalIcon: goal.icon,
                onLogout: () => _confirmLogout(context),
              ),
              SummaryCard(
                user: u,
                onEdit: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EditProfileScreen(initial: u),
                  ),
                ),
              ),
              NormCard(user: u),
              const AccountCard(),
            ];

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(5.w, 2.h, 5.w, 3.h),
                  children: [
                    for (int i = 0; i < blocks.length; i++) ...[
                      FadeSlide(index: i, child: blocks[i]),
                      SizedBox(height: 2.h),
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
