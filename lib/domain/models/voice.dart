import 'dart:typed_data';

/// A foreground microphone clip, retained only until dictation finishes.
class VoiceClip {
  VoiceClip({
    required Uint8List bytes,
    required this.name,
    required this.contentType,
    required this.duration,
  }) : bytes = Uint8List.fromList(bytes);
  // Own a mutable buffer: native codec views can be read-only, and cleanup
  // must never mutate or depend on the caller's platform message buffer.
  final Uint8List bytes;
  final String name;
  final String contentType;
  final Duration duration;
  void clear() => bytes.fillRange(0, bytes.length, 0);
}

class VoicePermission {
  const VoicePermission({required this.granted, this.settingsRequired = false});
  final bool granted;
  final bool settingsRequired;
}

class VoiceSample {
  const VoiceSample({
    required this.id,
    required this.type,
    this.peak = 0,
    this.elapsed = Duration.zero,
  });
  final String id;
  final String type;
  final int peak;
  final Duration elapsed;
}

abstract interface class VoiceRecorder {
  bool get supported;
  Stream<VoiceSample> get samples;
  Future<VoicePermission> requestPermission();
  Future<String> start();
  Future<VoiceClip> stop(String id);
  Future<void> cancel(String id);
}

/// A recorder whose permission prompt can resolve after the composer closes.
abstract interface class PendingVoiceRecorder {
  void cancelPendingCapture();
}
