class Medicine {
  String name;
  DateTime time;
  int repeatInterval;
  int reminderTime; // ✅ Restauramos este campo
  int durationDays;
  List<bool> selectedDays;
  String note;

  Medicine({
    required this.name,
    required this.time,
    required this.repeatInterval,
    required this.reminderTime, // ✅ Restaurado
    required this.durationDays,
    required this.selectedDays,
    required this.note,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'time': time.toIso8601String(),
      'repeatInterval': repeatInterval,
      'reminderTime': reminderTime, // ✅ Restaurado en la conversión a JSON
      'durationDays': durationDays,
      'selectedDays': selectedDays,
      'note': note,
    };
  }

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      name: json['name'] ?? '',
      time: DateTime.tryParse(json['time'] ?? '') ?? DateTime.now(),
      repeatInterval: json['repeatInterval'] ?? 8,
      reminderTime: json['reminderTime'] ?? 10, // ✅ Restaurado y con valor por defecto
      durationDays: json['durationDays'] ?? 0,
      selectedDays: (json['selectedDays'] as List<dynamic>?)?.map((e) => e as bool).toList() ?? List.generate(7, (_) => false),
      note: json['note'] ?? '',
    );
  }
}
