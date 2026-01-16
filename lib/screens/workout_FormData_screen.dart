import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/workout.dart'; 
import '../providers/workout_provider.dart'; 

class WorkoutFormScreen extends ConsumerStatefulWidget {
  final Workout? workout;
  const WorkoutFormScreen({super.key, this.workout});

  @override
  ConsumerState<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends ConsumerState<WorkoutFormScreen> {
  late TextEditingController _titleController;
  late TextEditingController _valueController;
  late DateTime _selectedDate;
  late WorkoutType _selectedType;

  bool get isEditing => widget.workout != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.workout?.title ?? '');
    _valueController = TextEditingController(
        text: widget.workout != null ? widget.workout!.value.toString() : '');
    _selectedDate = widget.workout?.dateTime ?? DateTime.now();
    _selectedType = widget.workout?.type ?? WorkoutType.duration;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  void _onSavePressed() {
    final title = _titleController.text.trim();
    final valText = _valueController.text.trim();
    final val = int.tryParse(valText) ?? 0;

    if (title.isEmpty || val <= 0) {
      _showErrorSnackBar();
      return;
    }

    final calories = _calculateCalories(_selectedType, val);
    
    if (isEditing) {
      _updateExistingWorkout(title, val, calories);
    } else {
      _addNewWorkout(title, val, calories);
    }

    Navigator.pop(context);
  }

  void _addNewWorkout(String title, int val, int calories) {
    final newWorkout = Workout(
      id: const Uuid().v4(),
      title: title,
      value: val,
      dateTime: _selectedDate,
      type: _selectedType,
      calories: calories,
    );
    ref.read(workoutListProvider.notifier).update((state) => [newWorkout, ...state]);
  }

  void _updateExistingWorkout(String title, int val, int calories) {
    final updatedWorkout = Workout(
      id: widget.workout!.id,
      title: title,
      value: val,
      dateTime: _selectedDate,
      type: _selectedType,
      calories: calories,
    );
    ref.read(workoutListProvider.notifier).update((state) => 
      state.map((w) => w.id == widget.workout!.id ? updatedWorkout : w).toList()
    );
  }

  int _calculateCalories(WorkoutType type, int value) {
    double res = type == WorkoutType.duration ? value * 5.0 : value * 0.5;
    return res.round();
  }

  void _showErrorSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('กรุณากรอกข้อมูลให้ครบถ้วน'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'แก้ไขข้อมูล' : 'เพิ่มกิจกรรม',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => ref.read(themeModeProvider.notifier).state =
                themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildTypeToggle(),
            const SizedBox(height: 30),
            _buildTextField(
              controller: _titleController,
              label: 'ชื่อกิจกรรม (เช่น วิ่ง, เวท)',
              icon: Icons.fitness_center,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              controller: _valueController,
              label: _selectedType == WorkoutType.duration ? 'นาที' : 'ครั้ง',
              icon: Icons.bolt,
              isNumber: true,
            ),
            const SizedBox(height: 20),
            _buildDatePicker(),
            const SizedBox(height: 40),
            _buildSaveButton(),
            const SizedBox(height: 12),
            _buildCancelButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeToggle() {
    return LayoutBuilder(builder: (context, constraints) {
      return ToggleButtons(
        isSelected: [_selectedType == WorkoutType.duration, _selectedType == WorkoutType.reps],
        onPressed: (index) {
          setState(() {
            _selectedType = index == 0 ? WorkoutType.duration : WorkoutType.reps;
          });
        },
        borderRadius: BorderRadius.circular(12),
        fillColor: Theme.of(context).colorScheme.primaryContainer,
        selectedColor: Theme.of(context).colorScheme.onPrimaryContainer,
        constraints: BoxConstraints(
          minWidth: (constraints.maxWidth - 10) / 2,
          minHeight: 45,
        ),
        children: const [
          Text('ระยะเวลา (นาที)'),
          Text('จำนวน (ครั้ง)'),
        ],
      );
    });
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: _selectDate,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).dividerColor),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('วันที่ทำกิจกรรม', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  Text(
                    DateFormat('dd MMMM yyyy').format(_selectedDate),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: _onSavePressed,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 60),
        backgroundColor: isEditing ? Colors.blue : Colors.green,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 0,
      ),
      child: Text(
        isEditing ? 'อัปเดตข้อมูล' : 'บันทึกข้อมูล',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildCancelButton() {
    return ElevatedButton(
      onPressed: () => Navigator.pop(context),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 60),
        backgroundColor: Colors.red[400], 
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 0,
      ),
      child: const Text(
        'ยกเลิก',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}