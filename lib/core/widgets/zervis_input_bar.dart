import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../../features/conversations/presentation/providers/chat_provider.dart';
import '../../features/conversations/presentation/screens/voice_input_screen.dart';
import '../../features/navigation/main_navigation_scaffold.dart';
import '../../features/onboarding/presentation/providers/profile_provider.dart';

class ZervisInputBar extends ConsumerStatefulWidget {
  const ZervisInputBar({super.key});

  @override
  ConsumerState<ZervisInputBar> createState() => _ZervisInputBarState();
}

class _ZervisInputBarState extends ConsumerState<ZervisInputBar> {
  final TextEditingController _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final has = _controller.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    // Send to INBOX database (separate from Conversations tab)
    ref.read(inboxProvider.notifier).sendMessage(text);
    // Navigate to Inbox tab (index 1)
    ref.read(navIndexProvider.notifier).state = 1;
  }

  void _openVoice() {
    final aiName = ref.read(profileProvider).ai?.nickname ?? 'Zervis';
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => VoiceInputScreen(aiName: aiName),
      ),
    ).then((_) {
      // After returning from voice, switch to Inbox to show AI response
      ref.read(navIndexProvider.notifier).state = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF16162E),
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(
                hintText: 'Tell Zervis AI...',
                hintStyle: TextStyle(
                  color: AppColors.textSecondary.withOpacity(0.5),
                  fontSize: 15,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Mic / Send button — toggles based on whether text is entered
          GestureDetector(
            onTap: _hasText ? _send : _openVoice,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.accentPurple,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentPurple.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  _hasText ? Icons.send_rounded : LucideIcons.mic,
                  key: ValueKey(_hasText),
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
