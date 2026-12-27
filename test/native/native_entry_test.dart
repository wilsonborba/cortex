import 'package:asodya_ui/asodya_ui.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:cortex/app.dart';
import 'package:cortex/core/settings.dart';
import 'package:cortex/core/utils/platform.dart';
import 'package:cortex/dal/local/legal_consent_store.dart';
import 'package:cortex/dal/local/native_session_store.dart';
import 'package:cortex/dal/local/ui_preferences.dart';
import 'package:cortex/dal/remote/auth_api_adapter.dart';
import 'package:cortex/dal/remote/legal_api_adapter.dart';
import 'package:cortex/domain/models/session_status.dart';
import 'package:cortex/domain/services/auth_service.dart';
import 'package:cortex/domain/services/legal_acceptance_controller.dart';
import 'package:cortex/domain/services/session_controller.dart';
import 'package:cortex/domain/services/session_service.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/screens/native_entry.dart';
import 'package:flutter/material.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

LegalApiAdapter _legalFixture({bool pending = false}) => LegalApiAdapter(
  baseUrl: 'https://fixture.test',
  client: MockClient(
    (_) async => http.Response(
      jsonEncode({
        'message': 'Synthetic legal status',
        'data': {
          for (final type in ['terms_of_service', 'privacy_policy'])
            type: {
              'accepted': !pending,
              'version': pending ? null : '2026-09-14',
              'accepted_at': pending ? null : '2026-09-15T10:00:00Z',
              'current_version': '2026-09-14',
            },
        },
      }),
      200,
      headers: const {'content-type': 'application/json'},
    ),
  ),
);

class _MemoryPrefs extends UiPreferenceStore {
  final values = <String, String>{};
  @override
  String? read(String key) => values[key];
  @override
  void write(String key, String value) => values[key] = value;
}

class FakeSecureStorage extends FlutterSecureStorage {
  final Map<String, String> values = {};
  bool failOnCsrfWrite = false;

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (failOnCsrfWrite && key == 'cortex.native.csrf') {
      throw Exception('Simulated Keystore write failure on CSRF key');
    }
    if (value != null) {
      values[key] = value;
    } else {
      values.remove(key);
    }
  }

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values[key];

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    values.remove(key);
  }

  @override
  Future<void> deleteAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    values.clear();
  }
}

class DeleteFailureStorage extends FakeSecureStorage {
  final deletes = <String>[];
  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    deletes.add(key);
    if (key == 'cortex.native.sid') {
      throw StateError('synthetic SID delete failure');
    }
    values.remove(key);
  }
}

class ReadFailureStorage extends FakeSecureStorage {
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw StateError('synthetic vault read failure');
}

class DeleteBothFailureStorage extends FakeSecureStorage {
  final deletes = <String>[];
  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    deletes.add(key);
    throw StateError('synthetic independent credential delete failure');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Cortex installed native platform boundary', () {
    test('maps only the four supported OS names', () {
      expect(nativeAppPlatformForOperatingSystem('android'), 'android');
      expect(nativeAppPlatformForOperatingSystem('ios'), 'ios');
      expect(nativeAppPlatformForOperatingSystem('macos'), 'macos');
      expect(nativeAppPlatformForOperatingSystem('linux'), 'linux');
      expect(nativeAppPlatformForOperatingSystem('windows'), isNull);
      expect(nativeAppPlatformForOperatingSystem('ipados'), isNull);
      expect(nativeAppPlatformForOperatingSystem('unknown'), isNull);
    });

    test(
      'native SSO context uses each actual supported platform label',
      () async {
        for (final platform in ['android', 'ios', 'macos', 'linux']) {
          final store = NativeSessionStore(storage: FakeSecureStorage());
          final adapter = AuthApiAdapter(
            sessionStore: store,
            nativePlatform: () => platform,
          );
          final attempt = await adapter.prepareNativeLogin();
          final encryptedContext = attempt
              .launchUri!
              .queryParameters[AppSettings.appContextQueryParam]!;
          final fernet = encrypt.Fernet(
            encrypt.Key.fromBase64(AppSettings.appContextFernetKey),
          );
          final payload = encrypt.Encrypter(fernet).decrypt64(encryptedContext);
          expect((jsonDecode(payload) as Map)['platform'], platform);
        }
      },
    );

    test('unsupported OS cannot create an Android native handoff', () async {
      final store = NativeSessionStore(storage: FakeSecureStorage());
      final adapter = AuthApiAdapter(
        sessionStore: store,
        nativePlatform: () => 'windows',
      );

      await expectLater(adapter.prepareNativeLogin(), throwsUnsupportedError);
      expect(await store.readPendingHandoff(), isNull);
    });

    test(
      'browser cookie session remains separate from the native vault',
      () async {
        final store = NativeSessionStore(storage: FakeSecureStorage());
        await store.writeSession(sid: 'native-sid', csrf: 'native-csrf');

        final noBrowserCookie = SessionService(
          sessionStore: store,
          cookieReader: () => null,
        );
        final browserCookie = SessionService(
          sessionStore: store,
          cookieReader: () => 'browser-csrf',
        );

        expect(await noBrowserCookie.currentStatus(), SessionStatus.none);
        expect(
          await browserCookie.currentStatus(),
          SessionStatus.authenticated,
        );
      },
    );

