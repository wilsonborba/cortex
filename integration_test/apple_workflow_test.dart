// Real Apple renderer/plugin fixture. All HTTP is deterministic and intercepted;
// this never logs in to production or sends synthetic credentials to a server.
import 'apple_startup_test.dart' as startup;
import 'dart:convert';
import 'dart:io';
import 'package:cortex/core/utils/file_picker.dart';
import 'package:cortex/dal/local/native_session_store.dart';
import 'package:cortex/dal/local/android_voice_recorder.dart';
import 'package:flutter/services.dart';
import 'package:cortex/dal/remote/auth_api_adapter.dart';
import 'package:cortex/dal/remote/cortex_api.dart';
import 'package:cortex/domain/services/auth_service.dart';
import 'package:cortex/domain/services/chat_controller.dart';
import 'package:cortex/domain/services/session_controller.dart';
import 'package:cortex/domain/services/session_service.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/router.dart';
import 'package:cortex/presentation/frontend/screens/chat/chat_screen.dart';
import 'package:cortex/presentation/frontend/shell/details_panel.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import '../test/chat/chat_test.dart' as fixture;
import '../test/chat/chat_list_test.dart' as sidebar;

void main() {
  startup.main();
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Apple Keychain, attachment chat and native-sized sidebar fixture',
    (tester) async {
      final receipt = <String, Object?>{
        'environment':
            'isolated native UI with intercepted HTTP; not production acceptance',
        'platform': Platform.operatingSystem,
      };
      const store = NativeSessionStore();
      await store.clearSession();
      await store.writeSession(
        sid: 'isolated-apple-fixture-session',
        csrf: 'isolated-apple-fixture-csrf',
      );
      try {
        const reopened = NativeSessionStore();
        expect(
          await reopened.readSessionId(),
          'isolated-apple-fixture-session',
        );
        expect(await reopened.readCsrfToken(), 'isolated-apple-fixture-csrf');
        receipt['real_keychain_roundtrip'] = true;
        expect(await reopened.localizedCountryName('TH'), isNotEmpty);
        receipt['native_country_channel'] = true;
        if (Platform.isIOS) {
          final recorder = AndroidVoiceRecorder();
          final permission = await recorder.requestPermission();
          expect(
            permission.granted,
            isTrue,
            reason:
                'CI grants this app-only simulator microphone permission before launch',
          );
          receipt['simulator_microphone_permission_channel'] = true;
          final samples = <int>[];
          final subscription = recorder.samples.listen((sample) {
            if (sample.type == 'level') samples.add(sample.peak);
          });
          try {
            final id = await recorder.start();
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(seconds: 1)),
            );
            final clip = await recorder.stop(id);
            expect(clip.bytes, isNotEmpty);
            expect(clip.contentType, 'audio/mp4');
            expect(samples.every((peak) => peak >= 0 && peak <= 32767), isTrue);
            receipt['simulator_actual_audio_capture'] = {
              'bytes': clip.bytes.length,
              'samples': samples.length,
              'duration_ms': clip.duration.inMilliseconds,
            };
            clip.clear();
          } on PlatformException catch (error) {
            if (!{
              'capture_failed',
              'capture_unavailable',
            }.contains(error.code)) {
              rethrow;
            }
            receipt['simulator_audio_hardware_blocker'] = error.code;
          } finally {
            await subscription.cancel();
          }
        }

        final session = SessionController(
          service: const SessionService(isNative: true, sessionStore: store),
        );
        await session.refresh();
        expect(session.signedIn, isTrue);
        final api = fixture.Api()
          ..streamFor = (_) => fixture.stream(
            middle: [
              fixture.sse(5, 'token', {
                'text': 'Fixture response: a triangle has three sides.',
              }),
            ],
          );
        final cortex = CortexApi(
          baseUrl: 'https://api.test/apps/cortex/v1',
          client: api.client,
        );
        final chat = ChatController(api: cortex);
        await tester.pumpWidget(
          MaterialApp(
            theme: cortexTheme(Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ChatScreen(
                api: cortex,
                details: DetailsController(),
                controller: chat,
                picker: () async => <PickedFile>[
                  (
                    name: 'geometry-fixture.txt',
                    contentType: 'text/plain',
                    bytes: Uint8List.fromList(
                      utf8.encode('A triangle has three sides.'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(chat.modelCatalogFailed, isFalse);
        await tester.tap(find.byKey(const Key('attach')));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(find.textContaining('geometry-fixture.txt'), findsWidgets);
        await tester.enterText(
          find.byKey(const Key('composer-text')),
          'Use the attached geometry note.',
        );
        await tester.tap(find.byKey(const Key('send')));
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(
          chat.exchanges.last.output.answer.toString(),
          'Fixture response: a triangle has three sides.',
        );
        expect(
          api.requests.where((r) => r.$1 == 'POST' && r.$2 == '/files'),
          hasLength(1),
        );
        final sent = api.requests.singleWhere(
          (r) => r.$1 == 'POST' && r.$2 == '/chats',
        );
        expect(jsonDecode(sent.$3).toString(), contains('r-1'));
        receipt['actual_attachment_ui_with_fixture_picker'] = true;
        receipt['actual_chat_ui_with_fixture_sse'] = true;
        if (Platform.isIOS) {
          await binding.takeScreenshot('apple-fixture-chat');
        }
        await tester.pumpWidget(const SizedBox.shrink());
        chat.dispose();
        final list = sidebar.Api();
        final authClient = MockClient(
          (request) async => http.Response(
            jsonEncode({
              'message': '',
              'data': {'email': 'apple-qa@example.invalid'},
            }),
            200,
          ),
        );
        final router = buildRouter(
          session: session,
          auth: AuthService(AuthApiAdapter(httpClient: authClient)),
          api: list.cortex,
          initialLocation: '/v1/chats',
          isNativeApp: true,
          emailLoader: () async => 'apple-qa@example.invalid',
        );
        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router,
            theme: cortexTheme(Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        );
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        final size = MediaQuery.sizeOf(
          tester.element(find.byKey(const ValueKey('workspace'))),
        );
        receipt['actual_logical_width'] = size.width;
        receipt['actual_logical_height'] = size.height;
        if (size.width >= 1000) {
          expect(find.byKey(Key('chat-title-${sidebar.a}')), findsOneWidget);
          await tester.tap(find.byKey(const Key('sidebar-toggle')));
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.byKey(const Key('rail')), findsOneWidget);
          await tester.tap(find.byKey(const Key('sidebar-toggle')));
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.byKey(Key('chat-title-${sidebar.a}')), findsOneWidget);
          receipt['sidebar_collapse_and_restore'] = true;
        } else if (size.width < 600) {
          await tester.tap(find.byKey(const Key('drawer-button')));
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.byKey(Key('chat-title-${sidebar.a}')), findsOneWidget);
          await tester.tap(find.byKey(const Key('sidebar-toggle')));
          await tester.pump(const Duration(milliseconds: 400));
          receipt['compact_drawer_open_and_close'] = true;
        } else {
          expect(find.byKey(const Key('rail')), findsOneWidget);
          receipt['tablet_navigation_rail'] = true;
        }
        if (Platform.isIOS) {
          await binding.takeScreenshot('apple-fixture-workspace');
        }
        binding.reportData = {...binding.reportData ?? {}, 'workflow': receipt};
        await tester.pumpWidget(const SizedBox.shrink());
        router.dispose();
        session.dispose();
      } finally {
        await store.clearSession();
      }
    },
    skip: !Platform.isIOS && !Platform.isMacOS,
  );
}
