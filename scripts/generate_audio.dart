// Dart script — run once to create silent placeholder WAV files for testing.
// Replace files in assets/audio/ with real SFX before shipping.
// Usage: dart scripts/generate_audio.dart

import 'dart:io';
import 'dart:typed_data';

// Minimal valid WAV: 44-byte header, 44100 Hz mono 16-bit, 0 samples.
Uint8List _silentWav() {
  final buf = ByteData(44);
  // RIFF
  buf.setUint32(0,  0x46464952, Endian.little); // "RIFF"
  buf.setUint32(4,  36,         Endian.little); // ChunkSize = 36 (no data)
  buf.setUint32(8,  0x45564157, Endian.little); // "WAVE"
  // fmt
  buf.setUint32(12, 0x20746D66, Endian.little); // "fmt "
  buf.setUint32(16, 16,         Endian.little); // SubchunkSize = 16
  buf.setUint16(20, 1,          Endian.little); // PCM
  buf.setUint16(22, 1,          Endian.little); // Mono
  buf.setUint32(24, 44100,      Endian.little); // SampleRate
  buf.setUint32(28, 88200,      Endian.little); // ByteRate
  buf.setUint16(32, 2,          Endian.little); // BlockAlign
  buf.setUint16(34, 16,         Endian.little); // BitsPerSample
  // data
  buf.setUint32(36, 0x61746164, Endian.little); // "data"
  buf.setUint32(40, 0,          Endian.little); // DataSize = 0
  return buf.buffer.asUint8List();
}

void main() {
  const files = [
    'tap.mp3',
    'success.mp3',
    'wrong.mp3',
    'game_over.mp3',
    'level_up.mp3',
  ];
  final dir = Directory('assets/audio');
  if (!dir.existsSync()) dir.createSync(recursive: true);

  final wav = _silentWav();
  for (final name in files) {
    final file = File('${dir.path}/$name');
    if (!file.existsSync()) {
      file.writeAsBytesSync(wav);
      stdout.writeln('Created ${file.path}');
    } else {
      stdout.writeln('Skipped ${file.path} (already exists)');
    }
  }
  stdout.writeln('\nDone! Replace files in assets/audio/ with real SFX.');
}
