import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/workout.dart';
import '../providers/fitness_provider.dart';

class AddWorkoutBottomSheet extends ConsumerStatefulWidget {
  const AddWorkoutBottomSheet({super.key});

  @override
  ConsumerState<AddWorkoutBottomSheet> createState() => _AddWorkoutBottomSheetState();
}

class _AddWorkoutBottomSheetState extends ConsumerState<AddWorkoutBottomSheet> {
  final List<String> _workouts = [
    'Push ups', 'Pull ups', 'Squats', 'Lunges', 'Plank', 'Crunches',
    'Burpees', 'Jumping Jacks', 'Running', 'Cycling', 'Bench Press',
    'Deadlift', 'Bicep Curls'
  ];
  
  String? _selectedWorkout;
  final TextEditingController _repsController = TextEditingController(text: '10');
  final TextEditingController _setsController = TextEditingController(text: '3');

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Add Workout',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          _buildFieldLabel('Workout Name'),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedWorkout,
                      hint: const Text('Select a workout', style: TextStyle(color: AppColors.textTertiary)),
                      dropdownColor: const Color(0xFF16162E),
                      items: _workouts.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value, style: const TextStyle(color: Colors.white)),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedWorkout = val),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          _buildFieldLabel('Date & Time'),
           Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('04/18/2026 11:54 PM', style: TextStyle(color: Colors.white)),
                Icon(Icons.calendar_today_outlined, color: AppColors.textSecondary, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(child: _buildInputSection('Unit', 'Reps')),
              const SizedBox(width: 16),
              Expanded(child: _buildInputSection('Status', 'Not Started')),
            ],
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(child: _buildInputSection('Reps', '10', controller: _repsController)),
              const SizedBox(width: 16),
              Expanded(child: _buildInputSection('Sets', '3', controller: _setsController)),
            ],
          ),
          const SizedBox(height: 24),
          
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Click or Start the workout to see Estimated Points',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textTertiary, fontSize: 13),
            ),
          ),
          const SizedBox(height: 24),
          
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () {
                if (_selectedWorkout != null) {
                  ref.read(fitnessProvider.notifier).addWorkout(
                    Workout(
                      id: DateTime.now().toString(),
                      name: _selectedWorkout!,
                      date: 'Apr 18',
                      time: '11:54 PM',
                      unit: 'reps',
                      status: 'Not Started',
                      reps: int.tryParse(_repsController.text) ?? 10,
                      sets: int.tryParse(_setsController.text) ?? 3,
                    ),
                  );
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentPurple,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Save Workout', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(label, style: const TextStyle(color: AppColors.textTertiary, fontSize: 14)),
    );
  }

  Widget _buildInputSection(String label, String value, {TextEditingController? controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: controller == null 
            ? Text(value, style: const TextStyle(color: Colors.white))
            : TextField(
                controller: controller,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
              ),
        ),
      ],
    );
  }
}
