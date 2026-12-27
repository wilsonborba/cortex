import 'package:asodya_ui/asodya_ui.dart';
import 'package:cortex/presentation/frontend/theme/tokens.dart';
import 'dart:async';
import 'dart:convert';
import 'package:cortex/core/utils/return_path.dart';
import 'package:cortex/dal/remote/auth_api_adapter.dart';
import 'package:cortex/dal/remote/cortex_api.dart';
import 'package:cortex/presentation/frontend/preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'account_settings_test.dart' show Store;
import 'package:cortex/domain/services/auth_service.dart';
import 'package:cortex/domain/services/session_controller.dart';
import 'package:cortex/domain/services/session_service.dart';
import 'package:cortex/domain/models/remote_cli.dart';
import 'package:cortex/domain/models/api.dart';
import 'package:cortex/domain/services/remote_cli_gateway.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/router.dart';
import 'package:cortex/presentation/frontend/shell/details_panel.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:cortex/core/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

bool signedIn = false;

class _RemoteGateway implements RemoteCliGateway {
  @override
  Future<List<RemoteCliSession>> sessions() async => const [];
  @override
  Stream<RemoteCliEvent> events(String sessionId, {required int after}) =>
      const Stream.empty();
  @override
  Future<int?> sendPrompt(
    String sessionId,
    String prompt, {
    List<String> fileIds = const [],
  }) async => null;
  @override
  Future<void> answerApproval(
    String sessionId,
    String approvalId, {
    required bool approved,
  }) async {}
  @override
  Future<int> cancel(String sessionId, {String? turnId}) async => 41;
  @override
  Future<String> uploadFile({
    required String name,
    required List<int> bytes,
    required String contentType,
  }) async => 'unused';

  @override
  Future<DownloadedFileContent> fileContent(
    String fileId, {
    int maxBytes = 5 * 1024 * 1024,
  }) async =>
      const DownloadedFileContent(contentType: 'image/png', bytes: [1, 2]);

  @override
  Future<void> deleteSession(String sessionId) async {}
}

class FakeAuth extends AuthService {
  FakeAuth() : super(AuthApiAdapter());
  final returns = <String?>[];
  @override
  Future<void> signIn({String? returnPath}) async {
    returns.add(returnPath);
    if (returnPath != null) saveReturnPath(returnPath);
  }

  @override
  Future<bool> consumeReturn(Uri uri) async {
    signedIn = uri.queryParameters['auth_exchange_token'] == 'good';
    return signedIn;
  }

  @override
  Future<void> signOut() async {}
}

const sid = '0190d3c6-1b2c-7a3d-8e4f-5a6b7c8d9e0f';
const oid = '0190d3c6-1b2c-7a3d-8e4f-5a6b7c8d9e10';

Future<(GoRouter, FakeAuth, DetailsController)> pump(
  WidgetTester tester,
  String location, {
  Size size = const Size(1200, 800),
  bool settle = true,
  RemoteCliGateway? remoteGateway,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final session = SessionController(
    service: SessionService(cookieReader: () => signedIn ? 'csrf' : null),
  );
  await session.refresh();
  final auth = FakeAuth();
  final details = DetailsController();
  final router = buildRouter(
    isNativeApp: false,
    session: session,
    auth: auth,
    details: details,
    initialLocation: location,
    emailLoader: () async => null,
    remoteGateway: remoteGateway,
    screen: (_, title) => Center(child: Text('screen: $title')),
  );
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      theme: cortexTheme(Brightness.dark),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
  // The sign in spinner repeats, so that page is pumped frame by frame.
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 500));
  }
  return (router, auth, details);
}

String path(GoRouter r) => r.routerDelegate.currentConfiguration.uri.toString();

