import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

enum WorkoutType { duration, reps }

@immutable
class Workout {
  final String id;
  final String title;
  final int value;
  final DateTime dateTime;
  final WorkoutType type;
  final int calories;

  const Workout({
    required this.id,
    required this.title,
    required this.value,
    required this.dateTime,
    required this.type,
    required this.calories,
  });

  String get dateString => DateFormat('dd/MM/yyyy').format(dateTime);
}

int calculateCalories(WorkoutType type, int value, String title) {
  final t = title.toLowerCase();
  double factor = 0;

  if (type == WorkoutType.duration) {
    if (t.contains('วิ่ง') || t.contains('run')) factor = 10.0;
    else if (t.contains('ปั่น') || t.contains('bike')) factor = 8.0;
    else if (t.contains('โยคะ') || t.contains('yoga')) factor = 3.0;
    else if (t.contains('ว่าย') || t.contains('swim')) factor = 9.0;
    else factor = 5.0;
  } else {
    if (t.contains('เวท') || t.contains('gym') || t.contains('push up')) factor = 0.5;
    else factor = 0.3;
  }
  return (value * factor).round();
}