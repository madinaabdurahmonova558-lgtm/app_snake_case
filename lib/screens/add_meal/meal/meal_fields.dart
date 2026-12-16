import 'package:flutter/material.dart';

import '../../../core/constants.dart';

/// Заголовок раздела с цветным значком
class SectionTitle extends StatelessWidget {
  final IconData icon;
  final String text;
  const SectionTitle(this.icon, this.text, {super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: kGreen.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: kGreen, size: 22),
      ),
      const SizedBox(width: 12),
      Text(
        text,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
      ),
    ],
  );
}

/// Подзаголовок
class SubTitle extends StatelessWidget {
  final String text;
  const SubTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10, left: 2),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: Colors.grey[700],
      ),
    ),
  );
}

/// Поле ввода с подписью
class MealField extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final IconData? icon;
  final String? hint, suffix;
  final bool text;
  const MealField({
    super.key,
    required this.label,
    required this.ctrl,
    this.icon,
    this.hint,
    this.suffix,
    this.text = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Colors.grey[700],
              ),
            ),
          ),
          TextField(
            controller: ctrl,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            textCapitalization: text
                ? TextCapitalization.sentences
                : TextCapitalization.none,
            keyboardType: text
                ? TextInputType.text
                : const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(fontSize: 16, color: Colors.grey[400]),
              prefixIcon: icon == null
                  ? null
                  : Icon(icon, size: 24, color: kGreen),
              suffixText: suffix,
              suffixStyle: TextStyle(fontSize: 14, color: Colors.grey[600]),
              filled: true,
              fillColor: kBg,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: kGreen, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}