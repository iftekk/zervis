import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../features/conversations/domain/services/tts_service.dart';
import 'package:zervis/features/navigation/main_navigation_scaffold.dart';
import 'package:zervis/features/onboarding/domain/models/profile_models.dart';
import 'package:zervis/features/onboarding/presentation/providers/profile_provider.dart';

class AiIntroScreen extends ConsumerStatefulWidget {
  final UserProfile userProfile;
  final AiProfile aiProfile;

  const AiIntroScreen({
    super.key,
    required this.userProfile,
    required this.aiProfile,
  });

  @override
  ConsumerState<AiIntroScreen> createState() => _AiIntroScreenState();
}

class _AiIntroScreenState extends ConsumerState<AiIntroScreen> {
  String _displayedText = "";
  late String _fullText;
  int _charIndex = 0;
  final TtsService _ttsService = TtsService();

  @override
  void initState() {
    super.initState();
    _fullText = "Hi ${widget.userProfile.nickname}, I'm ${widget.aiProfile.nickname}.\n\n"
        "Thank you so much for bringing me into this planet Earth. I am very grateful to you, I will be a friend of yours who's ready to help you in every step of your life.";
    _startTyping();
    _speakIntro();
  }

  void _speakIntro() async {
    // Set gender-appropriate voice, then speak
    await _ttsService.setVoiceForGender(widget.aiProfile.gender);
    await _ttsService.speak(_fullText.replaceAll('\n', ' '));
  }

  @override
  void dispose() {
    _ttsService.stop();
    super.dispose();
  }

  void _startTyping() {
    Future.doWhile(() async {
      if (_charIndex < _fullText.length) {
        await Future.delayed(const Duration(milliseconds: 30));
        if (mounted) {
          setState(() {
            _displayedText += _fullText[_charIndex];
            _charIndex++;
          });
        }
        return true;
      }
      return false;
    });
  }

  Future<void> _completeOnboarding(BuildContext context, {int initialTab = 0}) async {
    _ttsService.stop(); // Stop TTS when user proceeds
    final notifier = ref.read(profileProvider.notifier);
    await notifier.saveUserProfile(widget.userProfile);
    await notifier.saveAiProfile(widget.aiProfile);
    
    if (context.mounted) {
        if (initialTab != 0) {
            ref.read(navIndexProvider.notifier).state = initialTab;
        }
        Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const MainNavigationScaffold()),
            (route) => false,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F23),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 40),
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.5,
            colors: [
              Color(0xFF1A1A3F),
              Color(0xFF0F0F23),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Text(
              _displayedText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                height: 1.6,
                fontWeight: FontWeight.w400,
              ),
            ),
            const Spacer(),
            
            // Proceed Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                onPressed: () => _completeOnboarding(context, initialTab: 0),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text('Proceed', style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 16),
            
            // Talk Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => _completeOnboarding(context, initialTab: 1), // 1 is Inbox
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8A2BE2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: Text('Talk with ${widget.aiProfile.nickname}', style: const TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}