void main() {
  setUp(() => signedIn = true);

  testWidgets('every signed-in path opens its screen', (tester) async {
    final cases = {
      '/v1/chats': 'Chats',
      '/v1/chats/temporary': 'Temporary chat',
      '/v1/chats/$sid': 'Chats',
      '/v1/chats/$sid/outputs/$oid': 'Output',
      '/v1/settings/memory': 'Memory',
      '/v1/settings/memory/tag:t1': 'Memory',
      '/v1/settings/personas': 'Personas',
      '/v1/settings/personas/new': 'New persona',
      '/v1/settings/personas/p-1': 'Personas',
      '/v1/usage': 'Usage',
      '/v1/usage/timing': 'Timing',
      '/v1/usage/stats': 'Statistics',
      '/v1/usage/events': 'Events',
      '/v1/remote': 'Remote sessions',
    };
    for (final MapEntry(key: location, value: title) in cases.entries) {
      final (router, _, _) = await pump(tester, location);
      expect(find.text('screen: $title'), findsOneWidget, reason: location);
      expect(path(router), location);
    }
  });

  testWidgets('old Memory and Personas paths redirect into Settings', (
    tester,
  ) async {
    final cases = {
      '/v1/memory': '/v1/settings/memory',
      '/v1/memory/tag:t1?view=list': '/v1/settings/memory/tag:t1?view=list',
      '/v1/personas': '/v1/settings/personas',
      '/v1/personas/new': '/v1/settings/personas/new',
      '/v1/personas/p-1': '/v1/settings/personas/p-1',
    };
    for (final MapEntry(key: old, value: moved) in cases.entries) {
      final (router, _, _) = await pump(tester, old);
      expect(path(router), moved, reason: old);
    }
  });

  testWidgets('settings tabs: General, Memory and Personas have paths', (
    tester,
  ) async {
    final (router, _, _) = await pump(tester, '/v1/settings');
    expect(find.byKey(const Key('settings-tabs')), findsOneWidget);
    expect(tester.getSize(find.byKey(const Key('settings-tabs'))).width, 200);
    await tester.tap(
      find.byKey(const Key('settings-tab-/v1/settings/personas')),
    );
    await tester.pumpAndSettle();
    expect(path(router), '/v1/settings/personas');
    expect(find.text('screen: Personas'), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings-tab-/v1/settings/memory')));
    await tester.pumpAndSettle();
    expect(path(router), '/v1/settings/memory');
    await tester.tap(find.byKey(const Key('settings-tab-/v1/settings')));
    await tester.pumpAndSettle();
    expect(path(router), '/v1/settings');
  });

  testWidgets('home paths, the root redirect and unknown paths', (
    tester,
  ) async {
    var (router, _, _) = await pump(tester, '/');
    expect(path(router), '/v1/home');
    for (final section in homeSections) {
      (router, _, _) = await pump(tester, '/v1/home/$section');
      expect(find.text('Page not found'), findsNothing, reason: section);
    }
    for (final bad in [
      '/v1/nothing',
      '/v1/home/other',
      '/v1/chats/not-a-uuid',
      '/v1/chats/$sid/outputs/x',
    ]) {
      await pump(tester, bad);
      expect(find.text('Page not found'), findsOneWidget, reason: bad);
      expect(find.text('Go to chats'), findsOneWidget);
    }
  });

  testWidgets('a signed-out visitor logs in and returns to the same path', (
    tester,
  ) async {
    signedIn = false;
    var (router, auth, _) = await pump(
      tester,
      '/v1/memory/tag:t1?view=list',
      settle: false,
    );
    expect(auth.returns, ['/v1/memory/tag:t1?view=list']);
    expect(find.text('Signing you in\u00a0\u2026'), findsOneWidget);
    // The SSO comes back to /sync with the token; the token then leaves the URL.
    (router, auth, _) = await pump(tester, '/sync?auth_exchange_token=good');
    expect(path(router), '/v1/settings/memory/tag:t1?view=list');
    expect(path(router), isNot(contains('auth_exchange_token')));
    expect(find.text('screen: Memory'), findsOneWidget);
  });

  testWidgets(
    'remote route is account protected and preserves its return path',
    (tester) async {
      final gateway = _RemoteGateway();
      expect(isProtected('/v1/remote'), isTrue);
      expect(isProtected('/v1/remote/session-1'), isTrue);
      expect(isProtected('/v1/remotely'), isFalse);

      var (router, _, _) = await pump(
        tester,
        '/v1/remote',
        remoteGateway: gateway,
      );
      expect(path(router), '/v1/remote');
      expect(find.text('screen: Remote sessions'), findsOneWidget);
      expect(find.byKey(const Key('nav-/v1/remote')), findsOneWidget);

      final (shellRouter, _, _) = await pump(
        tester,
        '/v1/chats',
        remoteGateway: gateway,
      );
      await tester.tap(find.byKey(const Key('nav-/v1/remote')));
      await tester.pumpAndSettle();
      expect(path(shellRouter), '/v1/remote');
      expect(find.text('screen: Remote sessions'), findsOneWidget);

      signedIn = false;
      final (signedOutRouter, auth, _) = await pump(
        tester,
        '/v1/remote',
        settle: false,
        remoteGateway: gateway,
      );
      expect(auth.returns, ['/v1/remote']);
      expect(path(signedOutRouter), '/v1/login?from=%2Fv1%2Fremote');
    },
  );

  testWidgets(
    'expanded: 260 px sidebar, one primary, log out at the bottom, 320 px details',
    (tester) async {
      final (_, _, details) = await pump(tester, '/v1/chats');
      expect(
        tester.getSize(find.byKey(const Key('sidebar'))).width,
        Space.sidebarWidth,
      );
      expect(find.text('New chat'), findsOneWidget);
      expect(find.text('Log out'), findsNothing);
      expect(find.byKey(const Key('account-button')), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const Key('account-button'))).dy,
        greaterThan(tester.getTopLeft(find.text('Remote sessions')).dy),
      );
      details.show(const Text('step detail'));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(const Key('details-panel'))).width, 320);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('details-panel')), findsNothing);
      // The hamburger collapses the sidebar to the rail and expands it again.
      await tester.tap(find.byKey(const Key('sidebar-toggle')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('rail')), findsOneWidget);
      expect(find.byKey(const Key('sidebar')), findsNothing);
      await tester.tap(find.byKey(const Key('sidebar-toggle')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sidebar')), findsOneWidget);
    },
  );

  testWidgets('medium: right drawer instead of rail and details in a sheet', (tester) async {
    final (_, _, details) = await pump(
      tester,
      '/v1/usage',
      size: const Size(800, 800),
    );
    expect(find.byKey(const Key('rail')), findsNothing);
    expect(find.byKey(const Key('sidebar')), findsNothing);
    expect(find.byKey(const Key('drawer-button')), findsOneWidget);
    details.show(const Text('source detail'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('details-sheet')), findsOneWidget);
  });

  testWidgets('compact: drawer navigation and account footer', (tester) async {
    final (router, _, _) = await pump(
      tester,
      '/v1/chats',
      size: const Size(400, 800),
    );
    expect(find.byType(NavigationBar), findsNothing);
    await tester.tap(find.byKey(const Key('drawer-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('account-button')), findsOneWidget);
    expect(find.text('Remote sessions'), findsOneWidget);
    await tester.tap(find.byKey(const Key('account-button')));
    await tester.pumpAndSettle();
    // Rule 29 single-line version stamp (`v{version} · YYYY-MM-DD HH:mm:ss ICT`).
    final versionLabel = tester.widget<AsodyaVersionLabel>(
      find.byKey(const Key('account-version')),
    );
    expect(versionLabel.version, AppSettings.appVersion);
    expect(versionLabel.formattedText, AppSettings.formattedVersionLabel);
    expect(AppSettings.buildVersion, AppSettings.formattedVersionLabel);
    expect(
      AppSettings.formattedVersionLabel,
      matches(RegExp(r'^v\S+ \u00B7 \d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2} ICT$')),
    );
    await tester.tap(find.byKey(const Key('account-usage')));
    await tester.pumpAndSettle();
    expect(path(router), '/v1/settings/usage');
  });

  testWidgets('user event chat_deleted closes active chat route', (
    tester,
  ) async {
    signedIn = true;
    const chatId = '01a24afc-541f-73a4-9196-833c899b68e3';
    final events = StreamController<List<int>>();
    final api = CortexApi(
      baseUrl: 'https://api.test/apps/cortex/v1',
      client: MockClient.streaming((req, _) async {
        final p = req.url.path.replaceFirst('/apps/cortex/v1', '');
        if (p == '/me/events') {
          return http.StreamedResponse(
            events.stream,
            200,
            headers: {'content-type': 'text/event-stream'},
          );
        }
        if (p == '/models') {
          return http.StreamedResponse(
            Stream.value(
              utf8.encode('{"message":"","data":{"max_input_tokens":5120}}'),
            ),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (p == '/me/settings') {
          return http.StreamedResponse(
            Stream.value(
              utf8.encode(
                '{"message":"","data":{"effort":"low","memory_scope":"local"}}',
              ),
            ),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (p == '/chats/$chatId') {
          return http.StreamedResponse(
            Stream.value(
              utf8.encode(
                '{"message":"","data":{"chat":{"session_id":"$chatId","title":"Test"},"inputs":[],"outputs":[]}}',
              ),
            ),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"message":"","data":[]}')),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    final session = SessionController(
      service: SessionService(cookieReader: () => 'fake-cookie'),
    );
    await session.refresh();
    final router = buildRouter(
      isNativeApp: false,
      session: session,
      auth: FakeAuth(),
      api: api,
      remoteGateway: _RemoteGateway(),
      emailLoader: () async => 'reader@example.test',
      initialLocation: '/v1/chats/$chatId',
    );
    await tester.pumpWidget(
      PreferencesScope(
        preferences: Preferences(store: Store()),
        child: MaterialApp.router(
          theme: cortexTheme(Brightness.dark),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(path(router), '/v1/chats/$chatId');
    expect(events.hasListener, isTrue);
    events.add(
      utf8.encode(
        'id: 1\nevent: chat_deleted\ndata: {"message":"Deleted","data":{"session_id":"$chatId"}}\n\n',
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(path(router), '/v1/chats');
    await events.close();
  });
}
