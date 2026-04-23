import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zervis/features/onboarding/presentation/providers/profile_provider.dart';
import '../../domain/models/goal_model.dart';

const _goalsStorageKey = 'zervis_goals';

final goalsProvider = StateNotifierProvider<GoalsNotifier, List<Goal>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return GoalsNotifier(prefs);
});

class GoalsNotifier extends StateNotifier<List<Goal>> {
  final SharedPreferences _prefs;

  GoalsNotifier(this._prefs) : super([]) {
    _load();
  }

  void _load() {
    final raw = _prefs.getString(_goalsStorageKey);
    if (raw != null && raw.isNotEmpty) {
      state = Goal.decode(raw);
    }
  }

  Future<void> _save() async {
    await _prefs.setString(_goalsStorageKey, Goal.encode(state));
  }

  Future<void> addGoal(Goal goal) async {
    state = [...state, goal];
    await _save();
  }

  Future<void> updateGoal(Goal updated) async {
    state = state.map((g) => g.id == updated.id ? updated : g).toList();
    await _save();
  }

  Future<void> deleteGoal(String id) async {
    state = state.where((g) => g.id != id).toList();
    await _save();
  }

  Future<void> addUpdate(String goalId, GoalUpdate update) async {
    state = state.map((g) {
      if (g.id == goalId) {
        return g.copyWith(updates: [...g.updates, update]);
      }
      return g;
    }).toList();
    await _save();
  }
}
