import 'dart:async';
import 'dart:convert';

import 'package:cortex/dal/remote/auth_api_adapter.dart';
import 'package:cortex/dal/remote/cortex_api.dart';
import 'package:cortex/dal/remote/remote_cli_api.dart';
import 'package:cortex/domain/services/auth_service.dart';
import 'package:cortex/domain/services/session_controller.dart';
import 'package:cortex/domain/services/session_service.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/router.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _ValidationAdapter extends AuthApiAdapter {
  _ValidationAdapter(this.result, {this.pending});

  final bool? result;
  final Completer<bool?>? pending;
  int checks = 0;

  @override
  Future<bool?> validateSession() {
    checks++;
    return pending?.future ?? Future.value(result);
  }
}

class _Auth extends AuthService {
  _Auth(super.adapter);

  final returnPaths = <String?>[];

  @override
  Future<void> signIn({String? returnPath}) async {
    returnPaths.add(returnPath);
  }
}

Future<
  ({GoRouter router, SessionController session, _Auth auth, CortexApi api})
>
_mount(
  WidgetTester tester, {
  required String body,
  required int status,
  required bool? validation,
  Completer<bool?>? pendingValidation,
  String location = '/v1/chats?tab=recent',
  RemoteCliApi? remoteApi,
}) async {
  tester.view.physicalSize = const Size(900, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final session = SessionController(
    service: SessionService(cookieReader: () => 'stale-readable-csrf'),
  );
  await session.refresh();
  final adapter = _ValidationAdapter(validation, pending: pendingValidation);
  final auth = _Auth(adapter);
  final api = CortexApi(
    baseUrl: 'https://gateway.test/apps/cortex/v1',
    client: MockClient(
      (_) async => http.Response(
        jsonEncode({'detail': body}),
        status,
        headers: const {'content-type': 'application/json'},
      ),
    ),
  );
  final router = buildRouter(
    session: session,
    auth: auth,
    api: api,
    initialLocation: location,
    isNativeApp: false,
    remoteGateway: remoteApi,
    emailLoader: () async => null,
    screen: (_, title) => Center(child: Text(title)),
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      theme: cortexTheme(Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
  await tester.pumpAndSettle();
  return (router: router, session: session, auth: auth, api: api);
}

Future<void> _requestChats(CortexApi api) async {
  try {
    await api.chats();
  } on Exception {
    // The routed request remains a normal API error after session handling.
  }
}

Future<void> _requestMutation(CortexApi api) async {
  try {
    await api.patchChat('0190d3c6-1b2c-7a3d-8e4f-5a6b7c8d9e0f', {
      'title': 'Renamed',
    });
  } on Exception {
    // The mutation remains an API error after the safe session probe.
  }
}

void main() {
  const missing = 'Missing Authentications Parameters...';

  test(
    'gateway read-session check distinguishes dead, live, and unknown',
    () async {
      for (final scenario in [
        (status: 200, body: '{"data":{"id":"user-1"}}', expected: true),
        (status: 403, body: '{"detail":"$missing"}', expected: false),
        (
          status: 403,
          body: '{"detail":"Forbidden: Admin access required."}',
          expected: null,
        ),
        (
          status: 503,
          body: '{"detail":"Session lookup unavailable"}',
          expected: null,
        ),
      ]) {
        final client = MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/user/info/v1/');
          return http.Response(
            scenario.body,
            scenario.status,
            headers: const {'content-type': 'application/json'},
          );
        });
        final adapter = AuthApiAdapter(
          apiForAppsBaseUrl: 'https://gateway.test',
          httpClient: client,
        );

        expect(await adapter.validateSession(), scenario.expected);
      }
    },
  );

  testWidgets(
    'dead readable csrf redirects once and preserves the protected return URI',
    (tester) async {
      final mounted = await _mount(
        tester,
        body: missing,
        status: 403,
        validation: false,
      );

      await _requestChats(mounted.api);
      await tester.pump(const Duration(milliseconds: 100));
      await _requestChats(mounted.api);
      await tester.pump(const Duration(milliseconds: 100));

      expect(mounted.session.signedIn, isFalse);
      expect(
        mounted.router.routeInformationProvider.value.uri.path,
        '/v1/login',
      );
      expect(
        mounted
            .router
            .routeInformationProvider
            .value
            .uri
            .queryParameters['from'],
        '/v1/chats?tab=recent',
      );
      expect(mounted.auth.returnPaths, ['/v1/chats?tab=recent']);
      expect((mounted.auth.adapter as _ValidationAdapter).checks, 1);
    },
  );

  testWidgets('late dead-session probe cannot clear a refreshed login', (
    tester,
  ) async {
    final pending = Completer<bool?>();
    final mounted = await _mount(
      tester,
      body: missing,
      status: 403,
      validation: null,
      pendingValidation: pending,
    );

    final request = _requestChats(mounted.api);
    await tester.pump();
    expect((mounted.auth.adapter as _ValidationAdapter).checks, 1);
    await mounted.session.refresh();
    pending.complete(false);
    await request;
    await tester.pump(const Duration(milliseconds: 100));

    expect(mounted.session.signedIn, isTrue);
    expect(mounted.router.routeInformationProvider.value.uri.path, '/v1/chats');
    expect(mounted.auth.returnPaths, isEmpty);
  });

  testWidgets('ordinary resource 403 leaves the session and route intact', (
    tester,
  ) async {
    final mounted = await _mount(
      tester,
      body: 'Forbidden: Admin access required.',
      status: 403,
      validation: false,
    );

    await _requestChats(mounted.api);
    await tester.pumpAndSettle();

    expect(mounted.session.signedIn, isTrue);
    expect(mounted.router.routeInformationProvider.value.uri.path, '/v1/chats');
    expect((mounted.auth.adapter as _ValidationAdapter).checks, 0);
    expect(mounted.auth.returnPaths, isEmpty);
  });

  testWidgets('unknown session probe preserves sign-in after auth-shaped 403', (
    tester,
  ) async {
    final mounted = await _mount(
      tester,
      body: missing,
      status: 403,
      validation: null,
    );

    await _requestChats(mounted.api);
    await tester.pumpAndSettle();

    expect(mounted.session.signedIn, isTrue);
    expect(mounted.router.routeInformationProvider.value.uri.path, '/v1/chats');
    expect((mounted.auth.adapter as _ValidationAdapter).checks, 1);
  });

  testWidgets('remote route uses the same confirmed-session redirect', (
    tester,
  ) async {
    final remote = RemoteCliApi(
      baseUrl: 'https://gateway.test/apps/cortex/v1',
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({'detail': missing}),
          403,
          headers: const {'content-type': 'application/json'},
        ),
      ),
    );
    final mounted = await _mount(
      tester,
      body: missing,
      status: 403,
      validation: false,
      location: '/v1/remote',
      remoteApi: remote,
    );

    try {
      await remote.sessions();
    } on Exception {
      // The remote request remains rejected while the router handles the session.
    }
    await tester.pump(const Duration(milliseconds: 100));

    expect(mounted.session.signedIn, isFalse);
    expect(mounted.router.routeInformationProvider.value.uri.path, '/v1/login');
    expect(
      mounted.router.routeInformationProvider.value.uri.queryParameters['from'],
      '/v1/remote',
    );
    expect(mounted.auth.returnPaths, ['/v1/remote']);
  });

  testWidgets('shared mutation rejection keeps a confirmed live session', (
    tester,
  ) async {
    final mounted = await _mount(
      tester,
      body: missing,
      status: 403,
      validation: true,
    );

    await _requestMutation(mounted.api);
    await tester.pumpAndSettle();

    expect(mounted.session.signedIn, isTrue);
    expect(mounted.router.routeInformationProvider.value.uri.path, '/v1/chats');
    expect((mounted.auth.adapter as _ValidationAdapter).checks, 1);
    expect(mounted.auth.returnPaths, isEmpty);
  });

  testWidgets(
    '401 and other 403 messages do not trigger session invalidation',
    (tester) async {
      for (final response in [
        (status: 401, body: missing),
        (status: 403, body: 'Forbidden: resource access denied.'),
      ]) {
        final mounted = await _mount(
          tester,
          body: response.body,
          status: response.status,
          validation: false,
        );
        await _requestChats(mounted.api);
        await tester.pumpAndSettle();

        expect(mounted.session.signedIn, isTrue);
        expect((mounted.auth.adapter as _ValidationAdapter).checks, 0);
        expect(mounted.auth.returnPaths, isEmpty);
      }
    },
  );
}
