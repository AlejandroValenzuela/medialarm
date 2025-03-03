import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medicine.dart';
import '../services/notification_service.dart';
import 'dart:convert';

class MedicineService extends ChangeNotifier {
  List<Medicine> _medicines = [];
  final NotificationService _notificationService = NotificationService();

  List<Medicine> get medicines => _medicines;

  MedicineService() {
    loadMedicines();
  }

  void addMedicine(Medicine medicine) {
    _medicines.add(medicine);
    saveMedicines();
    notifyListeners();
    _scheduleNotification(medicine);
    // log("💊 Medicamento guardado y notificación programada: ${medicine.name} a las ${medicine.time}");
  }

  void updateMedicine(int index, Medicine updatedMedicine) {
    final oldMedicine = _medicines[index];
    _medicines[index] = updatedMedicine;
    saveMedicines();
    notifyListeners();

    _notificationService.cancelNotification(oldMedicine.hashCode);
    _scheduleNotification(updatedMedicine);

    // log("✏️ Medicamento actualizado y notificación reprogramada.");
  }

  void removeMedicine(int index) {
    final medicine = _medicines[index];
    _medicines.removeAt(index);
    saveMedicines();
    notifyListeners();

    _notificationService.cancelNotification(medicine.hashCode);
    // log("🗑️ Medicamento eliminado y notificación cancelada.");
  }

  Future<void> saveMedicines() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> medicineJsonList =
        _medicines.map((medicine) => jsonEncode(medicine.toJson())).toList();
    await prefs.setStringList('medicines', medicineJsonList);
    // log("💾 Medicamentos guardados en SharedPreferences");
  }

  Future<void> loadMedicines() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? medicineJsonList = prefs.getStringList('medicines');

    if (medicineJsonList != null) {
      _medicines = medicineJsonList
          .map((jsonString) => Medicine.fromJson(jsonDecode(jsonString)))
          .toList();
      notifyListeners();

      // log("📂 Medicamentos cargados desde SharedPreferences");

      for (var medicine in _medicines) {
        _scheduleNotification(medicine);
      }
    }
  }

  void _scheduleNotification(Medicine medicine) {
    // Define las horas de notificación basadas en el calendario
    List<DateTime> scheduledTimes = [medicine.time]; // Añade más horas si es necesario

    _notificationService.scheduleNotifications(
      medicine.hashCode,
      medicine.name,
      scheduledTimes,
    );
  }
}
