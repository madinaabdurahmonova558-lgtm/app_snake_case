import 'package:cloud_firestore/cloud_firestore.dart';

class Meal {
  final String id, name, type;
  final double kcal, p, c, f, ca;
  final DateTime time;

  Meal(this.id, this.name, this.type, this.kcal, this.p, this.c, this.f, this.ca, this.time);

  factory Meal.fromDoc(QueryDocumentSnapshot d) {
    final m = d.data() as Map<String, dynamic>;
    return Meal(
      d.id,
      m['name'] ?? '',
      m['type'] ?? 'Перекус',
      (m['kcal'] ?? 0).toDouble(),
      (m['p'] ?? 0).toDouble(),
      (m['c'] ?? 0).toDouble(),
      (m['f'] ?? 0).toDouble(),
      (m['ca'] ?? 0).toDouble(),
      (m['time'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}