import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/workout.dart';

final workoutProvider = StateNotifierProvider<WorkoutNotifier, List<Workout>>(
      (ref) => WorkoutNotifier(),
);

class WorkoutNotifier extends StateNotifier<List<Workout>> {
  late Box<Workout> _box;

  WorkoutNotifier() : super([]) {
    _loadWorkouts();
  }

  void _loadWorkouts() {
    _box = Hive.box<Workout>('workouts');
    state = _box.values.toList().reversed.toList();
  }

  void addWorkout(Workout workout) {
    _box.add(workout);
    state = _box.values.toList().reversed.toList();
  }

  // ID se delete — index problem fix
  void deleteWorkout(String id) {
    final index = _box.values.toList().indexWhere((w) => w.id == id);
    if (index != -1) {
      _box.deleteAt(index);
      state = _box.values.toList().reversed.toList();
    }
  }

  // ID se update
  void updateWorkout(String id, Workout updated) {
    final index = _box.values.toList().indexWhere((w) => w.id == id);
    if (index != -1) {
      _box.putAt(index, updated);
      state = _box.values.toList().reversed.toList();
    }
  }
}

final totalWorkoutsProvider = Provider<int>((ref) {
  return ref.watch(workoutProvider).length;
});

final thisWeekWorkoutsProvider = Provider<int>((ref) {
  final workouts = ref.watch(workoutProvider);
  final now = DateTime.now();
  final weekStart = now.subtract(Duration(days: now.weekday - 1));
  return workouts.where((w) => w.date.isAfter(weekStart)).length;
});

final totalExercisesProvider = Provider<int>((ref) {
  final workouts = ref.watch(workoutProvider);
  return workouts.fold(0, (sum, w) => sum + w.exercises.length);
});