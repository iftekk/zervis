import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zervis/features/onboarding/domain/models/profile_models.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfilesState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ProfileNotifier(prefs);
});

class ProfilesState {
  final UserProfile? user;
  final AiProfile? ai;
  final bool isLoading;

  ProfilesState({this.user, this.ai, this.isLoading = false});

  factory ProfilesState.loading() => ProfilesState(isLoading: true);
  
  bool get isOnboarded => user != null && ai != null;
}

class ProfileNotifier extends StateNotifier<ProfilesState> {
  final SharedPreferences _prefs;

  ProfileNotifier(this._prefs) : super(ProfilesState()) {
    _loadProfiles();
  }

  void _loadProfiles() {
    final userJson = _prefs.getString('user_profile');
    final aiJson = _prefs.getString('ai_profile');

    if (userJson != null && aiJson != null) {
      state = ProfilesState(
        user: UserProfile.fromJson(jsonDecode(userJson)),
        ai: AiProfile.fromJson(jsonDecode(aiJson)),
      );
    }
  }

  Future<void> saveUserProfile(UserProfile user) async {
    await _prefs.setString('user_profile', jsonEncode(user.toJson()));
    state = ProfilesState(user: user, ai: state.ai);
  }

  Future<void> saveAiProfile(AiProfile ai) async {
    await _prefs.setString('ai_profile', jsonEncode(ai.toJson()));
    state = ProfilesState(user: state.user, ai: ai);
  }

  Future<void> clearProfiles() async {
    await _prefs.clear();
    state = ProfilesState();
  }
}
