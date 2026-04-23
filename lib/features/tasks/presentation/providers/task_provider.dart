import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zervis/features/onboarding/presentation/providers/profile_provider.dart';
import '../../domain/models/task_model.dart';

const _tasksStorageKey = 'zervis_global_tasks';

final taskProvider = StateNotifierProvider<TaskNotifier, List<TaskModel>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return TaskNotifier(prefs);
});

class TaskNotifier extends StateNotifier<List<TaskModel>> {
  final SharedPreferences _prefs;

  TaskNotifier(this._prefs) : super([]) {
    _load();
  }

  void _load() {
    final raw = _prefs.getString(_tasksStorageKey);
    if (raw != null && raw.isNotEmpty) {
      state = TaskModel.decode(raw);
    }
  }

  Future<void> _save() async {
    await _prefs.setString(_tasksStorageKey, TaskModel.encode(state));
  }

  Future<void> addTask(TaskModel task) async {
    state = [...state, task];
    await _save();
  }

  Future<void> updateTask(TaskModel updated) async {
    state = state.map((t) => t.id == updated.id ? updated : t).toList();
    await _save();
  }

  Future<void> deleteTask(String id) async {
    state = state.where((t) => t.id != id).toList();
    await _save();
  }

  Future<void> toggleTaskStatus(String id) async {
    state = state.map((t) {
      if (t.id == id) {
        final nextStatus = t.status == TaskStatus.completed 
            ? TaskStatus.pending 
            : TaskStatus.completed;
        return t.copyWith(status: nextStatus);
      }
      return t;
    }).toList();
    await _save();
  }
}
