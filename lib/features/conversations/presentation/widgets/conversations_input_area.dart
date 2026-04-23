import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import 'mode_selector.dart';
import '../providers/chat_provider.dart';
import '../../../onboarding/presentation/providers/profile_provider.dart';
import '../screens/voice_input_screen.dart';

class ConversationsInputArea extends ConsumerStatefulWidget {
  const ConversationsInputArea({super.key});

  @override
  ConsumerState<ConversationsInputArea> createState() => _ConversationsInputAreaState();
}

class _ConversationsInputAreaState extends ConsumerState<ConversationsInputArea> {
  final TextEditingController _controller = TextEditingController();
  String _currentMode = 'Standard';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      ref.read(chatProvider.notifier).sendMessage(text);
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF16162E),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            style: const TextStyle(color: Colors.white),
            onSubmitted: (_) => _handleSend(),
            decoration: InputDecoration(
              hintText: 'Ask ${ref.watch(profileProvider).ai?.fullName ?? 'AI'}...',
              hintStyle: TextStyle(
                color: AppColors.textSecondary.withOpacity(0.5),
                fontSize: 18,
              ),
              border: InputBorder.none,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.add, color: AppColors.textSecondary),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(LucideIcons.image, color: AppColors.textSecondary),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: const Text(
                  'Standard',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  final aiName = ref.read(profileProvider).ai?.fullName ?? 'AI';
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => VoiceInputScreen(aiName: aiName),
                      fullscreenDialog: true,
                    ),
                  );
                },
                icon: const Icon(LucideIcons.mic, color: AppColors.textSecondary),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _handleSend,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accentPurple.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accentPurple.withOpacity(0.3)),
                  ),
                  child: const Icon(
                    LucideIcons.sparkles,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
