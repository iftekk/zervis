import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zervis/features/onboarding/presentation/providers/profile_provider.dart';
import '../../domain/models/scheduled_message_model.dart';

const _storageKey = 'zervis_scheduled_messages';

final scheduledMessagesProvider =
    StateNotifierProvider<ScheduledMessagesNotifier, List<ScheduledMessage>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ScheduledMessagesNotifier(prefs);
});

class ScheduledMessagesNotifier extends StateNotifier<List<ScheduledMessage>> {
  final SharedPreferences _prefs;

  ScheduledMessagesNotifier(this._prefs) : super([]) {
    _load();
  }

  void _load() {
    final raw = _prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      state = ScheduledMessage.decode(raw);
    } else {
      // Seed with default companion messages
      state = [
        ScheduledMessage(
          id: '1',
          content:
              'Hey, just checking in! Do you have anything new you want to add to your schedule for the coming week?',
          scheduledAt: DateTime.now().add(const Duration(hours: 3)),
        ),
        ScheduledMessage(
          id: '2',
          content:
              "Hope you're having a relaxing Sunday evening. I'm here if you need to vent or plan anything out!",
          scheduledAt: DateTime.now().add(const Duration(hours: 10)),
        ),
      ];
      _save();
    }
  }

  Future<void> _save() async {
    await _prefs.setString(_storageKey, ScheduledMessage.encode(state));
  }

  Future<void> addMessage(ScheduledMessage msg) async {
    state = [...state, msg];
    await _save();
  }

  Future<void> deleteMessage(String id) async {
    state = state.where((m) => m.id != id).toList();
    await _save();
  }
}
