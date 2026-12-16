import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../models/user_profile.dart';
import 'auth/login_screen.dart';
import 'main_shell.dart';
import 'profile/profile_screen.dart';

/// Если пользователь не вошёл, показываем вход.
/// Если вошёл, но профиля нет, показываем знакомство.
class Root extends StatelessWidget {
  const Root({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final user = snap.data;
        if (user == null) return const LoginScreen();
        return _ProfileGate(key: ValueKey(user.uid));
      },
    );
  }
}

class _ProfileGate extends StatelessWidget {
  const _ProfileGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: profileDoc.snapshots(),
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            body: Center(
              child: Text('Ошибка Firebase:\n${snap.error}', textAlign: TextAlign.center),
            ),
          );
        }
        if (!snap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (!snap.data!.exists) return const ProfileScreen(first: true);

        final profile = UserProfile.fromMap(snap.data!.data() as Map<String, dynamic>);
        return MainShell(profile: profile);
      },
    );
  }
}