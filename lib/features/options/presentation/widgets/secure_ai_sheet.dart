import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/api_key_provider.dart';

class SecureAiSheet extends ConsumerStatefulWidget {
  const SecureAiSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SecureAiSheet(),
    );
  }

  @override
  ConsumerState<SecureAiSheet> createState() => _SecureAiSheetState();
}

class _SecureAiSheetState extends ConsumerState<SecureAiSheet> {
  final _controller = TextEditingController();
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill with existing key if set
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final existing = ref.read(apiKeyProvider).apiKey;
      if (existing != null && existing.isNotEmpty) {
        _controller.text = existing;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _saveKey() async {
    final key = _controller.text.trim();
    if (key.isEmpty) return;

    await ref.read(apiKeyProvider.notifier).saveKey(key);
    setState(() => _saved = true);

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) Navigator.pop(context);
    });
  }

  void _clearKey() async {
    await ref.read(apiKeyProvider.notifier).clearKey();
    _controller.clear();
    setState(() => _saved = false);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0D0D24),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header row
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00BCD4).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.lock_outline, color: Color(0xFF00BCD4), size: 26),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Text(
                    'Secure AI',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, color: Colors.white54, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Description
            Align(
              alignment: Alignment.centerLeft,
              child: RichText(
                text: const TextSpan(
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.6),
                  children: [
                    TextSpan(text: 'By default, Zervis uses a shared API key. For maximum privacy and reliability, you can provide your own '),
                    TextSpan(
                      text: 'Gemini API Key',
                      style: TextStyle(color: Color(0xFF00BCD4), fontWeight: FontWeight.w600),
                    ),
                    TextSpan(text: '. This key will be stored locally on your device.'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Label
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'GEMINI API KEY',
                style: TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Input field
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF16162E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: TextField(
                controller: _controller,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                obscureText: true,
                decoration: InputDecoration(
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 12),
                    child: Icon(Icons.vpn_key_outlined, color: AppColors.textTertiary.withOpacity(0.5), size: 22),
                  ),
                  prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                  hintText: 'Paste your API key here...',
                  hintStyle: TextStyle(color: AppColors.textTertiary.withOpacity(0.5), fontSize: 15),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Save button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _saved ? null : _saveKey,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _saved ? const Color(0xFF22C55E) : const Color(0xFF00BCD4),
                  disabledBackgroundColor: const Color(0xFF22C55E),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: Text(
                  _saved ? '✓ Key Saved!' : 'Save API Key',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Clear link
            GestureDetector(
              onTap: _clearKey,
              child: const Text(
                'Clear and use default key',
                style: TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Footer
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: RichText(
                textAlign: TextAlign.center,
                text: const TextSpan(
                  style: TextStyle(color: AppColors.textTertiary, fontSize: 12, height: 1.5),
                  children: [
                    TextSpan(text: "Don't have a key? You can get one for free at\n"),
                    TextSpan(
                      text: 'aistudio.google.com',
                      style: TextStyle(color: Color(0xFF00BCD4), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
