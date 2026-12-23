import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import '../../domain/models/voice.dart';

VoiceRecorder createVoiceRecorder() => BrowserVoiceRecorder();

const _formats = {
  'audio/webm;codecs=opus': ('audio/webm', 'webm'),
  'audio/webm': ('audio/webm', 'webm'),
  'audio/ogg;codecs=opus': ('audio/ogg', 'ogg'),
  'audio/mp4': ('audio/mp4', 'm4a'),
};

extension type _MediaPermission(JSObject _) implements JSObject {
  external JSPromise<web.MediaStream?> then(
    JSFunction success,
    JSFunction failure,
  );
}

class BrowserVoiceRecorder implements VoiceRecorder, PendingVoiceRecorder {
  final _samples = StreamController<VoiceSample>.broadcast();
  final _elapsed = Stopwatch();
  web.MediaStream? _permissionStream;
  _Capture? _capture;
  var _generation = 0;

  String? get _recordingMime {
    if (!web.window.isSecureContext ||
        !globalContext.has('MediaRecorder') ||
        !web.window.navigator.has('mediaDevices')) {
      return null;
    }
    for (final type in _formats.keys) {
      if (web.MediaRecorder.isTypeSupported(type)) return type;
    }
    return null;
  }

  @override
  bool get supported => _recordingMime != null;

  @override
  Stream<VoiceSample> get samples => _samples.stream;

  @override
  Future<VoicePermission> requestPermission() async {
    cancelPendingCapture();
    final generation = _generation;
    final promise = web.window.navigator.mediaDevices.getUserMedia(
      web.MediaStreamConstraints(audio: true.toJS),
    );
    final stream = await _MediaPermission(promise)
        .then(
          ((web.MediaStream stream) => stream).toJS,
          ((web.DOMException error) {
            if (error.name == 'NotAllowedError' ||
                error.name == 'SecurityError') {
              return null;
            }
            throw StateError('Microphone capture unavailable');
          }).toJS,
        )
        .toDart;
    if (stream == null) return const VoicePermission(granted: false);
    if (generation != _generation || web.document.hidden) {
      _release(stream);
      return const VoicePermission(granted: false);
    }
    _permissionStream = stream;
    return const VoicePermission(granted: true);
  }

