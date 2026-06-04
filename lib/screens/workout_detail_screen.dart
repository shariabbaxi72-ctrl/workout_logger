import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../providers/workout_provider.dart';
import '../theme/app_theme.dart';

class WorkoutDetailScreen extends ConsumerStatefulWidget {
  final Workout workout;


  const WorkoutDetailScreen({
    super.key,
    required this.workout,

  });

  @override
  ConsumerState<WorkoutDetailScreen> createState() =>
      _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends ConsumerState<WorkoutDetailScreen> {
  late List<Exercise> _exercises;

  // Exercise add karne ke liye controllers
  final _nameController = TextEditingController();
  final _setsController = TextEditingController();
  final _repsController = TextEditingController();
  final _weightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Existing exercises copy karo — taaki edit kar sakein
    _exercises = List.from(widget.workout.exercises);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  // Naya exercise add karo
  void _addExercise() {
    if (_nameController.text.isEmpty ||
        _setsController.text.isEmpty ||
        _repsController.text.isEmpty ||
        _weightController.text.isEmpty) {
      _showSnackbar('Sab fields bharo');
      return;
    }

    setState(() {
      _exercises.add(Exercise(
        name: _nameController.text.trim(),
        sets: int.parse(_setsController.text),
        reps: int.parse(_repsController.text),
        weight: double.parse(_weightController.text),
      ));
    });

    _nameController.clear();
    _setsController.clear();
    _repsController.clear();
    _weightController.clear();

    // Provider mein update karo
    _saveUpdatedWorkout();
  }

  // Exercise delete karo
  void _deleteExercise(int i) {
    setState(() => _exercises.removeAt(i));
    _saveUpdatedWorkout();
  }

  // Updated workout provider mein save karo
  void _saveUpdatedWorkout() {
    final updated = Workout(
      id: widget.workout.id,
      name: widget.workout.name,
      date: widget.workout.date,
      exercises: _exercises,
    );
    ref.read(workoutProvider.notifier).updateWorkout(widget.workout.id, updated);
  }

  void _showSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppTheme.card,
      ),
    );
  }

  // Add exercise bottom sheet
  void _showAddExerciseSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Exercise',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _buildTextField(_nameController, 'Exercise name', false),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildTextField(_setsController, 'Sets', true)),
                const SizedBox(width: 10),
                Expanded(child: _buildTextField(_repsController, 'Reps', true)),
                const SizedBox(width: 10),
                Expanded(child: _buildTextField(_weightController, 'kg', true)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _addExercise();
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Add',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final date = widget.workout.date;
    final formattedDate = '${date.day} ${months[date.month - 1]} ${date.year}';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.workout.name),
        actions: [
          IconButton(
            onPressed: () {
              ref.read(workoutProvider.notifier).deleteWorkout(widget.workout.id);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.delete_outline, color: AppTheme.textSecondary),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date + total exercises
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: AppTheme.textSecondary,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  formattedDate,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(
                  Icons.fitness_center,
                  color: AppTheme.textSecondary,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  '${_exercises.length} exercises',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            const Text(
              'Exercises',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 12),

            // Exercises list
            Expanded(
              child: _exercises.isEmpty
                  ? Center(
                child: Text(
                  'No exercises — tap + to add',
                  style: TextStyle(
                    color: AppTheme.textSecondary.withOpacity(0.6),
                  ),
                ),
              )
                  : ListView.builder(
                itemCount: _exercises.length,
                itemBuilder: (context, i) {
                  final ex = _exercises[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.card,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        // Exercise number
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 14),

                        // Exercise details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ex.name,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  _StatPill(label: 'Sets', value: '${ex.sets}'),
                                  _StatPill(label: 'Reps', value: '${ex.reps}'),
                                  _StatPill(label: 'kg', value: '${ex.weight}'),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Delete
                        IconButton(
                          onPressed: () => _deleteExercise(i),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppTheme.textSecondary,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // Add exercise button
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddExerciseSheet,
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String hint, bool isNumber) {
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
          horizontal: 14,
          vertical: 12,
        ),
      ),
    );
  }
}

// Sets/Reps/kg pill widget
class _StatPill extends StatelessWidget {
  final String label;
  final String value;

  const _StatPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: value,
              style: const TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            TextSpan(
              text: ' $label',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}