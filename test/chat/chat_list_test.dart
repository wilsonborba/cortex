import 'dart:async';
import 'dart:convert';

import 'package:cortex/dal/remote/auth_api_adapter.dart';
import 'package:cortex/domain/services/auth_service.dart';
import 'package:cortex/domain/services/session_controller.dart';
import 'package:cortex/domain/services/session_service.dart';
import 'package:cortex/presentation/frontend/router.dart';
import 'package:cortex/presentation/frontend/theme/app_icons.dart';
import 'package:cortex/dal/remote/cortex_api.dart';
import 'package:cortex/domain/services/chat_list_controller.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/screens/chat/chat_list.dart';
import 'package:cortex/presentation/frontend/screens/chat/chat_screen.dart';
import 'package:cortex/presentation/frontend/shell/details_panel.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const a = '0190d3c6-1b2c-7a3d-8e4f-5a6b7c8d9e01';
const b = '0190d3c6-1b2c-7a3d-8e4f-5a6b7c8d9e02';
const c = '0190d3c6-1b2c-7a3d-8e4f-5a6b7c8d9e03';
final now = DateTime.utc(2026, 11, 10, 12);

/// Chat list double: the API order is pinned first, then recent.
class Api {
  final requests = <(String, String, String)>[];
  int deleteFailures = 0;
  Completer<void>? chatListStarted;
  Completer<void>? chatListGate;
  Completer<void>? pageStarted;
  Completer<void>? pageGate;
  List<Map<String, dynamic>> chats = [
    {
      'session_id': a,
      'title': 'Zeta pinned',
      'is_pinned': true,
      'updated_at': '2026-11-08T12:00:00Z',
    },
    {
      'session_id': b,
      'title': 'Beta recent',
      'is_pinned': false,
      'updated_at': '2026-11-10T11:58:00Z',
    },
    {
      'session_id': c,
      'title': 'Alpha old',
      'is_pinned': false,
      'updated_at': '2026-11-10T09:00:00Z',
    },
  ];

  late final client = MockClient((request) async {
    final path = request.url.path.replaceFirst('/apps/cortex/v1', '');
    requests.add((
      request.method,
      '$path${request.url.hasQuery ? '?${request.url.query}' : ''}',
      request.body,
    ));
    http.Response json(Object data, [int status = 200]) => http.Response(
      jsonEncode(data),
      status,
      headers: {'content-type': 'application/json'},
    );
    if (path == '/chats' && request.method == 'GET') {
      final running = request.url.queryParameters['status'] == 'running';
      final orderedChats = [...chats]
        ..sort((left, right) {
          final pinned = (right['is_pinned'] == true ? 1 : 0).compareTo(
            left['is_pinned'] == true ? 1 : 0,
          );
          if (pinned != 0) return pinned;
          return '${right['updated_at']}'.compareTo('${left['updated_at']}');
        });
      final responseChats = running
          ? orderedChats.where((x) => x['session_id'] == b).toList()
          : orderedChats;
      if (!running && chatListGate != null) {
        chatListStarted?.complete();
        await chatListGate!.future;
      }
      return json({'message': '', 'data': responseChats});
    }
    if (path == '/models') {
      return json({
        'message': '',
        'data': {
          'max_input_tokens': 5120,
          'estimate_rule': {
            'unit': 'utf8_bytes',
            'bytes_per_token': 3,
            'copies': 2,
          },
        },
      });
    }
    if (request.method == 'GET' && path.startsWith('/chats/')) {
      final id = path.split('/').last;
      final summary = chats.firstWhere((x) => x['session_id'] == id);
      final responseChat = {...summary, 'memory_node_id': 'memory-$id'};
      if (pageGate != null) {
        pageStarted?.complete();
        await pageGate!.future;
      }
      return json({
        'message': 'Chat loaded',
        'data': {'chat': responseChat, 'inputs': [], 'outputs': []},
      });
    }
    if (path == '/personas') return json({'message': '', 'data': []});
    final id = path.split('/').last;
    if (request.method == 'PATCH') {
      final change = (jsonDecode(request.body) as Map).cast<String, dynamic>();
      final chat = chats.firstWhere((x) => x['session_id'] == id);
      chat.addAll(change);
      return json({
        'message': 'ok',
        // The PATCH response returns the base Chat without page enrichment.
        'data': Map<String, dynamic>.of(chat)..remove('memory_node_id'),
      });
    }
    if (request.method == 'DELETE') {
      if (deleteFailures > 0) {
        deleteFailures--;
        return json({
          'message': 'Database is busy.',
          'data': {'error_number': 1501},
        }, 503);
      }
      chats.removeWhere((x) => x['session_id'] == id);
      return json({
        'message': 'Chat deleted',
        'data': {'session_id': id},
      });
    }
    return json({'message': 'no route', 'data': {}}, 404);
  });

