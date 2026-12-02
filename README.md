# VintageBands

A Flutter-based 13-band, real-time audio spectrum analyzer.

## Run

```sh
flutter pub get
flutter run
```

Tap **Start Listening** and allow microphone access when prompted. The app
processes mono 44.1 kHz PCM audio in memory, computes an FFT for each audio
frame, and updates the frequency bands and input meter. Audio is not saved or
sent anywhere.

Use the tune icon beside the microphone status to show or hide the additional
RGB spectrum display. The original segmented frequency display stays available
either way.

Android, iOS, and macOS microphone permissions are declared in their platform
configuration. On web, allow microphone access in the browser and run from
localhost or a secure HTTPS origin.

The input readout is **dBFS** (digital input level), not calibrated **dB SPL**.
Accurate sound-pressure readings require calibration for the specific
microphone and device.
