class Reminder {
  final String id;
  String petId;
  String petName;
  ReminderType type;
  DateTime time;
  int repeatIntervalHours;
  List<bool> selectedDays;
  String note;
  bool isActive;

  /// 'yyyy-MM-dd' dates on which this task was marked done.
  Set<String> completedDates;

  Reminder({
    required this.id,
    required this.petId,
    required this.petName,
    required this.type,
    required this.time,
    this.repeatIntervalHours = 24,
    List<bool>? selectedDays,
    this.note = '',
    this.isActive = true,
    Set<String>? completedDates,
  })  : selectedDays = selectedDays ?? List.generate(7, (_) => true),
        completedDates = completedDates ?? <String>{};

  bool isScheduledOn(DateTime day) {
    if (!isActive) return false;
    return selectedDays[day.weekday - 1];
  }

  bool isCompletedOn(DateTime day) {
    return completedDates.contains(_dateKey(day));
  }

  void toggleCompletedOn(DateTime day) {
    final key = _dateKey(day);
    if (completedDates.contains(key)) {
      completedDates.remove(key);
    } else {
      completedDates.add(key);
    }
  }

  static String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'petName': petName,
        'type': type.name,
        'time': time.toIso8601String(),
        'repeatIntervalHours': repeatIntervalHours,
        'selectedDays': selectedDays,
        'note': note,
        'isActive': isActive,
        'completedDates': completedDates.toList(),
      };

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
        id: json['id'] ?? '',
        petId: json['petId'] ?? '',
        petName: json['petName'] ?? '',
        type: ReminderType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => ReminderType.other,
        ),
        time: DateTime.tryParse(json['time'] ?? '') ?? DateTime.now(),
        repeatIntervalHours: json['repeatIntervalHours'] ?? 24,
        selectedDays: (json['selectedDays'] as List<dynamic>?)
                ?.map((e) => e as bool)
                .toList() ??
            List.generate(7, (_) => true),
        note: json['note'] ?? '',
        isActive: json['isActive'] ?? true,
        completedDates: (json['completedDates'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toSet() ??
            <String>{},
      );
}

enum ReminderType {
  food,
  water,
  walk,
  medicine,
  vet,
  grooming,
  bath,
  play,
  other;

  String get label {
    switch (this) {
      case ReminderType.food:
        return 'Comida';
      case ReminderType.water:
        return 'Agua';
      case ReminderType.walk:
        return 'Paseo';
      case ReminderType.medicine:
        return 'Medicamento';
      case ReminderType.vet:
        return 'Veterinario';
      case ReminderType.grooming:
        return 'Peluquería';
      case ReminderType.bath:
        return 'Baño';
      case ReminderType.play:
        return 'Jugar';
      case ReminderType.other:
        return 'Otro';
    }
  }

  String get emoji {
    switch (this) {
      case ReminderType.food:
        return '🍖';
      case ReminderType.water:
        return '💧';
      case ReminderType.walk:
        return '🦮';
      case ReminderType.medicine:
        return '💊';
      case ReminderType.vet:
        return '🏥';
      case ReminderType.grooming:
        return '✂️';
      case ReminderType.bath:
        return '🛁';
      case ReminderType.play:
        return '🎾';
      case ReminderType.other:
        return '📌';
    }
  }
}