  CortexApi get cortex =>
      CortexApi(baseUrl: 'https://api.test/apps/cortex/v1', client: client);
  late final list = ChatListController(api: cortex);
}

Widget app(Widget body) => MaterialApp(
  theme: cortexTheme(Brightness.dark),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: body),
);

Future<Api> pumpList(WidgetTester tester, [Api? double]) async {
  final api = double ?? Api();
  await tester.pumpWidget(
    app(
      SizedBox(
        width: 280,
        child: ChatList(
          controller: api.list,
          location: '/v1/chats',
          now: () => now,
        ),
      ),
    ),
  );
  await settle(tester);
  return api;
}

/// A running chat shows a repeating spinner, so the list never settles:
/// pump one second of frames instead.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

List<String> titles(WidgetTester tester) => [
  for (final t in tester.widgetList<Text>(
    find.byWidgetPredicate(
      (w) =>
          w is Text &&
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('chat-title-'),
    ),
  ))
    t.data!,
];

Future<void> menu(WidgetTester tester, String id, String item) async {
  await tester.tap(find.byKey(Key('menu-$id')));
  await settle(tester);
  await tester.tap(find.text(item).last);
  await settle(tester);
}

void main() {
  for (final width in [390.0, 1200.0]) {
    testWidgets(
      'real router keeps mutations current and leaves deleted chat at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final api = Api();
        final session = SessionController(
          service: SessionService(cookieReader: () => 'test-csrf'),
        );
        await session.refresh();
        final router = buildRouter(
          session: session,
          auth: AuthService(AuthApiAdapter(httpClient: api.client)),
          api: api.cortex,
          initialLocation: '/v1/chats/$a',
          isNativeApp: true,
          emailLoader: () async => null,
        );
        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router,
            theme: cortexTheme(Brightness.dark),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        );
        await settle(tester);
        await tester.tap(find.byKey(const Key('chat-actions')));
        await settle(tester);
        await tester.tap(find.text('Rename').last);
        await settle(tester);
        await tester.enterText(
          find.byKey(const Key('rename-title')),
          'Routed title',
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await settle(tester);
        if (width < 600) {
          await tester.tap(find.byKey(const Key('drawer-button')));
          await settle(tester);
        }
        expect(
          tester.widget<Text>(find.byKey(const Key('chat-title-$a'))).data,
          'Routed title',
        );
        if (width < 600) {
          await tester.tap(find.byKey(const Key('sidebar-toggle')));
          await settle(tester);
        }
        await tester.tap(find.byKey(const Key('chat-actions')));
        await settle(tester);
        await tester.tap(find.text('Delete').last);
        await settle(tester);
        await tester.tap(find.widgetWithText(FilledButton, 'Delete').last);
        await settle(tester);
        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          '/v1/chats',
        );
        if (width < 600) {
          await tester.tap(find.byKey(const Key('drawer-button')));
          await settle(tester);
        }
        expect(find.byKey(const Key('chat-title-$a')), findsNothing);
        expect(
          api.requests.where((request) => request.$1 == 'DELETE').length,
          1,
        );
        await tester.pumpWidget(const SizedBox.shrink());
        router.dispose();
        session.dispose();
      },
    );
  }
  testWidgets(
    'rows keep the API order with relative time and the running dot',
    (tester) async {
      await pumpList(tester);
      // Not sorted by title or time in the UI (31.1).
      expect(titles(tester), ['Zeta pinned', 'Beta recent', 'Alpha old']);
      expect(find.text('2 d ago'), findsOneWidget);
      // A running chat shows a 16 px spinner instead of its time (#62, #63).
      expect(find.text('2 min ago'), findsNothing);
      expect(find.text('Pinned'), findsOneWidget);
      expect(find.text('Recent'), findsOneWidget);
      expect(find.text('3 h ago'), findsOneWidget);
      expect(find.byKey(const Key('running-$b')), findsOneWidget);
      expect(find.byKey(const Key('running-$a')), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) => w is AppIcon && w.icon == AppIcons.pinSelected,
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('empty list shows the empty state', (tester) async {
    await pumpList(tester, Api()..chats = []);
    expect(find.text('No chats yet'), findsOneWidget);
  });

  testWidgets('rename and pin PATCH results update the API-ordered list', (
    tester,
  ) async {
    final api = await pumpList(tester);
    await menu(tester, c, 'Rename');
    await tester.enterText(find.byType(TextField), 'Renamed');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(
      api.requests,
      contains(('PATCH', '/chats/$c', '{"title":"Renamed"}')),
    );
    expect(titles(tester).last, 'Renamed');
    await menu(tester, b, 'Pin');
    expect(
      api.requests,
      contains(('PATCH', '/chats/$b', '{"is_pinned":true}')),
    );
    expect(titles(tester), ['Beta recent', 'Zeta pinned', 'Renamed']);
    await menu(tester, b, 'Unpin');
    expect(
      api.requests,
      contains(('PATCH', '/chats/$b', '{"is_pinned":false}')),
    );
    expect(titles(tester), ['Zeta pinned', 'Beta recent', 'Renamed']);
  });

  testWidgets(
    'sidebar and header rename update both views and keep page fields',
    (tester) async {
      final api = Api();
      await tester.pumpWidget(
        app(
          Row(
            children: [
              SizedBox(
                width: 280,
                child: ChatList(
                  controller: api.list,
                  location: '/v1/chats/$a',
                  now: () => now,
                ),
              ),
              Expanded(
                child: ChatScreen(
                  api: api.cortex,
                  chats: api.list,
                  details: DetailsController(),
                  sessionId: a,
                ),
              ),
            ],
          ),
        ),
      );
      await settle(tester);
      await menu(tester, a, 'Rename');
      await tester.enterText(find.byType(TextField).last, 'Sidebar title');
      await tester.tap(find.text('Save').last);
      await settle(tester);
      expect(find.text('Sidebar title'), findsNWidgets(2));
      expect(find.byKey(const Key('show-in-memory-graph')), findsOneWidget);

      await tester.tap(find.byKey(const Key('chat-actions')));
      await settle(tester);
      await tester.tap(find.text('Rename').last);
      await settle(tester);
      await tester.enterText(
        find.byKey(const Key('rename-title')),
        'Header title',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      expect(find.text('Header title'), findsNWidgets(2));
      expect(find.byKey(const Key('show-in-memory-graph')), findsOneWidget);

      await tester.tap(find.byKey(const Key('chat-actions')));
      await settle(tester);
      await tester.tap(find.text('Delete').last);
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete').last);
      await settle(tester);
      expect(titles(tester), isNot(contains('Header title')));
    },
  );

  testWidgets('an older list response cannot restore a deleted conversation', (
    tester,
  ) async {
    final api = await pumpList(tester);
    api.chatListStarted = Completer<void>();
    api.chatListGate = Completer<void>();
    final staleRefresh = api.list.refresh();
    await api.chatListStarted!.future;
    expect(await api.list.delete(c), isNull);
    api.chatListGate!.complete();
    await staleRefresh;
    await settle(tester);
    expect(titles(tester), isNot(contains('Alpha old')));
  });

  testWidgets('an initial page response cannot overwrite a sidebar rename', (
    tester,
  ) async {
    final api = Api()
      ..pageStarted = Completer<void>()
      ..pageGate = Completer<void>();
    await tester.pumpWidget(
      app(
        Row(
          children: [
            SizedBox(
              width: 280,
              child: ChatList(
                controller: api.list,
                location: '/v1/chats/$a',
                now: () => now,
              ),
            ),
            Expanded(
              child: ChatScreen(
                api: api.cortex,
                chats: api.list,
                details: DetailsController(),
                sessionId: a,
              ),
            ),
          ],
        ),
      ),
    );
    await api.pageStarted!.future;
    await settle(tester);
    await menu(tester, a, 'Rename');
    await tester.enterText(find.byType(TextField).last, 'Current title');
    await tester.tap(find.text('Save').last);
    await settle(tester);
    api.pageGate!.complete();
    await settle(tester);
    expect(find.text('Current title'), findsNWidgets(2));
  });

  testWidgets(
    'delete asks first; an error keeps the chat and Retry deletes it',
    (tester) async {
      final api = await pumpList(tester, Api()..deleteFailures = 1);
      await menu(tester, c, 'Delete');
      expect(find.text('Delete this chat?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete').last);
      await settle(tester);
      expect(
        find.textContaining('Something went wrong (1501).'),
        findsOneWidget,
      );
      expect(titles(tester), contains('Alpha old'));
      await tester.tap(find.text('Retry'));
      await settle(tester);
      expect(api.requests.where((r) => r.$1 == 'DELETE').length, 2);
      expect(titles(tester), isNot(contains('Alpha old')));
    },
  );

  testWidgets('temporary chat: fixed banner, a reload opens a new empty one', (
    tester,
  ) async {
    final api = Api();
    Widget screen() => app(
      ChatScreen(
        key: UniqueKey(),
        api: api.cortex,
        details: DetailsController(),
        temporary: true,
      ),
    );
    await tester.pumpWidget(screen());
    await settle(tester);
    expect(find.byKey(const Key('temporary-banner')), findsOneWidget);
    expect(
      find.text('Temporary chat: not saved, lost when you refresh.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('rename')), findsNothing);
    await tester.pumpWidget(screen());
    await settle(tester);
    expect(find.byKey(const Key('messages')), findsNothing);
    expect(find.byKey(const Key('temporary-banner')), findsOneWidget);
    // A temporary chat never asks for a saved page.
    expect(api.requests.where((r) => r.$2.startsWith('/chats/')), isEmpty);
  });
}
