import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

import 'emotion_detection_service.dart';

enum VoiceState { idle, listening, processing, speaking }

class VoiceService extends ChangeNotifier {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  VoiceState _state = VoiceState.idle;
  String _recognizedText = '';
  String _responseText = '';
  EmotionResult? _lastEmotion;
  bool _isInitialized = false;
  double _soundLevel = 0.0;

  VoiceState get state => _state;
  String get recognizedText => _recognizedText;
  String get responseText => _responseText;
  EmotionResult? get lastEmotion => _lastEmotion;
  bool get isInitialized => _isInitialized;
  double get soundLevel => _soundLevel;
  bool get isListening => _state == VoiceState.listening;
  bool get isSpeaking => _state == VoiceState.speaking;

  Future<void> initialize() async {
    // Init Speech
    _isInitialized = await _speech.initialize(
      onStatus: _onSpeechStatus,
      onError: _onSpeechError,
    );

    // Init TTS
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);

    _tts.setCompletionHandler(() {
      _setState(VoiceState.idle);
    });

    notifyListeners();
  }

  Future<void> startListening() async {
    if (!_isInitialized || _state == VoiceState.listening) return;

    _recognizedText = '';
    _responseText = '';
    _lastEmotion = null;
    _setState(VoiceState.listening);

    await _speech.listen(
      onResult: (result) {
        _recognizedText = result.recognizedWords;
        notifyListeners();

        if (result.finalResult) {
          stopListening();
        }
      },
      onSoundLevelChange: (level) {
        _soundLevel = level.clamp(0.0, 10.0);
        notifyListeners();
      },
      listenOptions: stt.SpeechListenOptions(
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        localeId: 'en_US',
        cancelOnError: true,
        partialResults: true,
        listenMode: stt.ListenMode.dictation,
      ),
    );
  }

  Future<void> stopListening() async {
    await _speech.stop();
    if (_recognizedText.isNotEmpty) {
      _processInput(_recognizedText);
    } else {
      _setState(VoiceState.idle);
    }
  }

  void _processInput(String text) {
    _setState(VoiceState.processing);
    final result = EmotionDetectionService.detect(text);
    _lastEmotion = result;
    _responseText = result.response;
    notifyListeners();
    _speak(result.response);
  }

  Future<void> _speak(String text) async {
    _setState(VoiceState.speaking);
    await _tts.speak(text);
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
    _setState(VoiceState.idle);
  }

  Future<void> speakText(String text) async {
    await _tts.stop();
    await _speak(text);
  }

  void _onSpeechStatus(String status) {
    if (status == 'done' || status == 'notListening') {
      if (_state == VoiceState.listening && _recognizedText.isEmpty) {
        _setState(VoiceState.idle);
      }
    }
  }

  void _onSpeechError(dynamic error) {
    _setState(VoiceState.idle);
  }

  void _setState(VoiceState newState) {
    _state = newState;
    if (newState != VoiceState.listening) _soundLevel = 0.0;
    notifyListeners();
  }

  void clearConversation() {
    _recognizedText = '';
    _responseText = '';
    _lastEmotion = null;
    _setState(VoiceState.idle);
  }

  @override
  void dispose() {
    _speech.cancel();
    _tts.stop();
    super.dispose();
  }
}
