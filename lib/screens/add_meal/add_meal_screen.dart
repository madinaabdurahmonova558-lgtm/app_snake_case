import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../models/meal.dart';
import '../../widgets/fade_slide.dart';
import 'chosen_food.dart';
import 'food_picker.dart';
import 'meal/meal_actions.dart';
import 'meal/meal_form.dart';
import 'meal/meal_when.dart';

class AddMealScreen extends StatefulWidget {
  final Meal? meal;
  const AddMealScreen({super.key, this.meal});

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  final name = TextEditingController();
  final kcal = TextEditingController();
  final p = TextEditingController();
  final c = TextEditingController();
  final f = TextEditingController();
  final ca = TextEditingController();
  final search = TextEditingController();
  String query = '';
  bool saving = false;

  /// Выбранные продукты (можно несколько). Ключ = название.
  final Map<String, ChosenFood> chosen = {};

  late DateTime when;
  late String type;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> foodsStream = foodsCol
      .snapshots();

  String _s(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toString();

  /// Округление до 0.1, чтобы не было 12.300000000000001
  String _r(double v) => _s((v * 10).roundToDouble() / 10);

  double _n(TextEditingController t) =>
      double.tryParse(t.text.replaceAll(',', '.')) ?? 0;

  @override
  void initState() {
    super.initState();
    final m = widget.meal;
    if (m != null) {
      name.text = m.name;
      kcal.text = _s(m.kcal);
      p.text = _s(m.p);
      c.text = _s(m.c);
      f.text = _s(m.f);
      ca.text = _s(m.ca);
      when = m.time;
      type = m.type;
    } else {
      when = DateTime.now();
      type = autoMealType();
    }
  }

  // ---------- выбор нескольких продуктов ----------

  void _toggle(String emoji, String n, num k, num pr, num cb, num ft, num cal) {
    setState(() {
      if (chosen.containsKey(n)) {
        chosen.remove(n);
      } else {
        chosen[n] = ChosenFood(
          emoji,
          n,
          k.toDouble(),
          pr.toDouble(),
          cb.toDouble(),
          ft.toDouble(),
          cal.toDouble(),
        );
      }
      _recalc();
    });
  }

  /// Кнопки + и − у выбранного продукта (на 0 продукт убирается)
  void _changeCount(String n, int delta) {
    final x = chosen[n];
    if (x == null) return;
    setState(() {
      x.count += delta;
      if (x.count <= 0) chosen.remove(n);
      _recalc();
    });
  }

  void _clearChosen() {
    setState(() {
      chosen.clear();
      _recalc();
    });
  }

  /// Считает сумму выбранных продуктов и записывает в поля
  void _recalc() {
    if (chosen.isEmpty) {
      for (final t in [name, kcal, p, c, f, ca]) {
        t.clear();
      }
      return;
    }
    var k = 0.0, pr = 0.0, cb = 0.0, ft = 0.0, cal = 0.0;
    for (final x in chosen.values) {
      k += x.kcal * x.count;
      pr += x.p * x.count;
      cb += x.c * x.count;
      ft += x.f * x.count;
      cal += x.ca * x.count;
    }
    name.text = chosen.values.map((x) => x.label).join(' + ');
    kcal.text = _r(k);
    p.text = _r(pr);
    c.text = _r(cb);
    f.text = _r(ft);
    ca.text = _r(cal);
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> saveFood() async {
    if (name.text.trim().isEmpty || _n(kcal) <= 0) {
      _snack('Введи название и калории');
      return;
    }
    try {
      await foodsCol.add({
        'name': name.text.trim(),
        'kcal': _n(kcal),
        'p': _n(p),
        'c': _n(c),
        'f': _n(f),
        'ca': _n(ca),
      });
      if (mounted) _snack('«${name.text.trim()}» добавлен в мои продукты');
    } catch (e) {
      if (mounted) _snack('Ошибка: $e');
    }
  }

  Future<void> save() async {
    if (name.text.trim().isEmpty || _n(kcal) <= 0) {
      _snack('Введи название и калории');
      return;
    }
    setState(() => saving = true);
    final data = <String, dynamic>{
      'name': name.text.trim(),
      'type': type,
      'kcal': _n(kcal),
      'p': _n(p),
      'c': _n(c),
      'f': _n(f),
      'ca': _n(ca),
      'date': dateKey(when),
      'time': Timestamp.fromDate(when),
    };
    try {
      final old = widget.meal;
      if (old != null) {
        await mealsCol.doc(old.id).update(data);
      } else {
        await mealsCol.add(data);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => saving = false);
        _snack('Ошибка: $e');
      }
    }
  }

  @override
  void dispose() {
    name.dispose();
    kcal.dispose();
    p.dispose();
    c.dispose();
    f.dispose();
    ca.dispose();
    search.dispose();
    super.dispose();
  }

  Widget _topBar(bool editing) {
    return Row(
      children: [
        Material(
          color: Colors.white,
          shape: const CircleBorder(),
          elevation: 3,
          shadowColor: Colors.black26,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.of(context).pop(),
            child: const SizedBox(
              width: 46,
              height: 46,
              child: Icon(Icons.arrow_back_rounded),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Text(
          editing ? 'Изменить запись' : 'Что ты съел?',
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.meal != null;

    final blocks = <Widget>[
      MealTypePicker(type: type, onChanged: (v) => setState(() => type = v)),
      FoodPicker(
        search: search,
        query: query,
        onSearch: (v) => setState(() => query = v),
        foodsStream: foodsStream,
        chosen: chosen.keys.toSet(),
        onToggle: _toggle,
        onRemove: (n) {
          if (chosen.containsKey(n)) _toggle('⭐', n, 0, 0, 0, 0, 0);
        },
      ),
    ];

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE3F7EC), kBg],
            begin: Alignment.topCenter,
            end: Alignment.center,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
                children: [
                  _topBar(editing),
                  const SizedBox(height: 20),
                  for (int i = 0; i < blocks.length; i++) ...[
                    FadeSlide(index: i, child: blocks[i]),
                    const SizedBox(height: 22),
                  ],
                  ChosenSection(
                    items: chosen.values.toList(),
                    onChange: _changeCount,
                    onClear: _clearChosen,
                  ),
                  MealForm(
                    name: name,
                    kcal: kcal,
                    p: p,
                    c: c,
                    f: f,
                    ca: ca,
                    onSaveFood: saveFood,
                  ),
                  const SizedBox(height: 22),
                  MealWhen(
                    when: when,
                    onChanged: (v) => setState(() => when = v),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SaveBar(
        kcal: kcal,
        saving: saving,
        editing: editing,
        onPressed: save,
      ),
    );
  }
}
