import 'package:speech_to_text/speech_to_text.dart';

class SttService {
  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;

  Future<bool> initialize() async {
    print("DEBUG SttService: initialize() called");
    if (!_isInitialized) {
      print("DEBUG SttService: Requesting initialization from speech_to_text...");
      _isInitialized = await _speechToText.initialize(
        onError: (val) => print('DEBUG SttService onError: $val'),
        onStatus: (val) => print('DEBUG SttService onStatus: $val'),
      );
      print("DEBUG SttService: Initialization complete. Success = $_isInitialized");
    } else {
      print("DEBUG SttService: Already initialized");
    }
    return _isInitialized;
  }

  Future<void> startListening(Function(String) onResult) async {
    print("DEBUG SttService: startListening() called");
    if (!_isInitialized) {
      print("DEBUG SttService: Not initialized yet, trying to initialize now...");
      bool init = await initialize();
      if (!init) {
        print("DEBUG SttService: Failed to initialize, cannot start listening.");
        return;
      }
    }
    
    print("DEBUG SttService: Calling _speechToText.listen()...");
    await _speechToText.listen(
      onResult: (result) {
        print("DEBUG SttService: onResult callback triggered. Words recognized: '${result.recognizedWords}'");
        onResult(result.recognizedWords);
      },
      listenMode: ListenMode.dictation,
    );
    print("DEBUG SttService: Listen call finished.");
  }

  Future<void> stopListening() async {
    print("DEBUG SttService: stopListening() called");
    await _speechToText.stop();
  }

  bool get isListening => _speechToText.isListening;
}
