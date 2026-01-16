import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/workout.dart';

final workoutListProvider = StateProvider<List<Workout>>((ref) => []);
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);