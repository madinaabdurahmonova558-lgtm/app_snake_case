import 'package:app_snake_case/core/constants.dart';
import 'package:flutter/material.dart';

/// Круглая нижняя панель
class BottomBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;

  const BottomBar({super.key, required this.index, required this.onSelect});

  Widget _item(int i, IconData icon, String label) {
    final on = i == index;
    final color = on ? kGreen : Colors.grey.shade600;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: () => onSelect(i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: kGreen.withValues(alpha: on ? 0.15 : 0),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 26, color: color),
            ),
            const SizedBox(height: 1),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: on ? FontWeight.w800 : FontWeight.w500,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom + 8;

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 6, 12, bottom),
      child: SizedBox(
        height: 74,
        child: Material(
          color: Colors.white,
          elevation: 10,
          shadowColor: Colors.black26,
          borderRadius: BorderRadius.circular(37),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _item(0, Icons.restaurant_menu_rounded, 'Сегодня'),
                _item(1, Icons.history_rounded, 'История'),
                _item(2, Icons.insights_rounded, 'Прогресс'),
                _item(3, Icons.person_rounded, 'Профиль'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
