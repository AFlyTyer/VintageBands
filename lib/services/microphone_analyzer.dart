import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';

import 'spectrum_processor.dart';

class MicrophoneAnalyzer {
  late final AudioRecorder _recorder = AudioRecorder();
  final SpectrumProcessor _processor = SpectrumProcessor();
  final StreamController<SpectrumFrame> _frames =
      StreamController<SpectrumFrame>.broadcast();
  final Float64List _sampleBuffer = Float64List(SpectrumProcessor.frameSize);

  StreamSubscription<Uint8List>? _audioSubscription;
  var _sampleCount = 0;
  int? _pendingByte;
  var _recorderCreated = false;
  var _disposed = false;

  Stream<SpectrumFrame> get stream => _frames.stream;

  Future<void> start() async {
    if (_disposed) {
      throw StateError('The microphone analyzer has been disposed.');
    }
    if (_audioSubscription != null) {
      return;
    }
    _recorderCreated = true;
    if (!await _recorder.hasPermission()) {
      throw StateError('Microphone access was not granted.');
    }

    final audioStream = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: SpectrumProcessor.sampleRate,
        numChannels: 1,
        autoGain: false,
        echoCancel: false,
        noiseSuppress: false,
      ),
    );

    _audioSubscription = audioStream.listen(
      _processAudioChunk,
      onError: (Object error, StackTrace stackTrace) {
        if (!_frames.isClosed) {
          _frames.addError(error, stackTrace);
        }
      },
    );
  }

  void _processAudioChunk(Uint8List bytes) {
    var offset = 0;
    if (_pendingByte != null && bytes.isNotEmpty) {
      _addSample(_pendingByte! | (bytes[offset++] << 8));
      _pendingByte = null;
    }

    for (; offset + 1 < bytes.length; offset += 2) {
      _addSample(bytes[offset] | (bytes[offset + 1] << 8));
    }
    if (offset < bytes.length) {
      _pendingByte = bytes[offset];
    }
  }

  void _addSample(int sample) {
    if (sample >= 0x8000) {
      sample -= 0x10000;
    }

    _sampleBuffer[_sampleCount++] = sample / 32768.0;
    if (_sampleCount == SpectrumProcessor.frameSize) {
      _frames.add(_processor.process(_sampleBuffer));
      _sampleCount = 0;
    }
  }

  Future<void> stop() async {
    await _audioSubscription?.cancel();
    _audioSubscription = null;
    _sampleCount = 0;
    _pendingByte = null;
    if (!_recorderCreated) {
      return;
    }
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
  }

  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    await _audioSubscription?.cancel();
    _audioSubscription = null;
    if (_recorderCreated) {
      await _recorder.dispose();
    }
    await _frames.close();
  }
}
