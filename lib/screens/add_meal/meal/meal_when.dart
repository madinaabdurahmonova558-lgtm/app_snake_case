import 'package:flutter/material.dart';

import '../../../core/constants.dart';
import 'meal_fields.dart';

/// Когда съел: дата и время
class MealWhen extends StatelessWidget {
  final DateTime when;
  final ValueChanged<DateTime> onChanged;
  const MealWhen({super.key, required this.when, required this.onChanged});

  Future<void> _pickDate(BuildContext context) async {
    final d = await showDatePicker(
      context: context,
      initialDate: when,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (d != null) {
      onChanged(DateTime(d.year, d.month, d.day, when.hour, when.minute));
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(when),
    );
    if (t != null) {
      onChanged(DateTime(when.year, when.month, when.day, t.hour, t.minute));
    }
  }

  Widget _pickTile(IconData icon, String text, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      elevation: 3,
      shadowColor: const Color(0xFF1B4D3E).withValues(alpha: 0.12),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: Row(
            children: [
              Icon(icon, color: kGreen, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(Icons.schedule_rounded, 'Когда ты это съел?'),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              flex: 5,
              child: _pickTile(
                Icons.calendar_month_rounded,
                fmtDate(when),
                () => _pickDate(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: _pickTile(
                Icons.access_time_rounded,
                fmtTime(when),
                () => _pickTime(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}