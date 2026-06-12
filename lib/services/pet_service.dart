import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/pet.dart';
import '../models/reminder.dart';
import 'notification_service.dart';

class PetService extends ChangeNotifier {
  List<Pet> _pets = [];
  List<Reminder> _reminders = [];
  int _streak = 0;
  String _lastStreakDate = '';
  final NotificationService _notifService = NotificationService();

  List<Pet> get pets => _pets;
  List<Reminder> get reminders => _reminders;
  int get streak => _streak;

  PetService() {
    _load();
  }

  // ============ PETS ============

  void addPet(Pet pet) {
    _pets.add(pet);
    _save();
    notifyListeners();
  }

  void updatePet(String id, Pet updated) {
    final idx = _pets.indexWhere((p) => p.id == id);
    if (idx != -1) {
      _pets[idx] = updated;
      for (var r in _reminders) {
        if (r.petId == id) r.petName = updated.name;
      }
      rescheduleAll();
      _save();
      notifyListeners();
    }
  }

  void removePet(String id) {
    _pets.removeWhere((p) => p.id == id);
    _reminders.removeWhere((r) => r.petId == id);
    rescheduleAll();
    _save();
    notifyListeners();
  }

  Pet? getPetById(String id) {
    try {
      return _pets.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // ============ REMINDERS ============

  List<Reminder> getRemindersForPet(String petId) =>
      _reminders.where((r) => r.petId == petId).toList();

  /// Tasks scheduled for a given day (optionally filtered by pet).
  List<Reminder> tasksForDay(DateTime day, {String? petId}) {
    return _reminders.where((r) {
      if (petId != null && r.petId != petId) return false;
      return r.isScheduledOn(day);
    }).toList()
      ..sort((a, b) {
        final ta = a.time.hour * 60 + a.time.minute;
        final tb = b.time.hour * 60 + b.time.minute;
        return ta.compareTo(tb);
      });
  }

  List<Reminder> get todayTasks => tasksForDay(DateTime.now());

  int get todayCompletedCount =>
      todayTasks.where((r) => r.isCompletedOn(DateTime.now())).length;

  void addReminder(Reminder reminder) {
    _reminders.add(reminder);
    _scheduleNotifications(reminder);
    _save();
    notifyListeners();
  }

  void updateReminder(String id, Reminder updated) {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx != -1) {
      _cancelNotifications(_reminders[idx]);
      // keep completion history
      updated.completedDates = _reminders[idx].completedDates;
      _reminders[idx] = updated;
      if (updated.isActive) _scheduleNotifications(updated);
      _save();
      notifyListeners();
    }
  }

  void toggleReminder(String id) {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx != -1) {
      _reminders[idx].isActive = !_reminders[idx].isActive;
      if (_reminders[idx].isActive) {
        _scheduleNotifications(_reminders[idx]);
      } else {
        _cancelNotifications(_reminders[idx]);
      }
      _save();
      notifyListeners();
    }
  }

  void removeReminder(String id) {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx != -1) {
      _cancelNotifications(_reminders[idx]);
      _reminders.removeAt(idx);
      _save();
      notifyListeners();
    }
  }

  // ============ COMPLETION + STREAK 🔥 ============

  void toggleTaskDone(String reminderId) {
    final idx = _reminders.indexWhere((r) => r.id == reminderId);
    if (idx == -1) return;

    final today = DateTime.now();
    _reminders[idx].toggleCompletedOn(today);

    if (_reminders[idx].isCompletedOn(today)) {
      _updateStreak();
    }

    _save();
    notifyListeners();
  }

  void _updateStreak() {
    final today = _dateKey(DateTime.now());
    final yesterday =
        _dateKey(DateTime.now().subtract(const Duration(days: 1)));

    if (_lastStreakDate == today) return; // already counted today

    if (_lastStreakDate == yesterday) {
      _streak++;
    } else {
      _streak = 1;
    }
    _lastStreakDate = today;
  }

  /// If user skipped a full day, streak resets visually.
  void checkStreakValidity() {
    if (_lastStreakDate.isEmpty) return;
    final today = _dateKey(DateTime.now());
    final yesterday =
        _dateKey(DateTime.now().subtract(const Duration(days: 1)));
    if (_lastStreakDate != today && _lastStreakDate != yesterday) {
      _streak = 0;
      _save();
      notifyListeners();
    }
  }

  static String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // ============ NOTIFICATIONS ============

  PetType _petTypeFor(Reminder r) =>
      getPetById(r.petId)?.type ?? PetType.other;

  /// Stable id base per reminder + day-slot to allow precise cancellation.
  int _notifBaseId(Reminder r) => r.id.hashCode & 0x7FFFFFF;

  void _scheduleNotifications(Reminder reminder) {
    if (!reminder.isActive) return;

    final petType = _petTypeFor(reminder);
    final now = DateTime.now();

    // Anchor at today's configured hour
    DateTime next = DateTime(
        now.year, now.month, now.day, reminder.time.hour, reminder.time.minute);
    while (next.isBefore(now)) {
      next = next.add(Duration(hours: reminder.repeatIntervalHours));
    }

    final endDate = now.add(const Duration(days: 7));
    int offset = 0;

    while (next.isBefore(endDate) && offset < 64) {
      if (reminder.selectedDays[next.weekday - 1]) {
        _notifService.scheduleReminder(
          id: _notifBaseId(reminder) + offset,
          petName: reminder.petName,
          reminderLabel: reminder.type.label,
          emoji: reminder.type.emoji,
          petType: petType,
          scheduledTime: next,
        );
      }
      offset++;
      next = next.add(Duration(hours: reminder.repeatIntervalHours));
    }
  }

  void _cancelNotifications(Reminder reminder) {
    final base = _notifBaseId(reminder);
    for (var i = 0; i < 64; i++) {
      _notifService.cancelReminder(base + i);
    }
  }

  void rescheduleAll() {
    _notifService.cancelAll();
    for (var r in _reminders) {
      if (r.isActive) _scheduleNotifications(r);
    }
  }

  // ============ PERSISTENCE ============

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'pets', _pets.map((p) => jsonEncode(p.toJson())).toList());
    await prefs.setStringList(
        'reminders', _reminders.map((r) => jsonEncode(r.toJson())).toList());
    await prefs.setInt('streak', _streak);
    await prefs.setString('lastStreakDate', _lastStreakDate);
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();

    final petList = prefs.getStringList('pets');
    if (petList != null) {
      _pets = petList.map((s) => Pet.fromJson(jsonDecode(s))).toList();
    }

    final reminderList = prefs.getStringList('reminders');
    if (reminderList != null) {
      _reminders =
          reminderList.map((s) => Reminder.fromJson(jsonDecode(s))).toList();
    }

    _streak = prefs.getInt('streak') ?? 0;
    _lastStreakDate = prefs.getString('lastStreakDate') ?? '';

    checkStreakValidity();
    notifyListeners();
    rescheduleAll();
  }
}
