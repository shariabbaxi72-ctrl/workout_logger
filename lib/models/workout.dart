import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'exercise.dart';

part 'workout.g.dart';

@HiveType(typeId: 0)
class Workout {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final List<Exercise> exercises;

  Workout({
    String? id,
    required this.name,
    required this.date,
    required this.exercises,
  }) : id = id ?? const Uuid().v4();
}