    testWidgets(
      'CortexApp wires Linux entry, handoff, protected route, and vault sign-out',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final storage = FakeSecureStorage();
        final store = NativeSessionStore(storage: storage);
        await store.writePendingHandoff(
          jsonEncode({
            'handoff_id': 'synthetic-linux-handoff',
            'secret': 'synthetic-linux-secret',
            'challenge': base64UrlEncode(
              List<int>.generate(32, (index) => index),
            ).replaceAll('=', ''),
            'created_at': DateTime.now().toUtc().toIso8601String(),
          }),
        );
        var statusChecks = 0;
        var finishCalls = 0;
        var logoutCalls = 0;
        final requests = <http.Request>[];
        final client = MockClient((request) async {
          requests.add(request);
          if (request.url.path.endsWith('/apps/api/v1/exchange')) {
            final body = (jsonDecode(request.body) as Map)
                .cast<String, dynamic>();
            // The gateway reads the application as `app_id`.
            expect(body['app_id'], AppSettings.appIdentifier);
            expect(body.containsKey('app'), isFalse);
            if (body['status'] == true) {
              statusChecks++;
              return http.Response(
                jsonEncode({
                  'status': 'success',
                  'data': {'status': 'done'},
                }),
                200,
              );
            }
            finishCalls++;
            return http.Response(
              jsonEncode({
                'status': 'success',
                'data': {
                  'session_id': 'synthetic-linux-sid',
                  'csrf_token': 'synthetic-linux-csrf',
                },
              }),
              200,
            );
          }
          if (request.url.path.endsWith('/user/info/v1/')) {
            return http.Response(
              jsonEncode({
                'data': {'email': 'native-test@example.test'},
              }),
              200,
            );
          }
          if (request.url.path.endsWith('/user/sync/v1/log-out')) {
            logoutCalls++;
            return http.Response('{}', 200);
          }
          return http.Response('{}', 599);
        });
        final adapter = AuthApiAdapter(
          httpClient: client,
          sessionStore: store,
          nativePlatform: () => 'linux',
        );

        await tester.pumpWidget(
          CortexApp(
            nativePlatformForTesting: () => 'linux',
            nativeSessionStoreForTesting: store,
            authApiAdapterForTesting: adapter,
            legalApiForTesting: _legalFixture(),
            routerScreenForTesting: (_, title) =>
                Scaffold(body: Text('controlled route: $title')),
          ),
        );
        await tester.pumpAndSettle();

        // No initialLocation or manually-built SessionService is supplied:
        // this exercises CortexApp's actual OS-to-route/session wiring.
        expect(find.byType(NativeEntryPage), findsOneWidget);
        expect(statusChecks, 1);
        await tester.tap(find.text('Finish login'));
        await tester.pumpAndSettle();

        final materialApp = tester.widget<MaterialApp>(
          find.byType(MaterialApp),
        );
        final router = materialApp.routerConfig! as GoRouter;
        expect(finishCalls, 1);
        expect(await store.readSessionId(), 'synthetic-linux-sid');
        expect(await store.readCsrfToken(), 'synthetic-linux-csrf');
        expect(router.routeInformationProvider.value.uri.path, '/v1/chats');

        router.go('/v1/remote');
        await tester.pumpAndSettle();
        expect(router.routeInformationProvider.value.uri.path, '/v1/remote');
        expect(find.textContaining('controlled route:'), findsOneWidget);

        // Login confirmation temporarily covers the account footer. Let the
        // real notification finish before interacting with that control.
        final confirmation = find.byType(SnackBar);
        expect(confirmation, findsOneWidget);
        await tester.pump(tester.widget<SnackBar>(confirmation).duration);
        await tester.pumpAndSettle();
        expect(confirmation, findsNothing);
        final accountButton = find
            .byKey(const Key('account-button'))
            .hitTestable();
        expect(accountButton, findsOneWidget);
        await tester.tap(accountButton);
        await tester.pumpAndSettle();
        final localizations = AppLocalizations.of(
          tester.element(find.byKey(const Key('account-button'))),
        );
        await tester.tap(find.text(localizations.logOut));
        await tester.pumpAndSettle();

        expect(logoutCalls, 1);
        expect(await store.readSessionId(), isNull);
        expect(await store.readCsrfToken(), isNull);
        expect(find.byType(NativeEntryPage), findsOneWidget);
        expect(
          requests.every((request) => request.url.host == 'api.asodya.com'),
          isTrue,
        );
      },
    );

    testWidgets(
      'CortexApp restores a preseeded native session and protects signed-out routes',
      (tester) async {
        final signedInStorage = FakeSecureStorage();
        final signedInStore = NativeSessionStore(storage: signedInStorage);
        await signedInStore.writeSession(
          sid: 'synthetic-startup-sid',
          csrf: 'synthetic-startup-csrf',
        );
        final signedInAdapter = AuthApiAdapter(
          httpClient: MockClient((_) async => http.Response('{}', 599)),
          sessionStore: signedInStore,
          nativePlatform: () => 'linux',
        );

        await tester.pumpWidget(
          CortexApp(
            initialLocation: '/v1/remote',
            nativePlatformForTesting: () => 'linux',
            nativeSessionStoreForTesting: signedInStore,
            authApiAdapterForTesting: signedInAdapter,
            legalApiForTesting: _legalFixture(pending: true),
            routerScreenForTesting: (_, title) =>
                Scaffold(body: Text('controlled route: $title')),
          ),
        );
        await tester.pumpAndSettle();

        final signedInApp = tester.widget<MaterialApp>(
          find.byType(MaterialApp),
        );
        final signedInRouter = signedInApp.routerConfig! as GoRouter;
        expect(
          signedInRouter.routeInformationProvider.value.uri.path,
          '/v1/remote',
        );
        expect(find.textContaining('controlled route:'), findsOneWidget);
        expect(
          find.byKey(const Key('legal-accept-terms_of_service')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('legal-accept-privacy_policy')),
          findsOneWidget,
        );
        expect(find.byType(NativeEntryPage), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        final signedOutStore = NativeSessionStore(storage: FakeSecureStorage());
        final signedOutAdapter = AuthApiAdapter(
          httpClient: MockClient((_) async => http.Response('{}', 599)),
          sessionStore: signedOutStore,
          nativePlatform: () => 'linux',
        );
        await tester.pumpWidget(
          CortexApp(
            initialLocation: '/v1/remote',
            nativePlatformForTesting: () => 'linux',
            nativeSessionStoreForTesting: signedOutStore,
            authApiAdapterForTesting: signedOutAdapter,
            legalApiForTesting: _legalFixture(),
            routerScreenForTesting: (_, title) =>
                Scaffold(body: Text('controlled route: $title')),
          ),
        );
        await tester.pumpAndSettle();

        final signedOutApp = tester.widget<MaterialApp>(
          find.byType(MaterialApp),
        );
        final signedOutRouter = signedOutApp.routerConfig! as GoRouter;
        expect(
          signedOutRouter.routeInformationProvider.value.uri.path,
          '/v1/entry',
        );
        expect(find.byType(NativeEntryPage), findsOneWidget);
        expect(find.textContaining('controlled route:'), findsNothing);
        expect(
          find.byKey(const Key('legal-accept-terms_of_service')),
          findsNothing,
        );
      },
    );
  });

  group('Cortex #85 Android Release Manifest', () {
    test('Release AndroidManifest.xml includes INTERNET permission', () {
      final manifestFile = File('android/app/src/main/AndroidManifest.xml');
      expect(manifestFile.existsSync(), isTrue);
      final content = manifestFile.readAsStringSync();
      expect(
        content.contains(
          '<uses-permission android:name="android.permission.INTERNET"/>',
        ),
        isTrue,
        reason:
            'Main AndroidManifest must contain INTERNET permission for release builds',
      );
    });
  });

  group('Cortex #85 Native Session Store & Partial Failure Cleanup', () {
    test(
      'writeSession rejects empty or whitespace session_id and csrf_token',
      () async {
        final fakeStorage = FakeSecureStorage();
        final store = NativeSessionStore(storage: fakeStorage);

        expect(
          () => store.writeSession(sid: '', csrf: 'valid-csrf'),
          throwsA(isA<FormatException>()),
        );
        expect(
          () => store.writeSession(sid: 'valid-sid', csrf: '   '),
          throwsA(isA<FormatException>()),
        );
        expect(fakeStorage.values.isEmpty, isTrue);
      },
    );

    test(
      'writeSession cleans up partial credentials if CSRF storage write fails',
      () async {
        final fakeStorage = FakeSecureStorage();
        fakeStorage.failOnCsrfWrite = true;
        final store = NativeSessionStore(storage: fakeStorage);

        await expectLater(
          () => store.writeSession(
            sid: 'test-session-id',
            csrf: 'test-csrf-token',
          ),
          throwsException,
        );

        // Verify session ID was NOT left in storage after failure:
        final sid = await store.readSessionId();
        final csrf = await store.readCsrfToken();
        expect(sid, isNull);
        expect(csrf, isNull);
        expect(fakeStorage.values.isEmpty, isTrue);
      },
    );

    test(
      'SessionService.currentStatus returns none if sid or csrf is missing or empty',
      () async {
        final fakeStorage = FakeSecureStorage();
        final store = NativeSessionStore(storage: fakeStorage);
        final sessionService = SessionService(
          isNative: true,
          sessionStore: store,
        );

        expect(await sessionService.currentStatus(), SessionStatus.none);

        // Only sid present
        fakeStorage.values['cortex.native.sid'] = 'some-sid';
        expect(await sessionService.currentStatus(), SessionStatus.none);

        // Both present but csrf empty string
        fakeStorage.values['cortex.native.csrf'] = '  ';
        expect(await sessionService.currentStatus(), SessionStatus.none);

        // Both valid
        fakeStorage.values['cortex.native.csrf'] = 'valid-csrf';
        expect(
          await sessionService.currentStatus(),
          SessionStatus.authenticated,
        );
      },
    );

    test(
      'partial write cleanup attempts both keys and cannot authenticate mixed pair',
      () async {
        final vault = DeleteFailureStorage()
          ..values['cortex.native.csrf'] = 'synthetic-old-csrf'
          ..failOnCsrfWrite = true;
        final store = NativeSessionStore(storage: vault);
        await expectLater(
          store.writeSession(
            sid: 'synthetic-new-sid',
            csrf: 'synthetic-new-csrf',
          ),
          throwsException,
        );
        final status = await SessionService(
          isNative: true,
          sessionStore: store,
        ).currentStatus();
        expect(status, SessionStatus.none);
        expect(vault.deletes, contains('cortex.native.csrf'));
      },
    );

    test(
      'known pre-clear failure cannot be ignored before credential writes',
      () async {
        final vault = DeleteBothFailureStorage()
          ..values['cortex.native.csrf'] = 'synthetic-old-csrf'
          ..failOnCsrfWrite = true;
        final store = NativeSessionStore(storage: vault);
        await expectLater(
          store.writeSession(
            sid: 'synthetic-new-sid',
            csrf: 'synthetic-new-csrf',
          ),
          throwsException,
        );
        final status = await SessionService(
          isNative: true,
          sessionStore: store,
        ).currentStatus();
        expect(
          status,
          SessionStatus.none,
          reason:
              'known failed credential write must never authenticate a mixed generation pair',
        );
        expect(vault.values['cortex.native.sid'], isNull);
      },
    );
  });

  group('Cortex #85 Native Vault Read Failure Recovery', () {
    testWidgets(
      'vault read failure still permits a usable native login route',
      (tester) async {
        final store = NativeSessionStore(storage: ReadFailureStorage());
        final sessionService = SessionService(
          isNative: true,
          sessionStore: store,
        );
        final session = SessionController(service: sessionService);
        final auth = AuthService(
          AuthApiAdapter(
            sessionStore: store,
            httpClient: MockClient((_) async => http.Response('{}', 200)),
          ),
          session: sessionService,
        );
        await tester.pumpWidget(
          CortexApp(
            session: session,
            auth: auth,
            initialLocation: '/v1/entry',
            legalApiForTesting: _legalFixture(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(
          app.routerConfig,
          isNotNull,
          reason:
              'vault read failure must not leave permanent startup Skeleton',
        );
        expect(find.byType(NativeEntryPage), findsOneWidget);
      },
    );
  });

  group('Cortex #85 AuthApiAdapter Native Handoff & Timeouts', () {
    test('prepareNativeLogin generates valid match-code vector', () async {
      final fakeStorage = FakeSecureStorage();
      final store = NativeSessionStore(storage: fakeStorage);
      final adapter = AuthApiAdapter(sessionStore: store);

      final attempt = await adapter.prepareNativeLogin();
      expect(attempt.handoffId.length, greaterThan(20));
      expect(attempt.secret.length, greaterThan(20));
      expect(attempt.challenge.length, greaterThan(20));
      expect(attempt.matchCode.length, 4);
      // Match code must use Base32 alphabet:
      final base32Regex = RegExp(r'^[A-Z2-7]{4}$');
      expect(base32Regex.hasMatch(attempt.matchCode), isTrue);

      // Pending handoff should be stored:
      final rawPending = await store.readPendingHandoff();
      expect(rawPending, isNotNull);
      final decoded = jsonDecode(rawPending!) as Map<String, dynamic>;
      expect(decoded['handoff_id'], attempt.handoffId);
    });

    test(
      'finishNativeLogin rejects empty string session_id or csrf_token',
      () async {
        final fakeStorage = FakeSecureStorage();
        final store = NativeSessionStore(storage: fakeStorage);
        await store.writePendingHandoff(
          jsonEncode({
            'handoff_id': 'h-123',
            'secret': 's-123',
            'challenge': 'c-123',
          }),
        );

        final mockClient = MockClient((request) async {
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': {'session_id': '   ', 'csrf_token': ''},
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final adapter = AuthApiAdapter(
          httpClient: mockClient,
          sessionStore: store,
        );

        expect(
          () => adapter.finishNativeLogin(),
          throwsA(
            isA<NativeHandoffException>().having(
              (e) => e.code,
              'code',
              'INVALID_RESPONSE',
            ),
          ),
        );
        // Credentials must not be saved:
        expect(await store.readSessionId(), isNull);
      },
    );

    test(
      'bounded timeout triggers on slow network in native status/finish/cancel',
      () async {
        final fakeStorage = FakeSecureStorage();
        final store = NativeSessionStore(storage: fakeStorage);
        await store.writePendingHandoff(
          jsonEncode({
            'handoff_id': 'h-123',
            'secret': 's-123',
            'challenge': 'c-123',
          }),
        );

        final hangingClient = MockClient((request) async {
          await Future.delayed(const Duration(milliseconds: 100));
          return http.Response('{}', 200);
        });

        final adapter = AuthApiAdapter(
          httpClient: hangingClient,
          sessionStore: store,
        );

        // Using an explicit short timeout for deterministic test execution:
        const shortTimeout = Duration(milliseconds: 20);

        expect(
          () => adapter.nativeHandoffStatus(timeout: shortTimeout),
          throwsA(
            isA<NativeHandoffException>().having(
              (e) => e.code,
              'code',
              'TIMEOUT',
            ),
          ),
        );

        expect(
          () => adapter.finishNativeLogin(timeout: shortTimeout),
          throwsA(
            isA<NativeHandoffException>().having(
              (e) => e.code,
              'code',
              'TIMEOUT',
            ),
          ),
        );

        expect(
          () => adapter.cancelNativeLogin(timeout: shortTimeout),
          throwsA(
            isA<NativeHandoffException>().having(
              (e) => e.code,
              'code',
              'TIMEOUT',
            ),
          ),
        );
      },
    );

    test('web exchangeToken names the application app_id', () async {
      late Map<String, dynamic> body;
      final adapter = AuthApiAdapter(
        httpClient: MockClient((request) async {
          body = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response('{}', 200);
        }),
        sessionStore: NativeSessionStore(storage: FakeSecureStorage()),
      );

      expect(await adapter.exchangeToken('one-time'), isTrue);
      expect(body, {
        'auth_exchange_token': 'one-time',
        'app_id': AppSettings.appIdentifier,
      });
    });

    test(
      'cancelNativeLogin issues cancel payload and clears pending handoff',
      () async {
        final fakeStorage = FakeSecureStorage();
        final store = NativeSessionStore(storage: fakeStorage);
        await store.writePendingHandoff(
          jsonEncode({
            'handoff_id': 'h-cancel',
            'secret': 's-cancel',
            'challenge': 'c-cancel',
          }),
        );

        bool cancelSent = false;
        final mockClient = MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          if (body['cancel'] == true &&
              body['handoff_id'] == 'h-cancel' &&
              body['app_id'] == AppSettings.appIdentifier) {
            cancelSent = true;
          }
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': {'status': 'cancelled'},
            }),
            200,
          );
        });

        final adapter = AuthApiAdapter(
          httpClient: mockClient,
          sessionStore: store,
        );

        await adapter.cancelNativeLogin();
        expect(cancelSent, isTrue);
        expect(await store.readPendingHandoff(), isNull);
      },
    );

    test(
      'successful finishNativeLogin stores clean credentials and clears pending',
      () async {
        final fakeStorage = FakeSecureStorage();
        final store = NativeSessionStore(storage: fakeStorage);
        await store.writePendingHandoff(
          jsonEncode({
            'handoff_id': 'h-ok',
            'secret': 's-ok',
            'challenge': 'c-ok',
          }),
        );

        final mockClient = MockClient((request) async {
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': {
                'session_id': 'real-session-sid-12345',
                'csrf_token': 'real-csrf-token-67890',
                'location': {'city': 'Bangkok', 'country': 'TH'},
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final adapter = AuthApiAdapter(
          httpClient: mockClient,
          sessionStore: store,
        );

        final location = await adapter.finishNativeLogin();
        expect(location, contains('Bangkok'));
        expect(await store.readSessionId(), 'real-session-sid-12345');
        expect(await store.readCsrfToken(), 'real-csrf-token-67890');
        expect(await store.readPendingHandoff(), isNull);

        final session = SessionService(isNative: true, sessionStore: store);
        expect(await session.currentStatus(), SessionStatus.authenticated);
      },
    );
  });

  group('Cortex #85 NativeEntryPage Widget Interaction', () {
    testWidgets(
      'fresh install walks 3-step onboarding with mandatory legal consent gate (AS3.NATIVE.01)',
      (tester) async {
        final fakeStorage = FakeSecureStorage();
        final store = NativeSessionStore(storage: fakeStorage);
        final prefs = _MemoryPrefs();
        final consentStore = LegalConsentStore(
          preferences: prefs,
          nativeStore: store,
        );
        final adapter = AuthApiAdapter(sessionStore: store);
        final session = SessionService(isNative: true, sessionStore: store);
        final sessionCtrl = SessionController(service: session);
        final auth = AuthService(adapter, session: session);

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: NativeEntryPage(
              auth: auth,
              session: sessionCtrl,
              consentStore: consentStore,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Step 1 shows welcome + Skip + Next + futuristic robot cast (never woman).
        expect(find.byKey(const Key('native-onboarding')), findsOneWidget);
        final stepOneAvatar = tester.widget<AsodyaFloatingAvatar>(
          find.byType(AsodyaFloatingAvatar),
        );
        expect(stepOneAvatar.castMember, AsodyaCastMember.robot);
        expect(stepOneAvatar.pose, AsodyaCastPose.welcome);
        expect(find.byKey(const Key('onboarding-skip')), findsOneWidget);
        await tester.tap(find.byKey(const Key('onboarding-next')));
        await tester.pumpAndSettle();

        // Step 2 shows capabilities + Back + Next + Skip.
        expect(find.byKey(const Key('onboarding-back')), findsOneWidget);
        await tester.tap(find.byKey(const Key('onboarding-next')));
        await tester.pumpAndSettle();

        // Step 3 requires both Terms and Privacy checkboxes before Sign In enables.
        final signInFinder = find.byKey(const Key('native-sign-in-button'));
        expect(signInFinder, findsOneWidget);
        expect(tester.widget<FilledButton>(signInFinder).onPressed, isNull);
        await tester.tap(find.byKey(const Key('onboarding-terms-checkbox')));
        await tester.pumpAndSettle();
        expect(tester.widget<FilledButton>(signInFinder).onPressed, isNull);
        await tester.tap(find.byKey(const Key('onboarding-privacy-checkbox')));
        await tester.pumpAndSettle();
        expect(tester.widget<FilledButton>(signInFinder).onPressed, isNotNull);
        expect(find.text('Sign in with your Asodya account'), findsOneWidget);
      },
    );

    testWidgets(
      'pre-login consent skips onboarding on relaunch and auto-syncs after login',
      (tester) async {
        final fakeStorage = FakeSecureStorage();
        final store = NativeSessionStore(storage: fakeStorage);
        final prefs = _MemoryPrefs();
        final consentStore = LegalConsentStore(
          preferences: prefs,
          nativeStore: store,
        );
        await consentStore.savePreLoginAcceptance();
        expect(prefs.read(LegalConsentStore.acknowledgedKey), 'true');
        final saved = await consentStore.readRecord();
        expect(saved?.termsOfService, isTrue);
        expect(saved?.privacyPolicy, isTrue);
        expect(saved?.synced, isFalse);

        // Relaunching NativeEntryPage skips straight to Sign In.
        final adapter = AuthApiAdapter(sessionStore: store);
        final session = SessionService(isNative: true, sessionStore: store);
        final sessionCtrl = SessionController(service: session);
        final auth = AuthService(adapter, session: session);
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: NativeEntryPage(
              auth: auth,
              session: sessionCtrl,
              consentStore: consentStore,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('native-onboarding')), findsNothing);
        expect(find.text('Sign in with your Asodya account'), findsOneWidget);

        // LegalAcceptanceController syncs unsynced pre-login consent via API.
        final acceptedTypes = <String>[];
        final legalApi = LegalApiAdapter(
          baseUrl: 'https://fixture.test',
          client: MockClient((request) async {
            if (request.method == 'POST' &&
                request.url.path.endsWith('/legal/accept')) {
              final body = jsonDecode(request.body) as Map<String, dynamic>;
              acceptedTypes.add(body['document_type'] as String);
              return http.Response(
                jsonEncode({
                  'message': 'Accepted',
                  'data': {
                    'document_type': body['document_type'],
                    'version': '2026-09-14',
                    'accepted_at': '2026-12-26T10:00:00Z',
                  },
                }),
                200,
                headers: const {'content-type': 'application/json'},
              );
            }
            final allAccepted = acceptedTypes.length >= 2;
            return http.Response(
              jsonEncode({
                'message': 'Status',
                'data': {
                  for (final type in ['terms_of_service', 'privacy_policy'])
                    type: {
                      'accepted': allAccepted,
                      'version': allAccepted ? '2026-09-14' : null,
                      'accepted_at': allAccepted
                          ? '2026-12-26T10:00:00Z'
                          : null,
                      'current_version': '2026-09-14',
                    },
                },
              }),
              200,
              headers: const {'content-type': 'application/json'},
            );
          }),
        );
        final controller = LegalAcceptanceController(
          api: legalApi,
          consentStore: consentStore,
        );
        addTearDown(controller.dispose);
        await controller.refresh();
        expect(acceptedTypes, ['terms_of_service', 'privacy_policy']);
        expect(controller.status?.pending, isEmpty);
        final syncedRecord = await consentStore.readRecord();
        expect(syncedRecord?.synced, isTrue);
      },
    );

    testWidgets('shows a safe message when starting sign-in fails', (
      tester,
    ) async {
      final fakeStorage = FakeSecureStorage();
      final store = NativeSessionStore(storage: fakeStorage);
      final prefs = _MemoryPrefs();
      final consentStore = LegalConsentStore(
        preferences: prefs,
        nativeStore: store,
      );
      final adapter = AuthApiAdapter(
        sessionStore: store,
        nativePlatform: () => 'unsupported',
      );
      final session = SessionService(isNative: true, sessionStore: store);
      final sessionCtrl = SessionController(service: session);
      final auth = AuthService(adapter, session: session);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: NativeEntryPage(
            auth: auth,
            session: sessionCtrl,
            consentStore: consentStore,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Skip Steps 1-2 to reach the mandatory legal gate on Step 3.
      await tester.tap(find.byKey(const Key('onboarding-skip')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onboarding-terms-checkbox')));
      await tester.tap(find.byKey(const Key('onboarding-privacy-checkbox')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('native-sign-in-button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Could not open sign-in. Please try again.'),
        findsOneWidget,
      );
      expect(
        find.text('Native Cortex sign-in is unavailable on this platform.'),
        findsNothing,
      );
    });

    testWidgets(
      'Timeout on status check leaves action buttons enabled for retry',
      (tester) async {
        final fakeStorage = FakeSecureStorage();
        final store = NativeSessionStore(storage: fakeStorage);
        await store.writePendingHandoff(
          jsonEncode({
            'handoff_id': 'h-slow',
            'secret': 's-slow',
            'challenge': 'c-slow',
            'created_at': DateTime.now().toUtc().toIso8601String(),
          }),
        );

        final hangingClient = MockClient((request) async {
          await Future.delayed(const Duration(milliseconds: 50));
          return http.Response('{}', 200);
        });

        final adapter = AuthApiAdapter(
          httpClient: hangingClient,
          sessionStore: store,
        );
        final session = SessionService(isNative: true, sessionStore: store);
        final sessionCtrl = SessionController(service: session);
        final auth = AuthService(adapter, session: session);

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: NativeEntryPage(auth: auth, session: sessionCtrl),
          ),
        );
        await tester.pumpAndSettle();

        // Verify match code card is visible:
        expect(find.byType(Card), findsOneWidget);
        // Buttons for finish and cancel must be present and enabled:
        final finishBtn = tester.widget<FilledButton>(
          find.byType(FilledButton),
        );
        final cancelBtn = tester.widget<TextButton>(
          find.widgetWithText(TextButton, 'Cancel login'),
        );
        expect(finishBtn.onPressed, isNotNull);
        expect(cancelBtn.onPressed, isNotNull);
      },
    );
  });

  group('Cortex #85 30-Minute No-Record Expiry & Clock Control', () {
    test(
      'fresh attempt (<30m) preserves HANDOFF_NOT_FINISHED status',
      () async {
        final baseTime = DateTime.utc(2026, 11, 26, 12, 0, 0);
        var currentTime = baseTime;
        final fakeStorage = FakeSecureStorage();
        final store = NativeSessionStore(storage: fakeStorage);
        final adapter = AuthApiAdapter(
          sessionStore: store,
          clock: () => currentTime,
          httpClient: MockClient((request) async {
            return http.Response(
              jsonEncode({
                'status': 'error',
                'data': {'code': 'HANDOFF_NOT_FINISHED'},
              }),
              400,
              headers: {'content-type': 'application/json'},
            );
          }),
        );

        await adapter.prepareNativeLogin();
        // Advance clock by 10 minutes (fresh):
        currentTime = baseTime.add(const Duration(minutes: 10));

        await expectLater(
          adapter.finishNativeLogin(),
          throwsA(
            isA<NativeHandoffException>().having(
              (e) => e.code,
              'code',
              'HANDOFF_NOT_FINISHED',
            ),
          ),
        );
      },
    );

    test('exact 30 minute boundary maps to HANDOFF_EXPIRED', () async {
      final baseTime = DateTime.utc(2026, 11, 26, 12, 0, 0);
      var currentTime = baseTime;
      final fakeStorage = FakeSecureStorage();
      final store = NativeSessionStore(storage: fakeStorage);
      final adapter = AuthApiAdapter(
        sessionStore: store,
        clock: () => currentTime,
        httpClient: MockClient((request) async {
          return http.Response(
            jsonEncode({
              'status': 'error',
              'data': {'code': 'HANDOFF_NOT_FINISHED'},
            }),
            400,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      await adapter.prepareNativeLogin();
      // Advance clock by exactly 30 minutes:
      currentTime = baseTime.add(const Duration(minutes: 30));

      await expectLater(
        adapter.finishNativeLogin(),
        throwsA(
          isA<NativeHandoffException>().having(
            (e) => e.code,
            'code',
            'HANDOFF_EXPIRED',
          ),
        ),
      );
    });

    test('expired attempt (>30m) maps to HANDOFF_EXPIRED', () async {
      final baseTime = DateTime.utc(2026, 11, 26, 12, 0, 0);
      var currentTime = baseTime;
      final fakeStorage = FakeSecureStorage();
      final store = NativeSessionStore(storage: fakeStorage);
      final adapter = AuthApiAdapter(
        sessionStore: store,
        clock: () => currentTime,
        httpClient: MockClient((request) async {
          return http.Response(
            jsonEncode({
              'status': 'error',
              'data': {'code': 'HANDOFF_NOT_FINISHED'},
            }),
            400,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      await adapter.prepareNativeLogin();
      // Advance clock by 35 minutes:
      currentTime = baseTime.add(const Duration(minutes: 35));

      await expectLater(
        adapter.finishNativeLogin(),
        throwsA(
          isA<NativeHandoffException>().having(
            (e) => e.code,
            'code',
            'HANDOFF_EXPIRED',
          ),
        ),
      );
    });

    test('restored valid old attempt respects 30m boundary', () async {
      final baseTime = DateTime.utc(2026, 11, 26, 12, 0, 0);
      var currentTime = baseTime;
      final fakeStorage = FakeSecureStorage();
      final store = NativeSessionStore(storage: fakeStorage);
      final adapter = AuthApiAdapter(
        sessionStore: store,
        clock: () => currentTime,
        httpClient: MockClient((request) async {
          return http.Response(
            jsonEncode({
              'status': 'error',
              'data': {'code': 'HANDOFF_NOT_FINISHED'},
            }),
            400,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      // Write pre-existing valid handoff timestamped at baseTime:
      await store.writePendingHandoff(
        jsonEncode({
          'handoff_id': 'valid-old-handoff',
          'secret': 'valid-old-secret',
          'challenge': 'Yw3NKWbEM2aRElRIu7JbT_QSpJxzLbLIq8G4WBvXEN0',
          'created_at': baseTime.toIso8601String(),
        }),
      );

      // 1. Restored when 15 minutes old:
      currentTime = baseTime.add(const Duration(minutes: 15));
      final freshRestored = await adapter.restoreNativeLogin();
      expect(freshRestored, isNotNull);
      expect(freshRestored!.matchCode, 'MMG4');
      await expectLater(
        adapter.finishNativeLogin(),
        throwsA(
          isA<NativeHandoffException>().having(
            (e) => e.code,
            'code',
            'HANDOFF_NOT_FINISHED',
          ),
        ),
      );

      // 2. Clock moves to 31 minutes old:
      currentTime = baseTime.add(const Duration(minutes: 31));
      await expectLater(
        adapter.finishNativeLogin(),
        throwsA(
          isA<NativeHandoffException>().having(
            (e) => e.code,
            'code',
            'HANDOFF_EXPIRED',
          ),
        ),
      );
    });

    test(
      'legacy or malformed timestamp is not assumed fresh and maps to HANDOFF_EXPIRED',
      () async {
        final fakeStorage = FakeSecureStorage();
        final store = NativeSessionStore(storage: fakeStorage);
        final adapter = AuthApiAdapter(
          sessionStore: store,
          httpClient: MockClient((request) async {
            return http.Response(
              jsonEncode({
                'status': 'error',
                'data': {'code': 'HANDOFF_NOT_FINISHED'},
              }),
              400,
              headers: {'content-type': 'application/json'},
            );
          }),
        );

        // Legacy payload with no created_at:
        await store.writePendingHandoff(
          jsonEncode({
            'handoff_id': 'legacy-handoff',
            'secret': 'legacy-secret',
            'challenge': 'Yw3NKWbEM2aRElRIu7JbT_QSpJxzLbLIq8G4WBvXEN0',
          }),
        );

        final legacyRestored = await adapter.restoreNativeLogin();
        expect(legacyRestored, isNotNull);
        expect(legacyRestored!.matchCode, 'MMG4');

        await expectLater(
          adapter.finishNativeLogin(),
          throwsA(
            isA<NativeHandoffException>().having(
              (e) => e.code,
              'code',
              'HANDOFF_EXPIRED',
            ),
          ),
        );

        // Malformed timestamp:
        await store.writePendingHandoff(
          jsonEncode({
            'handoff_id': 'malformed-handoff',
            'secret': 'malformed-secret',
            'challenge': 'Yw3NKWbEM2aRElRIu7JbT_QSpJxzLbLIq8G4WBvXEN0',
            'created_at': 'not-a-valid-date-string',
          }),
        );

        await expectLater(
          adapter.finishNativeLogin(),
          throwsA(
            isA<NativeHandoffException>().having(
              (e) => e.code,
              'code',
              'HANDOFF_EXPIRED',
            ),
          ),
        );
      },
    );

    test('restored handoff uses exact FINAL MMG4 match-code vector', () async {
      final fakeStorage = FakeSecureStorage();
      final store = NativeSessionStore(storage: fakeStorage);
      await store.writePendingHandoff(
        jsonEncode({
          'handoff_id': 'synthetic-handoff',
          'secret': 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8',
          'challenge': 'Yw3NKWbEM2aRElRIu7JbT_QSpJxzLbLIq8G4WBvXEN0',
        }),
      );
      final attempt = await AuthApiAdapter(
        sessionStore: store,
      ).restoreNativeLogin();
      expect(attempt!.matchCode, 'MMG4');
    });

    testWidgets(
      'genuine hanging status times out at 15s and enables finish and cancel',
      (tester) async {
        final fakeStorage = FakeSecureStorage();
        final store = NativeSessionStore(storage: fakeStorage);
        await store.writePendingHandoff(
          jsonEncode({
            'handoff_id': 'synthetic-handoff',
            'secret': 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8',
            'challenge': 'Yw3NKWbEM2aRElRIu7JbT_QSpJxzLbLIq8G4WBvXEN0',
          }),
        );
        final client = MockClient((_) => Completer<http.Response>().future);
        final service = SessionService(isNative: true, sessionStore: store);
        final auth = AuthService(
          AuthApiAdapter(sessionStore: store, httpClient: client),
          session: service,
        );
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: NativeEntryPage(
              auth: auth,
              session: SessionController(service: service),
            ),
          ),
        );
        await tester.pump();
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNull,
        );
        await tester.pump(const Duration(seconds: 15));
        await tester.pump();
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNotNull,
        );
        expect(
          tester
              .widget<TextButton>(
                find.widgetWithText(TextButton, 'Cancel login'),
              )
              .onPressed,
          isNotNull,
        );
        expect(await store.readPendingHandoff(), isNotNull);
      },
    );
  });
}
