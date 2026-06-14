import 'package:flutter/foundation.dart';
import '../services/voice_service.dart';

class AppProvider extends ChangeNotifier {
  final VoiceService voiceService = VoiceService();
  int _currentIndex = 0;
  bool _initialized = false;

  int get currentIndex => _currentIndex;
  bool get initialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;
    await voiceService.initialize();
    _initialized = true;
    notifyListeners();
  }

  void setIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  @override
  void dispose() {
    voiceService.dispose();
    super.dispose();
  }
}
