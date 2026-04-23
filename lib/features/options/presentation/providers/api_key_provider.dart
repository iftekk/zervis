import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zervis/features/onboarding/presentation/providers/profile_provider.dart';

const _apiKeyStorageKey = 'gemini_api_key';

final apiKeyProvider = StateNotifierProvider<ApiKeyNotifier, ApiKeyState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ApiKeyNotifier(prefs);
});

class ApiKeyState {
  final String? apiKey;
  final bool isLoading;

  ApiKeyState({this.apiKey, this.isLoading = false});

  bool get hasCustomKey => apiKey != null && apiKey!.isNotEmpty;

  String get displayLabel => hasCustomKey ? 'Custom Key' : 'Default Key';
}

class ApiKeyNotifier extends StateNotifier<ApiKeyState> {
  final SharedPreferences _prefs;

  ApiKeyNotifier(this._prefs) : super(ApiKeyState()) {
    _loadKey();
  }

  void _loadKey() {
    final key = _prefs.getString(_apiKeyStorageKey);
    state = ApiKeyState(apiKey: key);
  }

  Future<void> saveKey(String key) async {
    state = ApiKeyState(isLoading: true);
    await _prefs.setString(_apiKeyStorageKey, key);
    state = ApiKeyState(apiKey: key);
  }

  Future<void> clearKey() async {
    await _prefs.remove(_apiKeyStorageKey);
    state = ApiKeyState();
  }
}
