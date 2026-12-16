import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../widgets/meal_tile.dart' show foodIcon;

/// Карточка продукта: значок, название, калории
class FoodCard extends StatelessWidget {
  final double width;
  final String emoji, name;
  final double kcal;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  const FoodCard({
    super.key,
    required this.width,
    required this.emoji,
    required this.name,
    required this.kcal,
    required this.selected,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final custom = emoji == '⭐';
    final icon = custom ? Icons.star_rounded : foodIcon(name);
    final tone = custom ? Colors.amber.shade700 : kGreen;

    return SizedBox(
      width: width,
      child: Stack(
        children: [
          GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
              decoration: BoxDecoration(
                color: selected ? kGreen.withValues(alpha: 0.10) : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: selected ? kGreen : Colors.transparent,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1B4D3E).withValues(alpha: 0.07),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: selected ? kGreen : tone.withValues(alpha: 0.13),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 26,
                      color: selected ? Colors.white : tone,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 36,
                    child: Center(
                      child: Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${kcal.round()} ккал',
                    style: TextStyle(fontSize: 12.5, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),
          if (selected)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: kGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          if (onDelete != null && !selected)
            Positioned(
              top: 2,
              right: 2,
              child: InkResponse(
                onTap: onDelete,
                radius: 18,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    Icons.close_rounded,
                    size: 17,
                    color: Colors.grey[400],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}