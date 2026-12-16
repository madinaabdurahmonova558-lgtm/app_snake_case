import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

final db = FirebaseFirestore.instance;
String get uid {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    throw StateError('Пользователь не авторизован');
  }

  return user.uid;
}

// Все данные хранятся отдельно для каждого пользователя
DocumentReference<Map<String, dynamic>> get userRef =>
    db.collection('users').doc(uid);
CollectionReference<Map<String, dynamic>> get mealsCol =>
    userRef.collection('meals');
CollectionReference<Map<String, dynamic>> get weightsCol =>
    userRef.collection('weights');
CollectionReference<Map<String, dynamic>> get foodsCol =>
    userRef.collection('foods');
CollectionReference<Map<String, dynamic>> get waterCol =>
    userRef.collection('water');
DocumentReference<Map<String, dynamic>> get profileDoc =>
    userRef.collection('settings').doc('profile');

const kGreen = Color(0xFF2ECC71);
const kTeal = Color(0xFF1ABC9C);
const kBg = Color(0xFFF4F7FB);

const mealTypes = ['Завтрак', 'Обед', 'Ужин', 'Перекус'];

const _months = [
  'января',
  'февраля',
  'марта',
  'апреля',
  'мая',
  'июня',
  'июля',
  'августа',
  'сентября',
  'октября',
  'ноября',
  'декабря',
];
const _monthsShort = [
  'янв',
  'фев',
  'мар',
  'апр',
  'мая',
  'июн',
  'июл',
  'авг',
  'сен',
  'окт',
  'ноя',
  'дек',
];
const weekDaysShort = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

/// Ключ дня, например 2026-12-08
String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String todayKey() => dateKey(DateTime.now());

/// 08:30
String fmtTime(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// 8 декабря 2026
String fmtDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// 8 дек 2026
String fmtDateShort(DateTime d) =>
    '${d.day} ${_monthsShort[d.month - 1]} ${d.year}';

/// Сегодня / Вчера / 6 декабря 2026
String dayLabel(DateTime d) {
  final now = DateTime.now();
  if (dateKey(d) == dateKey(now)) return 'Сегодня';
  if (dateKey(d) == dateKey(now.subtract(const Duration(days: 1)))) {
  return 'Вчера';
}
  return fmtDate(d);
}

/// Тип приёма пищи по времени суток
String autoMealType() {
  final h = DateTime.now().hour;
  if (h < 11) return 'Завтрак';
  if (h < 16) return 'Обед';
  if (h < 21) return 'Ужин';
  return 'Перекус';
}

IconData typeIcon(String type) {
  switch (type) {
    case 'Завтрак':
      return Icons.free_breakfast_rounded;
    case 'Обед':
      return Icons.lunch_dining_rounded;
    case 'Ужин':
      return Icons.dinner_dining_rounded;
    default:
      return Icons.cookie_rounded;
  }
}

Color typeColor(String type) {
  switch (type) {
    case 'Завтрак':
      return const Color(0xFFFF9F43);
    case 'Обед':
      return kGreen;
    case 'Ужин':
      return const Color(0xFF6C5CE7);
    default:
      return const Color(0xFFFD79A8);
  }
}

/// Белая карточка с тенью
BoxDecoration cardDeco() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(24),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.06),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ],
);
