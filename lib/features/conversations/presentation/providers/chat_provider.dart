import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/chat_model.dart';
import '../../domain/services/ai_service.dart';
import '../../domain/services/tts_service.dart';
import '../../../options/presentation/providers/api_key_provider.dart';
import '../../../onboarding/presentation/providers/profile_provider.dart';
import '../../../onboarding/domain/models/profile_models.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../../../tasks/domain/models/task_model.dart';

// Storage keys — each channel has its own isolated database
const _chatsStorageKey = 'zervis_conversations';
const _activeChatIdKey = 'zervis_active_chat_id';

// Inbox uses separate keys so messages never mix
const _inboxStorageKey = 'zervis_inbox_conversations';
const _inboxActiveChatIdKey = 'zervis_inbox_active_chat_id';

class ChatState {
  final List<ConversationModel> conversations;
  final String? activeConversationId;
  final bool isTyping;
  final bool isTtsEnabled;
  final bool isTalking;

  ChatState({
    this.conversations = const [],
    this.activeConversationId,
    this.isTyping = false,
    this.isTtsEnabled = true,
    this.isTalking = false,
  });

  ConversationModel? get activeConversation {
    if (activeConversationId == null) return null;
    return conversations.firstWhere((c) => c.id == activeConversationId, orElse: () => conversations.first);
  }

  ChatState copyWith({
    List<ConversationModel>? conversations,
    String? activeConversationId,
    bool? isTyping,
    bool? isTtsEnabled,
    bool? isTalking,
  }) {
    return ChatState(
      conversations: conversations ?? this.conversations,
      activeConversationId: activeConversationId ?? this.activeConversationId,
      isTyping: isTyping ?? this.isTyping,
      isTtsEnabled: isTtsEnabled ?? this.isTtsEnabled,
      isTalking: isTalking ?? this.isTalking,
    );
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final apiKey = ref.watch(apiKeyProvider).apiKey;
  final prefs = ref.watch(sharedPreferencesProvider);
  final profile = ref.watch(profileProvider);
  return ChatNotifier(apiKey, prefs, profile, ref,
      storageKey: _chatsStorageKey, activeIdKey: _activeChatIdKey);
});

/// Separate provider for Inbox — completely isolated message database
final inboxProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final apiKey = ref.watch(apiKeyProvider).apiKey;
  final prefs = ref.watch(sharedPreferencesProvider);
  final profile = ref.watch(profileProvider);
  return ChatNotifier(apiKey, prefs, profile, ref,
      storageKey: _inboxStorageKey, activeIdKey: _inboxActiveChatIdKey);
});

class ChatNotifier extends StateNotifier<ChatState> {
  final String? _apiKey;
  final SharedPreferences _prefs;
  final ProfilesState _profile;
  final Ref _ref;
  final TtsService _ttsService = TtsService();
  final String _storageKey;
  final String _activeIdKey;

  ChatNotifier(
    this._apiKey,
    this._prefs,
    this._profile,
    this._ref, {
    String storageKey = _chatsStorageKey,
    String activeIdKey = _activeChatIdKey,
  })  : _storageKey = storageKey,
        _activeIdKey = activeIdKey,
        super(ChatState()) {
    _load();
    _initTts();
  }

  void _initTts() async {
    if (_profile.ai != null) {
      await _ttsService.setVoiceForGender(_profile.ai!.gender);
    }
  }

