import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'food_card.dart';
import 'meal/meal_fields.dart';

const _presets = [
  ['🥚', 'Яйцо', 78, 6, 1, 5, 25],
  ['🍌', 'Банан', 105, 1, 27, 0, 6],
  ['🍎', 'Яблоко', 52, 0, 14, 0, 6],
  ['🍞', 'Хлеб (ломтик)', 80, 3, 15, 1, 20],
  ['🍕', 'Пицца (кусок)', 285, 12, 36, 10, 200],
  ['🍛', 'Плов (порция)', 450, 18, 55, 18, 40],
  ['🍜', 'Лагман (порция)', 400, 20, 45, 14, 50],
  ['🥛', 'Молоко (стакан)', 150, 8, 12, 8, 300],
  ['🍶', 'Кефир (стакан)', 100, 7, 9, 4, 240],
];

double _num(Object? v) => (v as num?)?.toDouble() ?? 0;

/// Поиск и быстрый выбор продуктов
class FoodPicker extends StatelessWidget {
  final TextEditingController search;
  final String query;
  final ValueChanged<String> onSearch;
  final Stream<QuerySnapshot<Map<String, dynamic>>> foodsStream;
  final Set<String> chosen;
  final void Function(String, String, num, num, num, num, num) onToggle;
  final ValueChanged<String> onRemove;

  const FoodPicker({
    super.key,
    required this.search,
    required this.query,
    required this.onSearch,
    required this.foodsStream,
    required this.chosen,
    required this.onToggle,
    required this.onRemove,
  });

  Widget _search() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B4D3E).withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: TextField(
        controller: search,
        onChanged: onSearch,
        style: const TextStyle(fontSize: 17),
        decoration: InputDecoration(
          hintText: 'Поиск продукта',
          hintStyle: TextStyle(fontSize: 16, color: Colors.grey[400]),
          prefixIcon: const Icon(Icons.search_rounded, size: 26),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    search.clear();
                    onSearch('');
                  },
                ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(Icons.bolt_rounded, 'Быстрый выбор'),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 52),
          child: Text(
            'Нажми на несколько продуктов, если ел их вместе',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
        ),
        const SizedBox(height: 14),
        _search(),
        const SizedBox(height: 18),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: foodsStream,
          builder: (context, snap) {
            final foods =
                (snap.data?.docs ??
                        <QueryDocumentSnapshot<Map<String, dynamic>>>[])
                    .where(
                      (d) => ('${d.data()['name'] ?? ''}')
                          .toLowerCase()
                          .contains(q),
                    )
                    .toList();
            final shown = _presets
                .where((e) => (e[1] as String).toLowerCase().contains(q))
                .toList();

            return LayoutBuilder(
              builder: (context, box) {
                const gap = 10.0;
                final w = (box.maxWidth - gap * 2) / 3;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (foods.isNotEmpty) ...[
                      const SubTitle('Мои продукты'),
                      Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final d in foods)
                            FoodCard(
                              width: w,
                              emoji: '⭐',
                              name: '${d.data()['name'] ?? ''}',
                              kcal: _num(d.data()['kcal']),
                              selected: chosen.contains(
                                '${d.data()['name'] ?? ''}',
                              ),
                              onTap: () {
                                final m = d.data();
                                onToggle(
                                  '⭐',
                                  '${m['name'] ?? ''}',
                                  _num(m['kcal']),
                                  _num(m['p']),
                                  _num(m['c']),
                                  _num(m['f']),
                                  _num(m['ca']),
                                );
                              },
                              onDelete: () {
                                onRemove('${d.data()['name'] ?? ''}');
                                d.reference.delete();
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                    const SubTitle('Популярные'),
                    if (foods.isEmpty && shown.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Ничего не найдено',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final e in shown)
                          FoodCard(
                            width: w,
                            emoji: e[0] as String,
                            name: e[1] as String,
                            kcal: (e[2] as num).toDouble(),
                            selected: chosen.contains(e[1]),
                            onTap: () => onToggle(
                              e[0] as String,
                              e[1] as String,
                              e[2] as num,
                              e[3] as num,
                              e[4] as num,
                              e[5] as num,
                              e[6] as num,
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }
}
