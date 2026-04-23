import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _flutterTts = FlutterTts();

  TtsService() {
    _init();
  }

  void _init() async {
    // awaitSpeakCompletion(true) makes speak() await until TTS engine finishes
    // This is far more reliable than setCompletionHandler on MIUI/Xiaomi devices
    await _flutterTts.awaitSpeakCompletion(true);
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setSpeechRate(0.5);
  }

  Future<void> setVoiceForGender(String gender) async {
    try {
      List<dynamic> voices = await _flutterTts.getVoices;
      final targetGender = gender.toLowerCase();
      
      final englishVoices = voices.where((v) =>
        v['locale'].toString().toLowerCase().contains('en-us') ||
        v['locale'].toString().toLowerCase().contains('en-gb')
      ).toList();

      final pool = englishVoices.isNotEmpty ? englishVoices : voices;

      final voice = pool.firstWhere(
        (v) => v['name'].toString().toLowerCase().contains(targetGender),
        orElse: () => pool.first,
      );
      
      await _flutterTts.setVoice({"name": voice["name"], "locale": voice["locale"]});
    } catch (e) {
      print("DEBUG TtsService: setVoiceForGender error: $e");
    }
  }

  /// Speaks [text] and returns only after TTS fully completes.
  /// [onComplete] is called synchronously after speak() returns.
  Future<void> speak(String text, {VoidCallback? onComplete}) async {
    if (text.isNotEmpty) {
      print("DEBUG TtsService: speak() starting...");
      await _flutterTts.speak(text); // Awaits until TTS is done (awaitSpeakCompletion=true)
      print("DEBUG TtsService: speak() completed.");
    }
    onComplete?.call();
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }
}
