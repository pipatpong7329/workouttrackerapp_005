import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/workout_provider.dart';
import '../widgets/workout_card.dart';
import 'workout_FormData_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workouts = ref.watch(workoutListProvider);
    final themeMode = ref.watch(themeModeProvider);
    final totalCalories = workouts.fold<int>(0, (sum, item) => sum + item.calories);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: const Text('บันทึกออกกำลังกาย', 
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF434343), Color(0xFF000000)],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode, color: Colors.white),
                onPressed: () => ref.read(themeModeProvider.notifier).state =
                    themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: _buildSummaryHeader(context, workouts.length, totalCalories),
          ),
          workouts.isEmpty
              ? const SliverFillRemaining(child: _EmptyStateWidget())
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => WorkoutCard(item: workouts[index]),
                      childCount: workouts.length,
                    ),
                  ),
                ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const WorkoutFormScreen())),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        icon: const Icon(Icons.add_rounded),
        label: const Text('บันทึกใหม่', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSummaryHeader(BuildContext context, int count, int totalCal) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("กิจกรรมวันนี้", style: TextStyle(color: Colors.grey, fontSize: 14)),
              Text("$count รายการ", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text("เผาผลาญรวม", style: TextStyle(color: Colors.grey, fontSize: 14)),
              Text("$totalCal kcal", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange)),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyStateWidget extends StatelessWidget {
  const _EmptyStateWidget();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center_outlined, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text('เริ่มบันทึกการออกกำลังกายกันเลย!', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}