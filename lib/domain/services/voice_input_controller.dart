import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/voice.dart';

enum VoicePhase { idle, permission, recording, transcribing, failed }

enum VoiceFailure { permission, settings, capture, transcription }

typedef VoiceTranscriber =
    Future<String> Function(VoiceClip clip, Future<void> cancel);

/// Dictation never sends a chat message. It supplies editable text to a composer.
class VoiceInputController extends ChangeNotifier {
  VoiceInputController({
    required this.recorder,
    required this.transcribe,
    required this.onText,
  });
  final VoiceRecorder recorder;
  final VoiceTranscriber transcribe;
  final ValueChanged<String> onText;
  VoicePhase phase = VoicePhase.idle;
  VoiceFailure? failure;
  Duration elapsed = Duration.zero;
  final levels = <double>[];
  StreamSubscription<VoiceSample>? _subscription;
  String? _id;
  VoiceClip? _retryClip;
  Completer<void>? _abort;
  int _generation = 0;
  bool _disposed = false;
  bool get busy => phase != VoicePhase.idle && phase != VoicePhase.failed;
  bool get canRetry => phase == VoicePhase.failed && _retryClip != null;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  bool _current(int epoch) => !_disposed && epoch == _generation;

  Future<void> start() async {
    if (busy || _disposed || !recorder.supported) return;
    final epoch = ++_generation;
    _retryClip?.clear();
    _retryClip = null;
    levels.clear();
    elapsed = Duration.zero;
    failure = null;
    phase = VoicePhase.permission;
    _notify();
    try {
      final permission = await recorder.requestPermission();
      if (!_current(epoch)) return;
      if (!permission.granted) {
        failure = permission.settingsRequired
            ? VoiceFailure.settings
            : VoiceFailure.permission;
        phase = VoicePhase.failed;
        _notify();
        return;
      }
      await _subscription?.cancel();
      if (!_current(epoch)) return;
      _subscription = recorder.samples.listen(
        _sample,
        onError: (Object _) {
          if (_current(epoch)) {
            unawaited(_captureFailed(epoch));
          }
        },
      );
      final id = await recorder.start();
      if (!_current(epoch)) {
        await recorder.cancel(id);
        return;
      }
      _id = id;
      phase = VoicePhase.recording;
      _notify();
    } catch (_) {
      if (!_current(epoch)) return;
      await _captureFailed(epoch);
    }
  }

  void _sample(VoiceSample sample) {
    if (_disposed || sample.id != _id || phase != VoicePhase.recording) return;
    switch (sample.type) {
      case 'level':
        elapsed = sample.elapsed;
        // Measured peak only. Silence stays flat; no synthetic animation.
        levels.add(math.sqrt(sample.peak.clamp(0, 32767) / 32767));
        if (levels.length > 48) levels.removeAt(0);
        _notify();
      case 'limit':
        unawaited(stop());
      case 'cancelled':
        unawaited(_captureFailed(_generation));
    }
  }

  Future<void> _captureFailed(int epoch) async {
    if (!_current(epoch)) return;
    final id = _id;
    _id = null;
    if (id != null) {
      try {
        await recorder.cancel(id);
      } catch (_) {}
    }
    if (!_current(epoch)) return;
    failure = VoiceFailure.capture;
    phase = VoicePhase.failed;
    _notify();
  }

  Future<void> stop() async {
    final id = _id;
    if (phase != VoicePhase.recording || id == null) return;
    final epoch = _generation;
    _id = null;
    phase = VoicePhase.transcribing;
    _notify();
    try {
      final clip = await recorder.stop(id);
      if (!_current(epoch)) {
        clip.clear();
        return;
      }
      if (clip.bytes.isEmpty || clip.bytes.length > 24 * 1024 * 1024) {
        clip.clear();
        throw const FormatException('Invalid audio');
      }
      _retryClip = clip;
      await _transcribe(epoch, clip);
    } catch (_) {
      if (!_current(epoch)) return;
      failure = VoiceFailure.capture;
      phase = VoicePhase.failed;
      _notify();
    }
  }

  Future<void> retry() async {
    final clip = _retryClip;
    if (!canRetry || clip == null || _disposed) return;
    await _transcribe(_generation, clip);
  }

  Future<void> _transcribe(int epoch, VoiceClip clip) async {
    phase = VoicePhase.transcribing;
    failure = null;
    _notify();
    final abort = Completer<void>();
    _abort = abort;
    try {
      final text = (await transcribe(clip, abort.future)).trim();
      if (!_current(epoch)) return;
      if (text.isEmpty) throw const FormatException('No speech');
      _retryClip = null;
      phase = VoicePhase.idle;
      onText(text);
    } catch (_) {
      if (!_current(epoch)) return;
      phase = VoicePhase.failed;
      failure = VoiceFailure.transcription;
    } finally {
      if (identical(_abort, abort)) _abort = null;
      // Do not mutate bytes while an aborted multipart upload still reads them.
      if (!_current(epoch) || !identical(_retryClip, clip)) clip.clear();
      if (_current(epoch)) _notify();
    }
  }

  Future<void> cancel() async {
    _generation++;
    final platform = recorder;
    if (platform is PendingVoiceRecorder) {
      (platform as PendingVoiceRecorder).cancelPendingCapture();
    }
    final id = _id;
    _id = null;
    final inFlight = _abort;
    if (inFlight != null && !inFlight.isCompleted) inFlight.complete();
    if (inFlight == null) _retryClip?.clear();
    _retryClip = null;
    phase = VoicePhase.idle;
    failure = null;
    levels.clear();
    elapsed = Duration.zero;
    if (id != null) {
      try {
        await recorder.cancel(id);
      } catch (_) {}
    }
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(cancel());
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
