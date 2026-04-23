import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:zervis/features/options/presentation/screens/options_screen.dart';
import '../../../conversations/presentation/providers/chat_provider.dart';
import '../../../conversations/domain/models/chat_model.dart';
import '../../../conversations/presentation/screens/voice_input_screen.dart';
import '../../../onboarding/presentation/providers/profile_provider.dart';
import '../widgets/inbox_input_area.dart';

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  final ScrollController _scrollController = ScrollController();

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(inboxProvider);  // ← separate inbox database
    final profile = ref.watch(profileProvider);
    final aiName = profile.ai?.nickname ?? 'Zervis';
    final activeConv = chatState.activeConversation;
    final messages = activeConv?.messages ?? [];

    // Auto-scroll on new messages
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.mainGradient),
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, aiName, chatState),
            Expanded(
              child: messages.isEmpty
                  ? _buildEmptyState(aiName)
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      itemCount: messages.length + (chatState.isTyping ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == messages.length) return _buildTypingIndicator();
                        return _buildChatBubble(messages[index]);
                      },
                    ),
            ),
            InboxInputArea(aiName: aiName),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String aiName, ChatState chatState) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.background,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accentPurple, width: 2),
            ),
            child: const Icon(Icons.chat_bubble_outline, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Inbox',
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              ),
              Text(
                aiName,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ],
          ),
          const Spacer(),
          // Mic / Voice
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                fullscreenDialog: true,
                builder: (_) => VoiceInputScreen(aiName: aiName),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mic_none, color: AppColors.textSecondary, size: 22),
            ),
          ),
          const SizedBox(width: 10),
          // TTS toggle
          GestureDetector(
            onTap: () => ref.read(inboxProvider.notifier).toggleTts(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: chatState.isTtsEnabled
                    ? AppColors.accentPurple.withOpacity(0.2)
                    : Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
                border: chatState.isTtsEnabled
                    ? Border.all(color: AppColors.accentPurple.withOpacity(0.3))
                    : null,
              ),
              child: Icon(
                chatState.isTtsEnabled ? Icons.volume_up : Icons.volume_off_outlined,
                color: chatState.isTtsEnabled ? AppColors.accentPurple : AppColors.textTertiary,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OptionsScreen()),
            ),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.settings, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String aiName) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.bot, size: 72, color: AppColors.accentPurple.withOpacity(0.5)),
          const SizedBox(height: 24),
          Text(
            'Hey! I\'m $aiName.\nHow can I help you today?',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 22,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(ChatMessage message) {
    final isAi = message.sender == MessageSender.ai;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: isAi ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: isAi ? MainAxisAlignment.start : MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isAi) ...[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.accentPurple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.smart_toy_outlined, color: AppColors.accentPurple, size: 18),
                ),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isAi ? const Color(0xFF1E1E3F) : AppColors.accentPurple,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(isAi ? 4 : 20),
                      bottomRight: Radius.circular(isAi ? 20 : 4),
                    ),
                  ),
                  child: Text(
                    message.text,
                    style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5),
                  ),
                ),
              ),
            ],
          ),
          if (isAi && message.suggestedTask != null)
            _buildSuggestionBubble(message),
        ],
      ),
    );
  }

  Widget _buildSuggestionBubble(ChatMessage message) {
    bool isDismissed = false;
    final taskTitle = message.suggestedTask!;
    return StatefulBuilder(
      builder: (context, setLocal) {
        if (isDismissed) return const SizedBox.shrink();
        final isAlreadyAdded = message.isSuggestionAccepted;
        return Padding(
          padding: const EdgeInsets.only(top: 8, left: 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildChip(
                  label: isAlreadyAdded ? 'Added to Task' : 'Add to Task: $taskTitle',
                  icon: isAlreadyAdded ? Icons.check_circle : Icons.add_circle_outline,
                  onTap: isAlreadyAdded
                      ? () {}
                      : () => ref.read(inboxProvider.notifier).createSuggestedTask(message.id, taskTitle),
                isPrimary: true,
                isSuccess: isAlreadyAdded,
              ),
              if (!isAlreadyAdded) ...[
                const SizedBox(height: 6),
                _buildChip(
                  label: "No, it's okay",
                  icon: Icons.close,
                  onTap: () => setLocal(() => isDismissed = true),
                  isPrimary: false,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildChip({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required bool isPrimary,
    bool isSuccess = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSuccess
              ? Colors.green.withOpacity(0.2)
              : (isPrimary ? Colors.white.withOpacity(0.1) : Colors.transparent),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSuccess
                ? Colors.green.withOpacity(0.5)
                : (isPrimary ? Colors.white.withOpacity(0.3) : Colors.white10),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isSuccess ? Colors.greenAccent : Colors.white, size: 15),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: isSuccess ? Colors.greenAccent : Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ).animate(target: isSuccess ? 1 : 0)
       .shimmer(duration: 1.seconds, color: Colors.greenAccent.withOpacity(0.2)),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.accentPurple.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(LucideIcons.bot, color: AppColors.accentPurple, size: 14),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF16162E),
              borderRadius: BorderRadius.circular(20).copyWith(topLeft: Radius.zero),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dot(0), const SizedBox(width: 4),
                _dot(1), const SizedBox(width: 4),
                _dot(2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(int i) {
    return Container(
      width: 6, height: 6,
      decoration: const BoxDecoration(color: AppColors.accentPurple, shape: BoxShape.circle),
    ).animate(onPlay: (c) => c.repeat())
     .moveY(begin: 0, end: -6, duration: 400.ms, delay: (i * 150).ms, curve: Curves.easeInOut)
     .then()
     .moveY(begin: -6, end: 0, duration: 400.ms, curve: Curves.easeInOut);
  }
}