  @override
  Future<String> start() async {
    final stream = _permissionStream;
    _permissionStream = null;
    if (stream == null) throw StateError('Microphone unavailable');
    final mime = _recordingMime;
    if (mime == null || web.document.hidden) {
      _release(stream);
      throw StateError('Browser recording unavailable');
    }
    try {
      final recorder = web.MediaRecorder(
        stream,
        web.MediaRecorderOptions(mimeType: mime, audioBitsPerSecond: 64000),
      );
      final capture = _Capture(
        'browser-${++_generation}',
        recorder,
        _formats[mime]!,
      );
      _capture = capture;
      recorder.ondataavailable = ((web.Event event) {
        if (!identical(_capture, capture)) return;
        final blob = (event as web.BlobEvent).data;
        if (blob.size == 0) return;
        capture.size += blob.size;
        if (capture.size > 24 * 1024 * 1024) {
          _interrupt(capture);
        } else {
          capture.chunks.add(blob);
        }
      }).toJS;
      recorder.onstop = ((web.Event _) {
        if (!identical(_capture, capture)) return;
        if (capture.stopping) {
          capture.finished.complete(true);
        } else {
          _interrupt(capture);
        }
      }).toJS;
      recorder.onerror = ((web.Event _) => _interrupt(capture)).toJS;
      recorder.start(250);
      _elapsed
        ..reset()
        ..start();
      capture.startMeter();
      capture.timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
        if (web.document.hidden) {
          _interrupt(capture);
        } else {
          _samples.add(
            VoiceSample(
              id: capture.id,
              type: _elapsed.elapsed >= const Duration(minutes: 10)
                  ? 'limit'
                  : 'level',
              elapsed: _elapsed.elapsed,
              peak: capture.peak(),
            ),
          );
        }
      });
      return capture.id;
    } catch (_) {
      final capture = _capture;
      if (capture != null) {
        _close(capture);
      } else {
        _release(stream);
      }
      rethrow;
    }
  }

  @override
  Future<VoiceClip> stop(String id) async {
    final capture = _capture;
    if (capture == null || capture.id != id) {
      throw StateError('Invalid capture');
    }
    final duration = _elapsed.elapsed;
    capture.stopping = true;
    capture.timer?.cancel();
    try {
      capture.recorder.stop();
      _release(capture.recorder.stream);
      final finished = await capture.finished.future.timeout(
        const Duration(seconds: 5),
      );
      if (!finished || capture.chunks.isEmpty) {
        throw const FormatException('Invalid audio');
      }
      final (contentType, extension) = capture.format;
      final blob = web.Blob(capture.chunks.toJS);
      final bytes = (await blob.arrayBuffer().toDart).toDart.asUint8List();
      try {
        if (!identical(_capture, capture)) {
          throw StateError('Cancelled capture');
        }
        return VoiceClip(
          bytes: bytes,
          name: 'dictation.$extension',
          contentType: contentType,
          duration: duration,
        );
      } finally {
        bytes.fillRange(0, bytes.length, 0);
      }
    } finally {
      _close(capture);
    }
  }

  @override
  Future<void> cancel(String id) async {
    final capture = _capture;
    if (capture != null && capture.id == id) _close(capture);
  }

  @override
  void cancelPendingCapture() {
    _generation++;
    final stream = _permissionStream;
    _permissionStream = null;
    if (stream != null) _release(stream);
    final capture = _capture;
    if (capture != null) _close(capture);
  }

  void _interrupt(_Capture capture) {
    if (!identical(_capture, capture)) return;
    _close(capture);
    _samples.add(VoiceSample(id: capture.id, type: 'cancelled'));
  }

  void _close(_Capture capture) {
    if (!identical(_capture, capture)) return;
    _capture = null;
    _elapsed.stop();
    capture.timer?.cancel();
    capture.chunks.clear();
    final recorder = capture.recorder;
    recorder.onstop = null;
    recorder.ondataavailable = null;
    recorder.onerror = null;
    try {
      if (recorder.state != 'inactive') recorder.stop();
    } finally {
      _release(recorder.stream);
      capture.closeMeter();
      if (!capture.finished.isCompleted) capture.finished.complete(false);
    }
  }

  static void _release(web.MediaStream stream) {
    for (final track in stream.getTracks().toDart) {
      track.stop();
    }
  }
}

class _Capture {
  _Capture(this.id, this.recorder, this.format);
  final String id;
  final web.MediaRecorder recorder;
  final (String, String) format;
  final chunks = <web.Blob>[];
  final finished = Completer<bool>();
  final _waveform = Uint8List(256).toJS;
  web.AudioContext? _audio;
  web.AnalyserNode? _analyser;
  Timer? timer;
  var size = 0;
  var stopping = false;

  void startMeter() {
    try {
      final context = _audio = web.AudioContext();
      final analyser = _analyser = context.createAnalyser()..fftSize = 256;
      context.createMediaStreamSource(recorder.stream).connect(analyser);
    } catch (_) {
      closeMeter();
    }
  }

  int peak() {
    final analyser = _analyser;
    if (analyser == null || _audio?.state != 'running') return 0;
    analyser.getByteTimeDomainData(_waveform);
    var peak = 0;
    for (final value in _waveform.toDart) {
      final amplitude = (value - 128).abs();
      if (amplitude > peak) peak = amplitude;
    }
    return peak * 255;
  }

  void closeMeter() {
    final audio = _audio;
    _audio = null;
    _analyser = null;
    if (audio != null) unawaited(_closeAudio(audio));
  }

  Future<void> _closeAudio(web.AudioContext context) async {
    try {
      await context.close().toDart;
    } catch (_) {
      // Audio metering is optional and must never prevent microphone cleanup.
    }
  }
}
