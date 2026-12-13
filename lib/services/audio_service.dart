import 'package:audioplayers/audioplayers.dart';

/// All available sound effects.
enum SoundEffect {
  tap,
  correct,
  wrong,
  gameOver,
  levelUp;

  String get _file => switch (this) {
        SoundEffect.tap      => 'tap.mp3',
        SoundEffect.correct  => 'success.mp3',
        SoundEffect.wrong    => 'wrong.mp3',
        SoundEffect.gameOver => 'game_over.mp3',
        SoundEffect.levelUp  => 'level_up.mp3',
      };
}

/// Manages all SFX playback via audioplayers.
///
/// Asset files go in  assets/audio/  (declared in pubspec.yaml).
/// Every play call is try/catch guarded — missing files are silently skipped.
class AudioService {
  final AudioPlayer _player = AudioPlayer();
  bool _muted = false;

  Future<void> init() async {
    await _player.setPlayerMode(PlayerMode.lowLatency);
  }

  bool get muted => _muted;
  void toggleMute() => _muted = !_muted;

  /// Play a sound effect. Returns immediately if muted or file is missing.
  Future<void> play(SoundEffect effect) async {
    if (_muted) return;
    try {
      await _player.play(AssetSource('audio/${effect._file}'));
    } catch (_) {
      // File missing or platform not supported — fail silently.
    }
  }

  Future<void> dispose() async => _player.dispose();
}
