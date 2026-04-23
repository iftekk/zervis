import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:zervis/features/options/presentation/screens/options_screen.dart';
import '../widgets/conversations_input_area.dart';
import '../widgets/chat_history_drawer.dart';
import '../providers/chat_provider.dart';
import '../../domain/models/chat_model.dart';

class ConversationsScreen extends ConsumerStatefulWidget {
  const ConversationsScreen({super.key});

  @override
  ConsumerState<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends ConsumerState<ConversationsScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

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
    final chatState = ref.watch(chatProvider);
    final activeConv = chatState.activeConversation;
    final messages = activeConv?.messages ?? [];
    
    // Auto-scroll on new message
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.transparent,
      drawer: const ChatHistoryDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.mainGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => _scaffoldKey.currentState?.openDrawer(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16162E),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.menu, color: AppColors.accentPurple, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              activeConv?.title ?? 'Conversations',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => ref.read(chatProvider.notifier).toggleTts(),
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
                          size: 24
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const OptionsScreen()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(LucideIcons.settings, color: Colors.white, size: 24),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Chat Content
              Expanded(
                child: messages.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      itemCount: messages.length + (chatState.isTyping ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == messages.length) {
                          return _buildTypingIndicator();
                        }
                        final message = messages[index];
                        return _buildChatBubble(message);
                      },
                    ),
              ),
              
              // Input Area
              const ConversationsInputArea(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            LucideIcons.bot,
            size: 80,
            color: AppColors.accentPurple.withOpacity(0.6),
          ),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              "How can I help you organize your life today?",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 24,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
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
                  child: const Icon(Icons.smart_toy_outlined, color: AppColors.accentPurple, size: 20),
                ),
                const SizedBox(width: 12),
              ],
              Flexible(
                child: Container(
                  padding: const EdgeInsets.all(16),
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
                    style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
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
      builder: (context, setState) {
        if (isDismissed) return const SizedBox.shrink();
        final isAlreadyAdded = message.isSuggestionAccepted;
        
        return Padding(
          padding: const EdgeInsets.only(top: 8, left: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSuggestionChip(
                label: isAlreadyAdded ? 'Added to Task' : 'Add to Task: $taskTitle',
                icon: isAlreadyAdded ? Icons.check_circle : Icons.add_circle_outline,
                onTap: isAlreadyAdded ? () {} : () {
                  ref.read(chatProvider.notifier).createSuggestedTask(message.id, taskTitle);
                },
                isPrimary: true,
                isSuccess: isAlreadyAdded,
              ),
              if (!isAlreadyAdded) ...[
                const SizedBox(height: 8),
                _buildSuggestionChip(
                  label: "No, it's okay",
                  icon: Icons.close,
                  onTap: () {
                    setState(() => isDismissed = true);
                  },
                  isPrimary: false,
                ),
              ],
            ],
          ),
        );
      }
    );
  }

  Widget _buildSuggestionChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
            Icon(icon, color: isSuccess ? Colors.greenAccent : Colors.white, size: 16),
            const SizedBox(width: 8),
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
      ).animate(target: isSuccess ? 1 : 0).shimmer(duration: 1.seconds, color: Colors.greenAccent.withOpacity(0.2)),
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
            child: const Icon(LucideIcons.bot, color: AppColors.accentPurple, size: 16),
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
                _buildDot(0),
                const SizedBox(width: 4),
                _buildDot(1),
                const SizedBox(width: 4),
                _buildDot(2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: AppColors.accentPurple,
        shape: BoxShape.circle,
      ),
    ).animate(onPlay: (controller) => controller.repeat())
     .moveY(begin: 0, end: -6, duration: 400.ms, delay: (index * 150).ms, curve: Curves.easeInOut)
     .then()
     .moveY(begin: -6, end: 0, duration: 400.ms, curve: Curves.easeInOut);
  }
}
