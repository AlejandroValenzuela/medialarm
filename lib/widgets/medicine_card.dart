import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/medicine.dart';

class MedicineCard extends StatefulWidget {
  final Medicine medicine;
  final VoidCallback onDelete;

  const MedicineCard({super.key, required this.medicine, required this.onDelete});

  @override
  MedicineCardState createState() => MedicineCardState();
}

class MedicineCardState extends State<MedicineCard> {
  late DateTime nextDoseTime;

  @override
  void initState() {
    super.initState();
    nextDoseTime = _calculateNextDoseTime(widget.medicine);
    _startTimer();
  }

  void _startTimer() {
    final now = DateTime.now();
    final duration = nextDoseTime.difference(now);
    Future.delayed(duration, _updateNextDoseTime);
  }

  void _updateNextDoseTime() {
    setState(() {
      nextDoseTime = _calculateNextDoseTime(widget.medicine);
      _startTimer();
    });
  }

  DateTime _calculateNextDoseTime(Medicine medicine) {
    DateTime now = DateTime.now();
    DateTime nextDoseTime = medicine.time;

    // Incrementar la hora de la dosis hasta encontrar la próxima hora futura
    while (nextDoseTime.isBefore(now)) {
      nextDoseTime = nextDoseTime.add(Duration(hours: medicine.repeatInterval));
    }

    return nextDoseTime;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF42A5F5), // Fondo celeste
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.medication, color: Colors.white, size: 32), // Icono con color blanco
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.medicine.name,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white), // Texto blanco
                  ),
                  Text(
                    'Próxima toma: ${DateFormat('HH:mm').format(nextDoseTime)}',
                    style: const TextStyle(fontSize: 14, color: Colors.white), // Texto blanco
                  ),
                  Text(
                    'Repetir cada ${widget.medicine.repeatInterval} horas',
                    style: const TextStyle(fontSize: 14, color: Colors.white), // Texto blanco
                  ),
                  if (widget.medicine.note.isNotEmpty)
                    Text(
                      'Nota: ${widget.medicine.note}',
                      style: const TextStyle(fontSize: 14, color: Colors.white), // Texto blanco
                    ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.white), // Cambiar el color del ícono de eliminación a blanco
              onPressed: widget.onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
