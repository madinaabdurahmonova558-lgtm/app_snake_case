class UserProfile {
  final double weight, height;
  final int age;
  final bool male;
  final double activity;
  final int goal; // -1 похудеть, 0 держать, 1 набрать

  UserProfile(
    this.weight,
    this.height,
    this.age,
    this.male,
    this.activity,
    this.goal,
  );

  factory UserProfile.fromMap(Map<String, dynamic> m) => UserProfile(
    (m['weight'] as num).toDouble(),
    (m['height'] as num).toDouble(),
    (m['age'] as num).toInt(),
    m['male'] as bool,
    (m['activity'] as num).toDouble(),
    (m['goal'] as num).toInt(),
  );

  /// Норма калорий в день
  double get target {
    final bmr = 10 * weight + 6.25 * height - 5 * age + (male ? 5 : -161);
    return bmr * activity + goal * 400;
  }

  double get protein => weight * 1.6;
  double get fat => target * 0.25 / 9;
  double get carbs => (target - protein * 4 - fat * 9) / 4;

  /// Норма кальция, мг в день
  double get calcium => age > 50 ? 1200 : 1000;

  /// Норма воды, мл в день (около 30 мл на 1 кг веса)
  double get water => weight * 30;

  double get _m => height / 100;

  /// Индекс массы тела
  double get bmi => _m <= 0 ? 0 : weight / (_m * _m);

  /// Границы нормального веса (ИМТ 18.5 и 24.9)
  double get healthyMin => 18.5 * _m * _m;
  double get healthyMax => 24.9 * _m * _m;
}