  void _load() {
    final raw = _prefs.getString(_storageKey);
    final activeId = _prefs.getString(_activeIdKey);
    
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      final conversations = decoded.map((c) => ConversationModel.fromJson(c)).toList();
      state = state.copyWith(
        conversations: conversations,
        activeConversationId: activeId ?? (conversations.isNotEmpty ? conversations.first.id : null),
      );
    }
  }

  Future<void> _save() async {
    final encoded = jsonEncode(state.conversations.map((c) => c.toJson()).toList());
    await _prefs.setString(_storageKey, encoded);
    if (state.activeConversationId != null) {
      await _prefs.setString(_activeIdKey, state.activeConversationId!);
    }
  }

  void newChat() {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final newConv = ConversationModel(
      id: id,
      title: 'New Chat',
      messages: [],
      updatedAt: DateTime.now(),
    );
    state = state.copyWith(
      conversations: [newConv, ...state.conversations],
      activeConversationId: id,
    );
    _save();
  }

  void switchConversation(String id) {
    state = state.copyWith(activeConversationId: id);
    _save();
  }

  void deleteConversation(String id) {
    final newList = state.conversations.where((c) => c.id != id).toList();
    String? nextId = state.activeConversationId;
    if (nextId == id) {
      nextId = newList.isNotEmpty ? newList.first.id : null;
    }
    state = state.copyWith(conversations: newList, activeConversationId: nextId);
    _save();
  }

  void toggleTts() {
    state = state.copyWith(isTtsEnabled: !state.isTtsEnabled);
    if (!state.isTtsEnabled) _ttsService.stop();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    
    if (state.activeConversationId == null) {
      newChat();
    }

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      sender: MessageSender.user,
      timestamp: DateTime.now(),
    );

    _updateActiveConversationWith(userMessage);
    state = state.copyWith(isTyping: true);

    if (_apiKey == null || _apiKey!.isEmpty) {
       _addAiMessage("Please set your Gemini API key in Secure AI settings.");
       return;
    }

    try {
      final aiService = AiService(
        _apiKey!, 
        userName: _profile.user?.fullName ?? 'User',
        aiProfile: _profile.ai ?? AiProfile(fullName: 'Zervis AI', nickname: 'AI', gender: 'Female', nature: 'Friend'),
        tasks: _ref.read(taskProvider),
      );
      final response = await aiService.sendMessage(text);
      if (response == "SERVICE_OVERLOADED") {
        final userName = _profile.user?.fullName ?? 'User';
        await _addAiMessage("Hello, $userName, I am facing too much demand right now. Try later or watch an ad.");
      } else {
        await _addAiMessage(response);
      }
    } catch (e) {
      await _addAiMessage("Error: ${e.toString()}");
    }
  }

  Future<void> _addAiMessage(String rawText) async {
    // Parse for TASK: suggestion
    String cleanText = rawText;
    String? suggestedTask;
    
    if (rawText.contains('TASK:')) {
      final parts = rawText.split('TASK:');
      cleanText = parts[0].trim();
      suggestedTask = parts[1].trim().replaceAll('[', '').replaceAll(']', '');
    }

    final aiMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: cleanText,
      sender: MessageSender.ai,
      timestamp: DateTime.now(),
      suggestedTask: suggestedTask,
    );
    
    _updateActiveConversationWith(aiMessage);
    
    if (state.isTtsEnabled) {
      // CRITICAL: Set isTyping:false AND isTalking:true in ONE update.
      // Two separate updates create an intermediate {isTyping:false, isTalking:false}
      // state that incorrectly triggers the fallback listener and restarts mic mid-TTS.
      state = state.copyWith(isTyping: false, isTalking: true);
      await _ttsService.speak(cleanText);
      state = state.copyWith(isTalking: false);
      print("DEBUG ChatProvider: TTS done. isTalking set to false.");
    } else {
      state = state.copyWith(isTyping: false);
    }
  }

  void _updateActiveConversationWith(ChatMessage message) {
    final activeId = state.activeConversationId;
    if (activeId == null) return;

    final updatedConversations = state.conversations.map((c) {
      if (c.id == activeId) {
        // Update title if it's the first user message
        String newTitle = c.title;
        if (c.messages.isEmpty && message.sender == MessageSender.user) {
          newTitle = message.text.length > 20 ? '${message.text.substring(0, 20)}...' : message.text;
        }
        return ConversationModel(
          id: c.id,
          title: newTitle,
          messages: [...c.messages, message],
          updatedAt: DateTime.now(),
        );
      }
      return c;
    }).toList();

    state = state.copyWith(conversations: updatedConversations);
    _save();
  }

  void createSuggestedTask(String messageId, String title) {
    final task = TaskModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: title,
      date: DateTime.now(),
      content: 'Created from Zervis AI conversation',
    );
    _ref.read(taskProvider.notifier).addTask(task);

    // Mark message as accepted
    final activeId = state.activeConversationId;
    if (activeId == null) return;

    final updatedConversations = state.conversations.map((c) {
      if (c.id == activeId) {
        final updatedMessages = c.messages.map((m) {
          if (m.id == messageId) {
            return m.copyWith(isSuggestionAccepted: true);
          }
          return m;
        }).toList();
        return ConversationModel(
          id: c.id,
          title: c.title,
          messages: updatedMessages,
          updatedAt: DateTime.now(),
        );
      }
      return c;
    }).toList();

    state = state.copyWith(conversations: updatedConversations);
    _save();
  }

  void stopTts() => _ttsService.stop();
}
