import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../conversations/presentation/providers/chat_provider.dart'; // for inboxProvider
import '../../../conversations/presentation/screens/voice_input_screen.dart';

class InboxInputArea extends ConsumerStatefulWidget {
  final String aiName;
  const InboxInputArea({super.key, required this.aiName});

  @override
  ConsumerState<InboxInputArea> createState() => _InboxInputAreaState();
}

class _InboxInputAreaState extends ConsumerState<InboxInputArea> {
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
    ref.read(inboxProvider.notifier).sendMessage(text); // ← inbox database
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
          // Text field
          TextField(
            controller: _controller,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _send(),
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Message ${widget.aiName}...',
              hintStyle: TextStyle(
                color: AppColors.textSecondary.withOpacity(0.5),
                fontSize: 16,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 8),
          // Action Row
          Row(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.add, color: AppColors.textSecondary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {},
                icon: const Icon(LucideIcons.image, color: AppColors.textSecondary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const Spacer(),
              // Mic button (voice input)
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    fullscreenDialog: true,
                    builder: (_) => VoiceInputScreen(aiName: widget.aiName),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(LucideIcons.mic, color: AppColors.textSecondary, size: 20),
                ),
              ),
              const SizedBox(width: 10),
              // Send / Sparkle button
              GestureDetector(
                onTap: _hasText ? _send : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _hasText
                        ? AppColors.accentPurple
                        : Colors.white.withOpacity(0.05),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _hasText ? Colors.transparent : Colors.white10,
                    ),
                  ),
                  child: Icon(
                    _hasText ? Icons.send_rounded : LucideIcons.sparkles,
                    color: _hasText ? Colors.white : Colors.white54,
                    size: 22,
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
