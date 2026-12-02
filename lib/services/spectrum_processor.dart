import 'dart:math';

import 'package:fftea/fftea.dart';

class SpectrumFrame {
  final List<double> bands;
  final double inputDbfs;

  const SpectrumFrame({
    required this.bands,
    required this.inputDbfs,
  });
}

class SpectrumProcessor {
  static const sampleRate = 44100;
  static const frameSize = 2048;
  static const frequencies = [
    50.0,
    80.0,
    125.0,
    200.0,
    315.0,
    500.0,
    800.0,
    1000.0,
    2000.0,
    3000.0,
    5000.0,
    8000.0,
    12000.0,
  ];

  final FFT _fft = FFT(frameSize);

  SpectrumFrame process(List<double> samples) {
    if (samples.length != frameSize) {
      throw ArgumentError.value(samples.length, 'samples.length');
    }

    var sumOfSquares = 0.0;
    final windowed = List<double>.generate(frameSize, (index) {
      final sample = samples[index];
      sumOfSquares += sample * sample;
      final window = 0.5 - 0.5 * cos(2 * pi * index / (frameSize - 1));
      return sample * window;
    }, growable: false);

    final magnitudes = _fft.realFft(windowed).discardConjugates().magnitudes();
    final bandLevels = List<double>.generate(frequencies.length, (index) {
      final center = frequencies[index];
      final lower = index == 0
          ? center / sqrt(frequencies[1] / center)
          : sqrt(frequencies[index - 1] * center);
      final upper = index == frequencies.length - 1
          ? center * sqrt(center / frequencies[index - 1])
          : sqrt(center * frequencies[index + 1]);
      final firstBin = max(1, (lower * frameSize / sampleRate).ceil());
      final lastBin = min(
        magnitudes.length - 1,
        (upper * frameSize / sampleRate).floor(),
      );

      var peak = 0.0;
      for (var bin = firstBin; bin <= lastBin; bin++) {
        peak = max(peak, magnitudes[bin]);
      }

      final amplitude = peak * 4 / frameSize;
      final dbfs = 20 * log(max(amplitude, 1e-8)) / ln10;
      return ((dbfs + 60) / 60).clamp(0.0, 1.0).toDouble();
    }, growable: false);

    final rms = sqrt(sumOfSquares / frameSize);
    final inputDbfs =
        (20 * log(max(rms, 1e-8)) / ln10).clamp(-60.0, 0.0).toDouble();

    return SpectrumFrame(
      bands: List.unmodifiable(bandLevels),
      inputDbfs: inputDbfs,
    );
  }
}
