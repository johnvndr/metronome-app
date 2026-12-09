/// Script to generate metronome click sound WAV files.
///
/// Run with: dart run tool/generate_click_sounds.dart
///
/// Generates simple sine-wave based click sounds at different frequencies
/// and envelopes for accent, normal, and subdivision clicks.
library;
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

void main() {
  final outputDir = Directory('assets/sounds');
  if (!outputDir.existsSync()) {
    outputDir.createSync(recursive: true);
  }

  // Generate click sounds — all same frequency and duration, differ only in volume
  generateClick(
    filename: 'assets/sounds/click_accent.wav',
    frequency: 1000,
    duration: 0.012,
    volume: 1.0,
    decay: 200,
  );

  generateClick(
    filename: 'assets/sounds/click_normal.wav',
    frequency: 1000,
    duration: 0.012,
    volume: 0.85,
    decay: 200,
  );

  generateClick(
    filename: 'assets/sounds/click_sub.wav',
    frequency: 1000,
    duration: 0.012,
    volume: 0.7,
    decay: 200,
  );

  print('Generated click sounds in assets/sounds/');
}

void generateClick({
  required String filename,
  required double frequency,
  required double duration,
  required double volume,
  double decay = 80,
}) {
  const sampleRate = 44100;
  final numSamples = (sampleRate * duration).round();
  final samples = Float64List(numSamples);

  for (int i = 0; i < numSamples; i++) {
    final t = i / sampleRate;
    // Sine wave with exponential decay envelope
    final envelope = exp(-t * decay);
    samples[i] = sin(2 * pi * frequency * t) * envelope * volume;
  }

  // Write as 16-bit PCM WAV
  final file = File(filename);
  final byteData = ByteData(44 + numSamples * 2);

  // WAV header
  // "RIFF"
  byteData.setUint8(0, 0x52); // R
  byteData.setUint8(1, 0x49); // I
  byteData.setUint8(2, 0x46); // F
  byteData.setUint8(3, 0x46); // F

  // Chunk size
  byteData.setUint32(4, 36 + numSamples * 2, Endian.little);

  // "WAVE"
  byteData.setUint8(8, 0x57);  // W
  byteData.setUint8(9, 0x41);  // A
  byteData.setUint8(10, 0x56); // V
  byteData.setUint8(11, 0x45); // E

  // "fmt "
  byteData.setUint8(12, 0x66); // f
  byteData.setUint8(13, 0x6D); // m
  byteData.setUint8(14, 0x74); // t
  byteData.setUint8(15, 0x20); // (space)

  // Subchunk1 size (16 for PCM)
  byteData.setUint32(16, 16, Endian.little);
  // Audio format (1 = PCM)
  byteData.setUint16(20, 1, Endian.little);
  // Num channels (1 = mono)
  byteData.setUint16(22, 1, Endian.little);
  // Sample rate
  byteData.setUint32(24, sampleRate, Endian.little);
  // Byte rate
  byteData.setUint32(28, sampleRate * 2, Endian.little);
  // Block align
  byteData.setUint16(32, 2, Endian.little);
  // Bits per sample
  byteData.setUint16(34, 16, Endian.little);

  // "data"
  byteData.setUint8(36, 0x64); // d
  byteData.setUint8(37, 0x61); // a
  byteData.setUint8(38, 0x74); // t
  byteData.setUint8(39, 0x61); // a

  // Subchunk2 size
  byteData.setUint32(40, numSamples * 2, Endian.little);

  // Audio data
  for (int i = 0; i < numSamples; i++) {
    final sample = (samples[i] * 32767).round().clamp(-32768, 32767);
    byteData.setInt16(44 + i * 2, sample, Endian.little);
  }

  file.writeAsBytesSync(byteData.buffer.asUint8List());
}
