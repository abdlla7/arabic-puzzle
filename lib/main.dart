import 'package:flutter/material.dart';
import 'app.dart';
import 'data/word_repository.dart';
import 'services/audio_service.dart';
import 'services/tts_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Bootstrap services ───────────────────────────────────────────────────
  final tts   = TtsService();
  final audio = AudioService();
  final repo  = WordRepository();

  await tts.init();
  await audio.init();

  // ── Launch ───────────────────────────────────────────────────────────────
  runApp(
    ArabicPuzzleApp(
      audioService:   audio,
      ttsService:     tts,
      wordRepository: repo,
    ),
  );
}
