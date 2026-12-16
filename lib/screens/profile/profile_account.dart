import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../core/constants.dart';
import '../home/home_styles.dart';

/// Строка: цветной значок, подпись и значение
class InfoRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label, value;
  final Widget? trailing;
  const InfoRow({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 1.6.h),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          trailing ?? const SizedBox.shrink(),
        ],
      ),
    );
  }
}

/// Аккаунт: почта, пароль и сколько дней с нами
class AccountCard extends StatelessWidget {
  const AccountCard({super.key});

  Future<void> _changePassword(BuildContext context, String email) async {
    final messenger = ScaffoldMessenger.of(context);
    if (email.isEmpty) return;
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      messenger.showSnackBar(
        SnackBar(content: Text('Письмо для смены пароля отправлено на $email')),
      );
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Не получилось отправить письмо')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? '';
    final created = user?.metadata.creationTime;
    final days = created == null
        ? null
        : DateTime.now().difference(created).inDays + 1;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(5.w),
      decoration: softCard(),
      child: Column(
        children: [
          const CardTitle(Icons.shield_rounded, 'Аккаунт', Colors.indigo),
          InfoRow(
            icon: Icons.mail_rounded,
            color: Colors.blue,
            label: 'Эл. почта',
            value: email.isEmpty ? 'не указана' : email,
          ),
          InfoRow(
            icon: Icons.lock_rounded,
            color: Colors.deepPurple,
            label: 'Пароль',
            value: '••••••••',
            trailing: GestureDetector(
              onTap: () => _changePassword(context, email),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: kGreen.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  'Сменить',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: kGreen,
                  ),
                ),
              ),
            ),
          ),
          if (days != null)
            InfoRow(
              icon: Icons.favorite_rounded,
              color: Colors.pink,
              label: 'С нами',
              value: '$days дн.',
            ),
        ],
      ),
    );
  }
}