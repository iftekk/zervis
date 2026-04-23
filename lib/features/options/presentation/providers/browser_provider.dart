import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zervis/features/onboarding/presentation/providers/profile_provider.dart';
import '../../domain/models/browser_tab_model.dart';

const _browserTabsStorageKey = 'zervis_browser_tabs';
const _activeTabStorageKey = 'zervis_active_tab_id';

class BrowserState {
  final List<BrowserTabModel> tabs;
  final String activeTabId;

  BrowserState({required this.tabs, required this.activeTabId});

  BrowserState copyWith({
    List<BrowserTabModel>? tabs,
    String? activeTabId,
  }) {
    return BrowserState(
      tabs: tabs ?? this.tabs,
      activeTabId: activeTabId ?? this.activeTabId,
    );
  }
}

final browserProvider = StateNotifierProvider<BrowserNotifier, BrowserState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return BrowserNotifier(prefs);
});

class BrowserNotifier extends StateNotifier<BrowserState> {
  final SharedPreferences _prefs;

  BrowserNotifier(this._prefs) : super(BrowserState(tabs: [], activeTabId: '')) {
    _load();
  }

  void _load() {
    final rawTabs = _prefs.getString(_browserTabsStorageKey);
    final activeId = _prefs.getString(_activeTabStorageKey);

    List<BrowserTabModel> loadedTabs = [];
    if (rawTabs != null && rawTabs.isNotEmpty) {
      loadedTabs = BrowserTabModel.decode(rawTabs);
    }

    if (loadedTabs.isEmpty) {
      // Default initial tab
      final defaultTab = BrowserTabModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        url: 'https://google.com',
        title: 'Google',
      );
      loadedTabs.add(defaultTab);
    }

    state = BrowserState(
      tabs: loadedTabs,
      activeTabId: (activeId != null && loadedTabs.any((t) => t.id == activeId))
          ? activeId
          : loadedTabs.first.id,
    );
  }

  Future<void> _save() async {
    await _prefs.setString(_browserTabsStorageKey, BrowserTabModel.encode(state.tabs));
    await _prefs.setString(_activeTabStorageKey, state.activeTabId);
  }

  Future<void> addTab({String url = 'https://google.com'}) async {
    final newTab = BrowserTabModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      url: url,
    );
    state = state.copyWith(
      tabs: [...state.tabs, newTab],
      activeTabId: newTab.id,
    );
    await _save();
  }

  Future<void> closeTab(String id) async {
    final newTabs = state.tabs.where((t) => t.id != id).toList();
    if (newTabs.isEmpty) {
      // If closing the last tab, create a new empty one
      await addTab();
      // Remove the old one that was just removed from the list above but not yet saved
      final newestTab = state.tabs.last;
      state = state.copyWith(tabs: [newestTab], activeTabId: newestTab.id);
      await _save();
      return;
    }

    String newActiveId = state.activeTabId;
    if (state.activeTabId == id) {
      // Pick a new active tab (the one before it if possible)
      final index = state.tabs.indexWhere((t) => t.id == id);
      if (index > 0) {
        newActiveId = state.tabs[index - 1].id;
      } else {
        newActiveId = newTabs.first.id;
      }
    }

    state = state.copyWith(tabs: newTabs, activeTabId: newActiveId);
    await _save();
  }

  Future<void> setActiveTab(String id) async {
    if (state.tabs.any((t) => t.id == id)) {
      state = state.copyWith(activeTabId: id);
      await _save();
    }
  }

  Future<void> updateTabUrl(String id, String newUrl) async {
    final newTabs = state.tabs.map((t) {
      if (t.id == id) {
        return t.copyWith(url: newUrl);
      }
      return t;
    }).toList();
    state = state.copyWith(tabs: newTabs);
    await _save();
  }

  Future<void> updateTabTitle(String id, String newTitle) async {
    final newTabs = state.tabs.map((t) {
      if (t.id == id) {
        return t.copyWith(title: newTitle);
      }
      return t;
    }).toList();
    state = state.copyWith(tabs: newTabs);
    await _save();
  }
}
