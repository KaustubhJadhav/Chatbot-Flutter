import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class VoiceService {
  final FlutterTts flutterTts = FlutterTts();
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  bool _isInitialized = false;

  // Voice settings
  bool autoPlay = true;
  double speechRate = 1.0;
  String selectedVoice = 'en-US';
  double volume = 1.0;

  Future<void> initialize() async {
    if (!_isInitialized) {
      // Initialize text to speech
      await flutterTts.setLanguage("en-US");
      await flutterTts.setSpeechRate(speechRate);
      await flutterTts.setVolume(volume);
      
      // Initialize speech to text
      _isInitialized = await _speechToText.initialize(
        onError: (error) => print('Speech recognition error: $error'),
        debugLogging: true,
      );
    }
  }

  Future<void> speak(String text) async {
    if (autoPlay) {
      await flutterTts.speak(text);
    }
  }

  Future<void> stop() async {
    await flutterTts.stop();
  }

  Future<void> startListening(Function(String) onResult) async {
    if (_isInitialized) {
      await _speechToText.listen(
        onResult: (result) {
          if (result.finalResult) {
            onResult(result.recognizedWords);
          }
        },
        localeId: selectedVoice,
      );
    }
  }

  Future<void> stopListening() async {
    await _speechToText.stop();
  }

  bool get isListening => _speechToText.isListening;

  void updateSettings({
    bool? autoPlay,
    double? speechRate,
    String? voice,
    double? volume,
  }) async {
    if (autoPlay != null) this.autoPlay = autoPlay;
    if (speechRate != null) {
      this.speechRate = speechRate;
      await flutterTts.setSpeechRate(speechRate);
    }
    if (voice != null) {
      selectedVoice = voice;
      await flutterTts.setLanguage(voice);
    }
    if (volume != null) {
      this.volume = volume;
      await flutterTts.setVolume(volume);
    }
  }
}
