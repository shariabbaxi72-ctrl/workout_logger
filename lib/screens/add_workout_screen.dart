import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../providers/workout_provider.dart';
import '../theme/app_theme.dart';

class AddWorkoutScreen extends ConsumerStatefulWidget {
  const AddWorkoutScreen({super.key});

  @override
  ConsumerState<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends ConsumerState<AddWorkoutScreen> {
  final _workoutNameController = TextEditingController();
  final List<Exercise> _exercises = [];

  // Exercise form fields
  final _exerciseNameController = TextEditingController();
  final _setsController = TextEditingController();
  final _repsController = TextEditingController();
  final _weightController = TextEditingController();

  @override
  void dispose() {
    _workoutNameController.dispose();
    _exerciseNameController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  // Exercise add karo list mein
  void _addExercise() {
    if (_exerciseNameController.text.isEmpty ||
        _setsController.text.isEmpty ||
        _repsController.text.isEmpty ||
        _weightController.text.isEmpty) {
      _showSnackbar('Please fill all exercise fields');
      return;
    }

    setState(() {
      _exercises.add(
        Exercise(
          name: _exerciseNameController.text.trim(),
          sets: int.parse(_setsController.text),
          reps: int.parse(_repsController.text),
          weight: double.parse(_weightController.text),
        ),
      );
    });

    // Fields clear karo
    _exerciseNameController.clear();
    _setsController.clear();
    _repsController.clear();
    _weightController.clear();
  }

  // Poora workout save karo
  void _saveWorkout() {
    if (_workoutNameController.text.isEmpty) {
      _showSnackbar('Please enter workout name');
      return;
    }
    if (_exercises.isEmpty) {
      _showSnackbar('Add at least one exercise');
      return;
    }

    final workout = Workout(
      name: _workoutNameController.text.trim(),
      date: DateTime.now(),
      exercises: _exercises,
    );

    ref.read(workoutProvider.notifier).addWorkout(workout);
    Navigator.pop(context); // Wapas home pe jao
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.card,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Workout'),
        actions: [
          TextButton(
            onPressed: _saveWorkout,
            child: const Text(
              'Save',
              style: TextStyle(
                color: AppTheme.primary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Workout name field
            _buildLabel('Workout Name'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _workoutNameController,
              hint: 'e.g. Chest Day, Leg Day...',
            ),

            const SizedBox(height: 28),

            // Exercise form
            _buildLabel('Add Exercise'),
            const SizedBox(height: 8),

            _buildTextField(
              controller: _exerciseNameController,
              hint: 'Exercise name (e.g. Bench Press)',
            ),
            const SizedBox(height: 10),

            // Sets, Reps, Weight — ek row mein
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _setsController,
                    hint: 'Sets',
                    isNumber: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTextField(
                    controller: _repsController,
                    hint: 'Reps',
                    isNumber: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTextField(
                    controller: _weightController,
                    hint: 'kg',
                    isNumber: true,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Add exercise button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _addExercise,
                icon: const Icon(Icons.add, color: AppTheme.primary),
                label: const Text(
                  'Add Exercise',
                  style: TextStyle(color: AppTheme.primary),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.primary),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // Added exercises list
            if (_exercises.isNotEmpty) ...[
              _buildLabel('Exercises (${_exercises.length})'),
              const SizedBox(height: 8),
              ..._exercises.asMap().entries.map((entry) {
                final i = entry.key;
                final ex = entry.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ex.name,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${ex.sets} sets · ${ex.reps} reps · ${ex.weight}kg',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() => _exercises.removeAt(i));
                        },
                        icon: const Icon(
                          Icons.close,
                          color: AppTheme.textSecondary,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: AppTheme.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppTheme.textSecondary),
        filled: true,
        fillColor: AppTheme.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}