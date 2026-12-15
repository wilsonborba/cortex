import 'dart:io';
import 'package:cortex/dal/remote/credentials_client_stub.dart';
import 'package:cortex/dal/local/native_session_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _RealLoopbackHttp extends HttpOverrides {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final login = <String, String>{};
  final legacy = <String, String>{};
  final modes = <String>[];
  PlatformException? legacyError;
  PlatformException? primaryError;
  const store = NativeSessionStore();

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    login.clear();
    legacy.clear();
    modes.clear();
    legacyError = null;
    primaryError = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          final args = call.arguments as Map;
          final options = args['options'] as Map;
          final old = options['usesDataProtectionKeychain'] != 'false';
          modes.add(old ? 'legacy' : 'login');
          if (old && legacyError != null) throw legacyError!;
          if (!old && primaryError != null) throw primaryError!;
          final values = old ? legacy : login;
          final key = args['key'] as String;
          switch (call.method) {
            case 'read':
              return values[key];
            case 'write':
              values[key] = args['value'] as String;
              return null;
            case 'delete':
              values.remove(key);
              return null;
            default:
              throw StateError('Unexpected storage operation');
          }
        });
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'migrates accessible entitled session and pending values to login Keychain',
    () async {
      legacy.addAll({
        'cortex.native.sid': 'old-session',
        'cortex.native.csrf': 'old-csrf',
        'cortex.native.pending_handoff': 'saved-pending',
      });
      expect(await store.readSessionId(), 'old-session');
      expect(await store.readCsrfToken(), 'old-csrf');
      expect(await store.readPendingHandoff(), 'saved-pending');
      expect(legacy, isEmpty);
      expect(login.length, 3);
      expect(await const NativeSessionStore().readSessionId(), 'old-session');
    },
  );
  test(
    'fresh ad-hoc Mac uses login Keychain despite inaccessible old entitlement',
    () async {
      legacyError = PlatformException(
        code: 'Unexpected security result code',
        details: -34018,
      );
      expect(await store.readPendingHandoff(), isNull);
      await store.writePendingHandoff('pending');
      await store.writeSession(sid: 'session', csrf: 'csrf');
      expect(await const NativeSessionStore().readPendingHandoff(), 'pending');
      expect(await const NativeSessionStore().readSessionId(), 'session');
      expect(await const NativeSessionStore().readCsrfToken(), 'csrf');
    },
  );
  test(
    'logout and cancellation cannot resurrect inaccessible legacy records',
    () async {
      legacy.addAll({
        'cortex.native.sid': 'stale',
        'cortex.native.csrf': 'stale',
        'cortex.native.pending_handoff': 'stale',
      });
      legacyError = PlatformException(code: 'errSecMissingEntitlement');
      await store.clearSession();
      await store.clearPendingHandoff();
      legacyError = null; // A later entitled signature can read the old store.
      modes.clear();
      expect(await const NativeSessionStore().readSessionId(), isNull);
      expect(await const NativeSessionStore().readCsrfToken(), isNull);
      expect(await const NativeSessionStore().readPendingHandoff(), isNull);
      expect(modes, everyElement('login'));
    },
  );
  test(
    'other legacy errors stay visible and do not silently reset identity',
    () async {
      legacyError = PlatformException(code: 'locked', details: -25308);
      await expectLater(
        store.readSessionId(),
        throwsA(isA<PlatformException>()),
      );
      expect(login, isEmpty);
    },
  );
  test('primary errors never fall back to an old session', () async {
    primaryError = PlatformException(code: 'locked', details: -25308);
    legacy['cortex.native.sid'] = 'stale';
    await expectLater(store.readSessionId(), throwsA(isA<PlatformException>()));
    expect(modes, ['login']);
  });
  test(
    'authenticated client uses the same Mac login store and honors logout tombstones',
    () async {
      await HttpOverrides.runWithHttpOverrides(() async {
        login.addAll({
          'cortex.native.sid': 'current-session',
          'cortex.native.csrf': 'current-csrf',
        });
        legacy.addAll({
          'cortex.native.sid': 'stale-session',
          'cortex.native.csrf': 'stale-csrf',
        });
        legacyError = PlatformException(code: 'errSecMissingEntitlement');
        final cookies = <String?>[];
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        server.listen((request) async {
          cookies.add(request.headers.value('cookie'));
          request.response.write('{}');
          await request.response.close();
        });
        final client = createCredentialsClient();
        try {
          final uri = Uri.parse('http://127.0.0.1:${server.port}/fixture');
          await client.get(uri);
          expect(cookies.single, 'sid=current-session; csrf=current-csrf');
          await store.clearSession();
          legacyError = null;
          modes.clear();
          await client.get(uri);
          expect(cookies.last, isNull);
          expect(modes, everyElement('login'));
        } finally {
          client.close();
          await server.close(force: true);
        }
      }, _RealLoopbackHttp());
    },
  );
}
