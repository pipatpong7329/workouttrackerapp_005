import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/workout.dart';
import '../providers/workout_provider.dart';
import '../screens/workout_FormData_screen.dart';

class WorkoutCard extends ConsumerWidget {
  final Workout item;
  const WorkoutCard({super.key, required this.item});

  IconData _getIconForTitle(String title) {
    final t = title.toLowerCase();
    if (t.contains('วิ่ง') || t.contains('run')) return Icons.directions_run_rounded;
    if (t.contains('เวท') || t.contains('gym')) return Icons.fitness_center_rounded;
    if (t.contains('ปั่น') || t.contains('bike')) return Icons.directions_bike_rounded;
    if (t.contains('โยคะ') || t.contains('yoga')) return Icons.self_improvement_rounded;
    return item.type == WorkoutType.duration ? Icons.timer_rounded : Icons.numbers_rounded;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = item.type == WorkoutType.duration ? 'นาที' : 'ครั้ง';
    final accentColor = item.type == WorkoutType.duration ? Colors.blueAccent : Colors.orangeAccent;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: accentColor.withOpacity(0.1),
          child: Icon(_getIconForTitle(item.title), color: accentColor),
        ),
        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${item.value} $unit • ${item.dateString}'),
            Row(
              children: [
                const Icon(Icons.local_fire_department, size: 14, color: Colors.deepOrange),
                Text(' ${item.calories} kcal', 
                  style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              Navigator.push(context, MaterialPageRoute(builder: (context) => WorkoutFormScreen(workout: item)));
            } else if (value == 'delete') {
              ref.read(workoutListProvider.notifier).update((state) => state.where((w) => w.id != item.id).toList());
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('แก้ไข')),
            const PopupMenuItem(value: 'delete', child: Text('ลบ', style: TextStyle(color: Colors.red))),
          ],
        ),
      ),
    );
  }
}