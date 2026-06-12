import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import '../services/pet_service.dart';
import '../services/ad_service.dart';
import '../models/pet.dart';
import '../models/reminder.dart';
import '../themes/app_theme.dart';
import 'pet_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  BannerAd? _bannerAd;
  bool _bannerLoaded = false;

  @override
  void initState() {
    super.initState();
    _bannerAd = AdService().createBanner(
      onLoaded: () => setState(() => _bannerLoaded = true),
      onFailed: () => setState(() => _bannerLoaded = false),
    );
    // Re-validate streak each time home opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PetService>().checkStreakValidity();
    });
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text('🐾 ', style: TextStyle(fontSize: 26)),
            Text('Notificame'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded),
            onPressed: () => Navigator.pushNamed(context, '/calendar'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: Consumer<PetService>(
        builder: (context, service, _) {
          if (service.pets.isEmpty) return _buildEmptyState();

          final todayTasks = service.todayTasks;
          final completed = service.todayCompletedCount;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _StreakCard(
                streak: service.streak,
                completed: completed,
                total: todayTasks.length,
              ),
              const SizedBox(height: 20),

              // ===== TODAY'S TASKS =====
              if (todayTasks.isNotEmpty) ...[
                Text(
                  'Hoy · ${DateFormat('EEEE d', 'es').format(DateTime.now())}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ...todayTasks.map((task) {
                  final pet = service.getPetById(task.petId);
                  return _TodayTaskTile(
                    task: task,
                    petEmoji: pet?.emoji ?? '🐾',
                    done: task.isCompletedOn(DateTime.now()),
                    onCheck: () {
                      service.toggleTaskDone(task.id);
                      AdService().trackActionAndShowAd();
                    },
                  );
                }),
                const SizedBox(height: 20),
              ],

              // ===== PETS =====
              const Text('Mis mascotas',
                  style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ...service.pets.map((pet) {
                final reminders = service.getRemindersForPet(pet.id);
                final active = reminders.where((r) => r.isActive).length;
                return _PetCard(
                  pet: pet,
                  totalReminders: reminders.length,
                  activeReminders: active,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => PetDetailScreen(petId: pet.id)),
                    );
                  },
                  onDelete: () => _confirmDelete(context, service, pet),
                );
              }),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/add_pet'),
        child: const Icon(Icons.add, size: 28),
      ),
      bottomNavigationBar: _bannerLoaded && _bannerAd != null
          ? SafeArea(
              child: SizedBox(
                width: _bannerAd!.size.width.toDouble(),
                height: _bannerAd!.size.height.toDouble(),
                child: AdWidget(ad: _bannerAd!),
              ),
            )
          : null,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🐶', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 24),
            const Text(
              '¡Agrega tu primera mascota!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Nunca más olvides su comida, agua o paseo.\nY cuando sea hora... ¡tu celu ladrará! 🐕',
              style: TextStyle(
                fontSize: 15,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/add_pet'),
              icon: const Icon(Icons.add),
              label: const Text('Agregar mascota'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, PetService service, Pet pet) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('¿Eliminar a ${pet.name}?'),
        content:
            const Text('Se eliminarán todos sus recordatorios también.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              service.removePet(pet.id);
              Navigator.pop(ctx);
            },
            child:
                const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// ====== STREAK CARD 🔥 ======
class _StreakCard extends StatelessWidget {
  final int streak;
  final int completed;
  final int total;

  const _StreakCard(
      {required this.streak, required this.completed, required this.total});

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;
    final allDone = total > 0 && completed == total;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, Color(0xFF8B7FFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // Flame + streak number
          Column(
            children: [
              Text(
                streak > 0 ? '🔥' : '🐾',
                style: const TextStyle(fontSize: 40),
              ),
              Text(
                '$streak',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                streak == 1 ? 'día' : 'días',
                style: TextStyle(
                    fontSize: 12, color: Colors.white.withOpacity(0.8)),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  allDone
                      ? '¡Todo listo por hoy! 🎉'
                      : streak > 0
                          ? '¡Sigue cuidando a tus peludos!'
                          : 'Completa una tarea para\nempezar tu racha',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 10),
                if (total > 0) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Colors.white.withOpacity(0.25),
                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$completed de $total tareas de hoy',
                    style: TextStyle(
                        fontSize: 12, color: Colors.white.withOpacity(0.85)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ====== TODAY TASK TILE ======
class _TodayTaskTile extends StatelessWidget {
  final Reminder task;
  final String petEmoji;
  final bool done;
  final VoidCallback onCheck;

  const _TodayTaskTile({
    required this.task,
    required this.petEmoji,
    required this.done,
    required this.onCheck,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('HH:mm').format(task.time);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Text('$petEmoji${task.type.emoji}',
            style: const TextStyle(fontSize: 22)),
        title: Text(
          '${task.type.label} · ${task.petName}',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: done ? TextDecoration.lineThrough : null,
            color: done
                ? Theme.of(context).colorScheme.onSurface.withOpacity(0.4)
                : null,
          ),
        ),
        subtitle: Text(timeStr),
        trailing: GestureDetector(
          onTap: onCheck,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: done ? AppTheme.accent : Colors.transparent,
              border: Border.all(
                color: done ? AppTheme.accent : Colors.grey.shade400,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: done
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : null,
          ),
        ),
      ),
    );
  }
}

// ====== PET CARD ======
class _PetCard extends StatelessWidget {
  final Pet pet;
  final int totalReminders;
  final int activeReminders;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PetCard({
    required this.pet,
    required this.totalReminders,
    required this.activeReminders,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                    child: Text(pet.emoji,
                        style: const TextStyle(fontSize: 28))),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pet.name,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(
                      totalReminders == 0
                          ? 'Sin recordatorios'
                          : '$activeReminders/$totalReminders recordatorios activos',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.55),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline,
                    size: 20, color: Colors.red.withOpacity(0.5)),
                onPressed: onDelete,
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
