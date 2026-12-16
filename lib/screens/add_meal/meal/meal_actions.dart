import 'package:flutter/material.dart';

import '../../../core/constants.dart';
import '../chosen_food.dart';
import '../type_tile.dart';
import 'meal_fields.dart';

/// Завтрак, обед, ужин или перекус
class MealTypePicker extends StatelessWidget {
  final String type;
  final ValueChanged<String> onChanged;
  const MealTypePicker({
    super.key,
    required this.type,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(Icons.restaurant_rounded, 'Приём пищи'),
        const SizedBox(height: 14),
        Row(
          children: [
            for (int i = 0; i < mealTypes.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: TypeTile(
                  label: mealTypes[i],
                  icon: typeIcon(mealTypes[i]),
                  color: typeColor(mealTypes[i]),
                  selected: type == mealTypes[i],
                  onTap: () => onChanged(mealTypes[i]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Панель «Ты выбрал», появляется плавно
class ChosenSection extends StatelessWidget {
  final List<ChosenFood> items;
  final void Function(String name, int delta) onChange;
  final VoidCallback onClear;
  const ChosenSection({
    super.key,
    required this.items,
    required this.onChange,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: items.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: ChosenPanel(
                items: items,
                onChange: onChange,
                onClear: onClear,
              ),
            ),
    );
  }
}

/// Нижняя полоса: итог калорий и кнопка «Сохранить»
class SaveBar extends StatelessWidget {
  final TextEditingController kcal;
  final bool saving, editing;
  final VoidCallback onPressed;
  const SaveBar({
    super.key,
    required this.kcal,
    required this.saving,
    required this.editing,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Row(
                children: [
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: kcal,
                    builder: (_, v, _) {
                      final k =
                          double.tryParse(v.text.replaceAll(',', '.')) ?? 0;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Итого',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${k.round()}',
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                TextSpan(
                                  text: ' ккал',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                        onPressed: saving ? null : onPressed,
                        icon: saving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.check_rounded, size: 26),
                        label: Text(
                          editing ? 'Обновить' : 'Сохранить',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
