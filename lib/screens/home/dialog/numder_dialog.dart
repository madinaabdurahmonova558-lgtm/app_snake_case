
import 'package:app_snake_case/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Окно ввода числа (вода и вес)
class NumberDialog extends StatefulWidget {
  final IconData icon;
  final Color color;
  final String title, suffix;
  final double min, max, step;
  final double? initial;
  final List<int> quick;
 const NumberDialog({
  super.key,
  required this.icon,
  required this.color,
  required this.title,
  required this.suffix,
  required this.min,
  required this.max,
  required this.step,
  this.initial,
  this.quick = const [],
});

  @override
  State<NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<NumberDialog> {
  late final ctrl = TextEditingController(
    text: widget.initial == null ? '' : _format(widget.initial!),
  );

  String _format(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

  double get _typed => double.tryParse(ctrl.text.replaceAll(',', '.')) ?? 0;

  double? get value =>
      _typed >= widget.min && _typed <= widget.max ? _typed : null;

  void _set(double v) {
    final text = _format(v.clamp(0, widget.max).toDouble());
    setState(() {
      ctrl.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    });
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  Widget _round(IconData icon, VoidCallback onTap) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 28),
      style: IconButton.styleFrom(
        backgroundColor: widget.color.withValues(alpha: 0.12),
        foregroundColor: widget.color,
        fixedSize: const Size(52, 52),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;

    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(36)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [color.withValues(alpha: 0.65), color],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.4),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(widget.icon, color: Colors.white, size: 44),
              ),
              const SizedBox(height: 16),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _round(
                    Icons.remove_rounded,
                    () => _set(_typed - widget.step),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      onChanged: (_) => setState(() {}),
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: color,
                      ),
                      decoration: InputDecoration(
                        hintText: '0',
                        filled: true,
                        fillColor: kBg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _round(Icons.add_rounded, () => _set(_typed + widget.step)),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                widget.suffix,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              if (widget.quick.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final n in widget.quick)
                      ActionChip(
                        label: Text('$n'),
                        labelStyle: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                        backgroundColor: color.withValues(alpha: 0.10),
                        side: BorderSide.none,
                        shape: const StadiumBorder(),
                        onPressed: () => _set(n.toDouble()),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: value == null
                      ? null
                      : () => Navigator.pop(context, value),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text(
                    'Сохранить',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Отмена',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}