import 'package:flutter_tts/flutter_tts.dart';

/// Wraps FlutterTts with Arabic-tuned defaults.
/// Inject this as a singleton and call [init] before first use.
class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> init() async {
    await _tts.setLanguage('ar-SA');
    await _tts.setSpeechRate(0.42);
    await _tts.setPitch(1.1);
    await _tts.setVolume(1.0);
    _ready = true;
  }

  /// Speak [text] in Arabic. Silently no-ops if not yet initialized.
  Future<void> speak(String text) async {
    if (!_ready) return;
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stop() async => _tts.stop();

  Future<void> dispose() async => _tts.stop();
}
