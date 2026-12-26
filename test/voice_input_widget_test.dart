import 'dart:async';
import 'dart:typed_data';

import 'package:cortex/domain/models/voice.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/widgets/voice_input.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Recorder implements VoiceRecorder {
  final events = StreamController<VoiceSample>.broadcast();
  final cancelled = <String>[];
  @override
  bool get supported => true;
  @override
  Stream<VoiceSample> get samples => events.stream;
  @override
  Future<VoicePermission> requestPermission() async =>
      const VoicePermission(granted: true);
  @override
  Future<String> start() async => 'capture';
  @override
  Future<VoiceClip> stop(String id) async => VoiceClip(
    bytes: Uint8List.fromList([1, 2, 3]),
    name: 'voice.m4a',
    contentType: 'audio/mp4',
    duration: const Duration(seconds: 2),
  );
  @override
  Future<void> cancel(String id) async {
    cancelled.add(id);
  }
}

void main() {
  testWidgets(
    'actual level events update waveform and stop adds editable text only',
    (tester) async {
      final recorder = _Recorder();
      final texts = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: cortexTheme(Brightness.dark),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: VoiceInput(
                recorder: recorder,
                transcribe: (_, _) async => 'recognized speech',
                onText: texts.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('voice-record')));
      await tester.pumpAndSettle();
      final first = tester
          .widget<CustomPaint>(find.byKey(const Key('voice-waveform')))
          .painter;
      recorder.events.add(
        const VoiceSample(
          id: 'capture',
          type: 'level',
          peak: 32767,
          elapsed: Duration(seconds: 2),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('0:02'), findsOneWidget);
      expect(
        tester
            .widget<CustomPaint>(find.byKey(const Key('voice-waveform')))
            .painter,
        isNot(same(first)),
      );
      expect(texts, isEmpty);
      await tester.tap(find.byKey(const Key('voice-record')));
      await tester.pumpAndSettle();
      expect(texts, ['recognized speech']);
      expect(find.byTooltip('Dictate a message'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await recorder.events.close();
    },
  );

  testWidgets(
    'leaving foreground cancels the microphone and never publishes text',
    (tester) async {
      final recorder = _Recorder();
      await tester.pumpWidget(
        MaterialApp(
          theme: cortexTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: VoiceInput(
              recorder: recorder,
              transcribe: (_, _) async => 'wrong',
              onText: (_) => fail('Unexpected dictation'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('voice-record')));
      await tester.pumpAndSettle();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pumpAndSettle();
      expect(recorder.cancelled, ['capture']);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Dictate a message'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await recorder.events.close();
    },
  );
}
