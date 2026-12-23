import 'dart:async';
import 'dart:typed_data';

import 'package:cortex/domain/models/voice.dart';
import 'package:cortex/domain/services/voice_input_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class Recorder implements VoiceRecorder {
  final events = StreamController<VoiceSample>.broadcast(sync: true);
  final cancelled = <String>[];
  Completer<VoicePermission>? permission;
  Completer<String>? starting;
  Completer<void>? cancelling;
  var count = 0;
  late VoiceClip clip = VoiceClip(
    bytes: Uint8List.fromList([1, 2, 3]),
    name: 'voice.m4a',
    contentType: 'audio/mp4',
    duration: const Duration(seconds: 1),
  );
  Stream<VoiceSample>? suppliedSamples;
  @override
  bool get supported => true;
  @override
  Stream<VoiceSample> get samples => suppliedSamples ?? events.stream;
  @override
  Future<VoicePermission> requestPermission() async => permission == null
      ? const VoicePermission(granted: true)
      : permission!.future;
  @override
  Future<String> start() async =>
      starting == null ? '${++count}' : starting!.future;
  @override
  Future<VoiceClip> stop(String id) async => clip;
  @override
  Future<void> cancel(String id) async {
    cancelled.add(id);
    await cancelling?.future;
  }
}

class BrowserLikeRecorder extends Recorder implements PendingVoiceRecorder {
  var pendingCancellations = 0;

  @override
  void cancelPendingCapture() => pendingCancellations++;
}

