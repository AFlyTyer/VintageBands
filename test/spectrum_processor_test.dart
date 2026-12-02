import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:vintage_bands/services/spectrum_processor.dart';

void main() {
  test('places a 1 kHz tone in the matching spectrum band', () {
    final samples = List<double>.generate(
      SpectrumProcessor.frameSize,
      (index) =>
          0.5 * sin(2 * pi * 1000 * index / SpectrumProcessor.sampleRate),
    );

    final frame = SpectrumProcessor().process(samples);

    expect(frame.bands[7], greaterThan(0.8));
    expect(frame.inputDbfs, inInclusiveRange(-10.0, -8.0));
  });

  test('reports silence at the display floor', () {
    final frame = SpectrumProcessor().process(
      List<double>.filled(SpectrumProcessor.frameSize, 0),
    );

    expect(frame.bands.every((level) => level == 0), isTrue);
    expect(frame.inputDbfs, -60);
  });
}
