import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/microphone_analyzer.dart';
import '../services/spectrum_processor.dart';
import '../theme/alpine_theme.dart';
import '../widgets/analyzer_band.dart';
import '../widgets/display_panel.dart';
import '../widgets/rgb_spectrum_display.dart';
import '../widgets/vu_meter.dart';

class AnalyzerScreen extends StatefulWidget {
  const AnalyzerScreen({super.key});

  @override
  State<AnalyzerScreen> createState() => _AnalyzerScreenState();
}

class _AnalyzerScreenState extends State<AnalyzerScreen>
    with WidgetsBindingObserver {
  final analyzer = MicrophoneAnalyzer();
  final frequencies = const [
    '50',
    '80',
    '125',
    '200',
    '315',
    '500',
    '800',
    '1K',
    '2K',
    '3K',
    '5K',
    '8K',
    '12K',
  ];

  StreamSubscription<SpectrumFrame>? _frameSubscription;
  List<double> _levels = List.filled(SpectrumProcessor.frequencies.length, 0);
  double _inputDbfs = -60;
  bool _isListening = false;
  bool _isStarting = false;
  bool _showRgbVisualizer = true;
  String? _microphoneError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _isListening) {
      unawaited(_stopListening());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_frameSubscription?.cancel() ?? Future<void>.value());
    unawaited(analyzer.dispose());
    super.dispose();
  }

  Future<void> _startListening() async {
    setState(() {
      _isStarting = true;
      _microphoneError = null;
    });

    try {
      await analyzer.start();
      if (!mounted) {
        await analyzer.stop();
        return;
      }

      _frameSubscription = analyzer.stream.listen(
        (frame) {
          if (!mounted) return;
          setState(() {
            _levels = frame.bands;
            _inputDbfs = frame.inputDbfs;
          });
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!mounted) return;
          setState(() {
            _microphoneError = 'Microphone stream error: $error';
          });
        },
      );
      setState(() => _isListening = true);
    } on StateError catch (error) {
      if (mounted) {
        setState(() => _microphoneError = error.message);
      }
    } on PlatformException catch (error) {
      if (mounted) {
        setState(
          () => _microphoneError =
              error.message ?? 'Could not start the microphone.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isStarting = false);
      }
    }
  }

  Future<void> _stopListening() async {
    await _frameSubscription?.cancel();
    _frameSubscription = null;

    try {
      await analyzer.stop();
      if (mounted) {
        setState(() {
          _isListening = false;
          _levels = List.filled(SpectrumProcessor.frequencies.length, 0);
          _inputDbfs = -60;
          _microphoneError = null;
        });
      }
    } on PlatformException catch (error) {
      if (mounted) {
        setState(
          () => _microphoneError =
              error.message ?? 'Could not stop the microphone.',
        );
      }
    }
  }

  Future<void> _openDisplaySettings() {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AlpineTheme.panel,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, updateSheet) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'DISPLAY SETTINGS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close display settings',
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: _showRgbVisualizer,
                      title: const Text('Add RGB spectrum display'),
                      subtitle: const Text(
                        'Keep the current display and show a colorful spectrum below it.',
                      ),
                      onChanged: (enabled) {
                        setState(() => _showRgbVisualizer = enabled);
                        updateSheet(() {});
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFrequencyResponsePanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      decoration: BoxDecoration(
        color: AlpineTheme.panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AlpineTheme.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                'FREQUENCY RESPONSE',
                style: TextStyle(
                  color: AlpineTheme.silver,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
              const Spacer(),
              Text(
                '${frequencies.length} BAND',
                style: const TextStyle(
                  color: AlpineTheme.muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(frequencies.length, (index) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.5),
                    child: Column(
                      children: [
                        Expanded(
                          child: AnalyzerBand(level: _levels[index]),
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            frequencies[index],
                            style: const TextStyle(
                              color: AlpineTheme.silver,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meterLevel = ((_inputDbfs + 60) / 60).clamp(0.0, 1.0).toDouble();

    return Scaffold(
      backgroundColor: AlpineTheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AlpineTheme.panelRaised,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AlpineTheme.border),
                    ),
                    child: const Icon(
                      Icons.graphic_eq,
                      color: AlpineTheme.blue,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ALPINE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.4,
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        '3339  •  AUDIO ANALYZER',
                        style: TextStyle(
                          color: AlpineTheme.muted,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: 'Display settings',
                    onPressed: _openDisplaySettings,
                    visualDensity: VisualDensity.compact,
                    constraints:
                        const BoxConstraints.tightFor(width: 36, height: 36),
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.tune_rounded,
                      color: AlpineTheme.silver,
                      size: 20,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _isListening
                          ? AlpineTheme.greenDim
                          : AlpineTheme.panelRaised,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.circle,
                          color: _isListening
                              ? AlpineTheme.green
                              : AlpineTheme.muted,
                          size: 7,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _isListening ? 'LIVE' : 'MIC OFF',
                          style: TextStyle(
                            color: _isListening
                                ? AlpineTheme.green
                                : AlpineTheme.muted,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const DisplayPanel(text: 'SPECTRUM ANALYZER'),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isStarting
                      ? null
                      : _isListening
                          ? _stopListening
                          : _startListening,
                  icon: Icon(
                    _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                  ),
                  label: Text(
                    _isStarting
                        ? 'REQUESTING MICROPHONE...'
                        : _isListening
                            ? 'STOP LISTENING'
                            : 'START LISTENING',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: _isListening
                        ? AlpineTheme.panelRaised
                        : AlpineTheme.blue,
                    foregroundColor:
                        _isListening ? Colors.white : AlpineTheme.background,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (_microphoneError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _microphoneError!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AlpineTheme.amber,
                    fontSize: 11,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                decoration: BoxDecoration(
                  color: AlpineTheme.panel,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AlpineTheme.border),
                ),
                child: VuMeter(level: meterLevel, label: 'IN'),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _showRgbVisualizer
                    ? Column(
                        children: [
                          Expanded(
                            flex: 5,
                            child: _buildFrequencyResponsePanel(),
                          ),
                          const SizedBox(height: 10),
                          Expanded(
                            flex: 4,
                            child: RgbSpectrumDisplay(
                              levels: _levels,
                              frequencies: frequencies,
                            ),
                          ),
                        ],
                      )
                    : _buildFrequencyResponsePanel(),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AlpineTheme.panelRaised, AlpineTheme.panel],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AlpineTheme.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.mic_none_rounded,
                      color: AlpineTheme.blue,
                      size: 19,
                    ),
                    const SizedBox(width: 9),
                    const Text(
                      'INPUT',
                      style: TextStyle(
                        color: AlpineTheme.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _isListening ? _inputDbfs.toStringAsFixed(1) : '--.-',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'dBFS',
                      style: TextStyle(
                        color: AlpineTheme.green,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