void main() {
  test(
    'cancelling a browser permission prompt invalidates the pending capture',
    () async {
      final recorder = BrowserLikeRecorder()
        ..permission = Completer<VoicePermission>();
      final voice = VoiceInputController(
        recorder: recorder,
        transcribe: (_, _) async => 'unexpected',
        onText: (_) => fail('Unexpected text'),
      );
      final start = voice.start();
      await voice.cancel();
      expect(recorder.pendingCancellations, 1);
      recorder.permission!.complete(const VoicePermission(granted: true));
      await start;
      expect(recorder.count, 0);
      expect(voice.phase, VoicePhase.idle);
      voice.dispose();
      await recorder.events.close();
    },
  );

  test(
    'read-only native audio succeeds and clears only the owned clip buffer',
    () async {
      final native = Uint8List.fromList([1, 2, 3]).asUnmodifiableView();
      final recorder = Recorder()
        ..clip = VoiceClip(
          bytes: native,
          name: 'voice.m4a',
          contentType: 'audio/mp4',
          duration: const Duration(seconds: 1),
        );
      final texts = <String>[];
      final voice = VoiceInputController(
        recorder: recorder,
        transcribe: (_, _) async => 'recognized speech',
        onText: texts.add,
      );
      await voice.start();
      await voice.stop();
      expect(texts, ['recognized speech']);
      expect(voice.phase, VoicePhase.idle);
      expect(voice.failure, isNull);
      expect(recorder.clip.bytes, [0, 0, 0]);
      expect(native, [1, 2, 3]);
      voice.dispose();
      await recorder.events.close();
    },
  );

  test(
    'actual amplitude controls waveform; dictation edits draft without sending',
    () async {
      final recorder = Recorder();
      final texts = <String>[];
      final voice = VoiceInputController(
        recorder: recorder,
        transcribe: (clip, cancel) async => 'recognized speech',
        onText: texts.add,
      );
      await voice.start();
      recorder.events.add(const VoiceSample(id: '1', type: 'level', peak: 0));
      recorder.events.add(
        const VoiceSample(
          id: '1',
          type: 'level',
          peak: 32767,
          elapsed: Duration(seconds: 2),
        ),
      );
      expect(voice.levels, [0.0, 1.0]);
      expect(voice.elapsed, const Duration(seconds: 2));
      recorder.events.add(
        const VoiceSample(id: 'old', type: 'level', peak: 123),
      );
      expect(voice.levels.length, 2);
      expect(texts, isEmpty);
      await voice.stop();
      expect(texts, ['recognized speech']);
      expect(voice.phase, VoicePhase.idle);
      expect(recorder.clip.bytes, [0, 0, 0]);
      voice.dispose();
      await recorder.events.close();
    },
  );

  test(
    'cancel during old subscription cleanup never starts a new recording',
    () async {
      final cleanup = Completer<void>();
      final samples = StreamController<VoiceSample>(
        onCancel: () => cleanup.future,
      );
      final recorder = Recorder()..suppliedSamples = samples.stream;
      final voice = VoiceInputController(
        recorder: recorder,
        transcribe: (_, _) async => 'wrong',
        onText: (_) {},
      );
      await voice.start();
      await voice.cancel();
      final restarting = voice.start();
      await Future<void>.delayed(Duration.zero);
      await voice.cancel();
      cleanup.complete();
      await restarting;
      expect(recorder.count, 1);
      expect(voice.phase, VoicePhase.idle);
      voice.dispose();
      await samples.close();
      await recorder.events.close();
    },
  );

  test('permission denial never opens the microphone', () async {
    final recorder = Recorder()..permission = Completer<VoicePermission>();
    final voice = VoiceInputController(
      recorder: recorder,
      transcribe: (_, _) async => 'wrong',
      onText: (_) => fail('Unexpected text'),
    );
    final start = voice.start();
    recorder.permission!.complete(
      const VoicePermission(granted: false, settingsRequired: true),
    );
    await start;
    expect(voice.failure, VoiceFailure.settings);
    expect(recorder.count, 0);
    voice.dispose();
    await recorder.events.close();
  });

  test(
    'late native start after cancel is stopped without publishing text',
    () async {
      final recorder = Recorder()..starting = Completer<String>();
      final voice = VoiceInputController(
        recorder: recorder,
        transcribe: (_, _) async => 'wrong',
        onText: (_) => fail('Unexpected text'),
      );
      final start = voice.start();
      await Future<void>.delayed(Duration.zero);
      await voice.cancel();
      recorder.starting!.complete('late');
      await start;
      expect(recorder.cancelled, ['late']);
      expect(voice.phase, VoicePhase.idle);
      voice.dispose();
      await recorder.events.close();
    },
  );

  test(
    'old capture error cannot overwrite the next recording after delayed cleanup',
    () async {
      final recorder = Recorder()..cancelling = Completer<void>();
      final voice = VoiceInputController(
        recorder: recorder,
        transcribe: (_, _) async => 'wrong',
        onText: (_) {},
      );
      await voice.start();
      recorder.events.add(const VoiceSample(id: '1', type: 'cancelled'));
      await voice.cancel();
      await voice.start();
      expect(voice.phase, VoicePhase.recording);
      recorder.cancelling!.complete();
      await Future<void>.delayed(Duration.zero);
      expect(voice.phase, VoicePhase.recording);
      voice.dispose();
      await recorder.events.close();
    },
  );

  test(
    'cancelled transcription aborts request, ignores late text and clears audio',
    () async {
      final recorder = Recorder();
      final result = Completer<String>();
      var aborted = false;
      final voice = VoiceInputController(
        recorder: recorder,
        transcribe: (clip, cancel) {
          cancel.then((_) => aborted = true);
          return result.future;
        },
        onText: (_) => fail('Unexpected text'),
      );
      await voice.start();
      final stop = voice.stop();
      await Future<void>.delayed(Duration.zero);
      await voice.cancel();
      expect(recorder.clip.bytes, [1, 2, 3]);
      result.complete('stale speech');
      await stop;
      expect(aborted, isTrue);
      expect(recorder.clip.bytes, [0, 0, 0]);
      expect(voice.phase, VoicePhase.idle);
      voice.dispose();
      await recorder.events.close();
    },
  );

  test(
    'failed transcription can retry the same real clip then clears it',
    () async {
      final recorder = Recorder();
      final texts = <String>[];
      var attempts = 0;
      final voice = VoiceInputController(
        recorder: recorder,
        transcribe: (clip, cancel) async {
          if (++attempts == 1) throw StateError('network');
          expect(clip.bytes, [1, 2, 3]);
          return 'retry speech';
        },
        onText: texts.add,
      );
      await voice.start();
      await voice.stop();
      expect(voice.canRetry, isTrue);
      expect(voice.failure, VoiceFailure.transcription);
      await voice.retry();
      expect(texts, ['retry speech']);
      expect(voice.canRetry, isFalse);
      expect(recorder.clip.bytes, [0, 0, 0]);
      voice.dispose();
      await recorder.events.close();
    },
  );
}
