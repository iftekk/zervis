import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/workout.dart';

final fitnessProvider = StateNotifierProvider<FitnessNotifier, List<Workout>>((ref) {
  return FitnessNotifier();
});

class FitnessNotifier extends StateNotifier<List<Workout>> {
  FitnessNotifier() : super(_dummyData);

  static final List<Workout> _dummyData = [
    Workout(
      id: '1',
      name: 'Pull ups',
      date: 'Apr 15',
      time: '5:43 PM',
      unit: 'reps',
      status: 'Completed',
      reps: 15,
      sets: 1,
      isCompleted: true,
    ),
    Workout(
      id: '2',
      name: 'Push ups',
      date: 'Apr 15',
      time: '5:42 PM',
      unit: 'reps',
      status: 'Completed',
      reps: 60,
      sets: 2,
      isCompleted: true,
    ),
    Workout(
      id: '3',
      name: 'Walk',
      date: 'Apr 14',
      time: '11:23 PM',
      unit: 'steps',
      status: 'Completed',
      reps: 6500,
      sets: 1,
      isCompleted: true,
    ),
    Workout(
      id: '4',
      name: 'Push ups',
      date: 'Apr 14',
      time: '9:23 PM',
      unit: 'reps',
      status: 'Completed',
      reps: 30,
      sets: 2,
      isCompleted: true,
    ),
    Workout(
      id: '5',
      name: 'Plank',
      date: 'Apr 13',
      time: '11:00 PM',
      unit: 'minutes',
      status: 'Completed',
      reps: 2,
      sets: 1,
      isCompleted: true,
    ),
  ];

  void addWorkout(Workout workout) {
    state = [workout, ...state];
  }
}
