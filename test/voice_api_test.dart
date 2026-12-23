import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cortex/dal/remote/cortex_api.dart';
import 'package:cortex/domain/models/api.dart';
import 'package:cortex/domain/models/voice.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

VoiceClip _clip([List<int> bytes = const [1, 2, 3]]) => VoiceClip(
  bytes: Uint8List.fromList(bytes),
  name: 'voice-message.m4a',
  contentType: 'audio/mp4',
  duration: const Duration(seconds: 1),
);

void main() {
  test(
    'browser-native audio types are preserved in the authenticated multipart route',
    () async {
      final cancel = Completer<void>();
      for (final (type, extension) in [
        ('audio/webm', 'webm'),
        ('audio/ogg', 'ogg'),
        ('audio/mp4', 'm4a'),
      ]) {
        final client = MockClient((request) async {
          expect(request.url.path, '/apps/cortex/v1/voice/transcriptions');
          final body = latin1.decode(request.bodyBytes);
          expect(body, contains('filename="dictation.$extension"'));
          expect(body, contains('content-type: $type'));
          return http.Response('{"data":{"text":"browser speech"}}', 200);
        });
        final api = CortexApi(
          baseUrl: 'https://api.example.test/apps/cortex/v1',
          client: client,
        );
        final clip = VoiceClip(
          bytes: Uint8List.fromList([1, 2, 3]),
          name: 'dictation.$extension',
          contentType: type,
          duration: const Duration(seconds: 1),
        );
        expect(
          await api.transcribeVoice(clip, cancel.future),
          'browser speech',
        );
        client.close();
      }
      cancel.complete();
    },
  );

  test(
    'dictation uses canonical authenticated route and multipart envelope',
    () async {
      final cancel = Completer<void>();
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/apps/cortex/v1/voice/transcriptions');
        expect(
          request.headers['content-type'],
          startsWith('multipart/form-data; boundary='),
        );
        final multipart = latin1.decode(request.bodyBytes);
        expect(multipart, contains('name="app_id"\r\n\r\ncortex'));
        expect(multipart, contains('filename="voice-message.m4a"'));
        expect(multipart, contains('content-type: audio/mp4'));
        return http.Response(
          jsonEncode({
            'data': {'text': '  actual speech  '},
          }),
          200,
        );
      });
      final api = CortexApi(
        baseUrl: 'https://api.example.test/apps/cortex/v1',
        client: client,
      );
      expect(
        await api.transcribeVoice(_clip(), cancel.future),
        'actual speech',
      );
      cancel.complete();
      client.close();
    },
  );

  test(
    'empty audio never starts a request and empty transcript is an error',
    () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('{"data":{"text":" "}}', 200);
      });
      final api = CortexApi(
        baseUrl: 'https://api.example.test/apps/cortex/v1',
        client: client,
      );
      final cancel = Completer<void>();
      await expectLater(
        api.transcribeVoice(_clip([]), cancel.future),
        throwsFormatException,
      );
      expect(calls, 0);
      await expectLater(
        api.transcribeVoice(_clip(), cancel.future),
        throwsFormatException,
      );
      expect(calls, 1);
      cancel.complete();
      client.close();
    },
  );

  test(
    'dictation bounds response and preserves missing-session behavior',
    () async {
      final cancel = Completer<void>();
      var missing = 0;
      var calls = 0;
      final client = MockClient(
        (_) async => ++calls == 1
            ? http.Response('x' * (64 * 1024 + 1), 200)
            : http.Response(
                '{"detail":"Missing Authentications Parameters..."}',
                403,
              ),
      );
      final api = CortexApi(
        baseUrl: 'https://api.example.test/apps/cortex/v1',
        client: client,
        onMissingSession: () async {
          missing++;
        },
      );
      await expectLater(
        api.transcribeVoice(_clip(), cancel.future),
        throwsFormatException,
      );
      await expectLater(
        api.transcribeVoice(_clip(), cancel.future),
        throwsA(isA<ApiError>()),
      );
      expect(missing, 1);
      cancel.complete();
      client.close();
    },
  );
}
