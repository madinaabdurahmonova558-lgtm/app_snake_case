import 'package:flutter/material.dart';

import 'meal_fields.dart';

/// Название, калории, белки, углеводы, жиры и кальций
class MealForm extends StatelessWidget {
  final TextEditingController name, kcal, p, c, f, ca;
  final VoidCallback onSaveFood;
  const MealForm({
    super.key,
    required this.name,
    required this.kcal,
    required this.p,
    required this.c,
    required this.f,
    required this.ca,
    required this.onSaveFood,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B4D3E).withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(Icons.edit_note_rounded, 'Данные о еде'),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 52, bottom: 14),
            child: Text(
              'Заполняется само, когда выбираешь продукты',
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
          ),
          MealField(
            label: 'Название',
            ctrl: name,
            icon: Icons.fastfood_rounded,
            hint: 'Например: Яйцо',
            text: true,
          ),
          MealField(
            label: 'Калории',
            ctrl: kcal,
            icon: Icons.local_fire_department_rounded,
            hint: '0',
            suffix: 'ккал',
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: MealField(
                  label: 'Белки',
                  ctrl: p,
                  hint: '0',
                  suffix: 'г',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MealField(
                  label: 'Углеводы',
                  ctrl: c,
                  hint: '0',
                  suffix: 'г',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MealField(
                  label: 'Жиры',
                  ctrl: f,
                  hint: '0',
                  suffix: 'г',
                ),
              ),
            ],
          ),
          MealField(
            label: 'Кальций',
            ctrl: ca,
            icon: Icons.local_drink_rounded,
            hint: '0',
            suffix: 'мг',
          ),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: TextButton.icon(
              onPressed: onSaveFood,
              style: TextButton.styleFrom(
                backgroundColor: Colors.amber.withValues(alpha: 0.16),
                foregroundColor: Colors.amber.shade900,
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.star_rounded),
              label: const Text(
                'Сохранить в мои продукты',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}