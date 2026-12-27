import 'package:asodya_ui/asodya_ui.dart';
import 'package:cortex/presentation/frontend/theme/app_icons.dart';
import 'dart:async';
import 'dart:convert';
import 'package:cortex/core/utils/file_picker.dart';
import 'package:cortex/dal/remote/cortex_api.dart';
import 'package:cortex/domain/models/api.dart';
import 'package:cortex/domain/services/chat_controller.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/screens/chat/chat_screen.dart';
import 'package:cortex/presentation/frontend/screens/chat/composer.dart';
import 'package:cortex/presentation/frontend/shell/details_panel.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const sid = '0190d3c6-1b2c-7a3d-8e4f-5a6b7c8d9e0f';
const oid = '0190d3c6-1b2c-7a3d-8e4f-5a6b7c8d9e10';

String sse(
  int id,
  String name,
  Map<String, Object?> data, [
  String message = '',
]) =>
    'id: $id\nevent: $name\ndata: ${jsonEncode({'message': message, 'data': data})}\n\n';

List<String> stream({List<String> middle = const [], bool done = true}) => [
  sse(1, 'stage', {
    'stage': 'accept',
    'status': 'started',
    'time_ms': 0,
    'expected_ms': 9000,
  }),
  sse(2, 'stage', {'stage': 'accept', 'status': 'ok', 'time_ms': 3}),
  sse(3, 'step', {
    'stage': 'gather',
    'step': 'memory.search',
    'params': {},
    'elapsed_ms': 0,
  }),
  ...middle,
  if (done)
    sse(90, 'done', {
      'session_id': sid,
      'output_id': oid,
      'tokens': {'input': 120, 'output': 8, 'total': 128},
      'total_ms': 4200,
    }),
];

/// Cortex API double: scripted SSE per request, JSON for the rest.
class Api {
  final requests = <(String, String, String)>[];
  List<String> Function(http.BaseRequest) streamFor = (_) => stream();
  bool keepOpen = false;
  bool failModels = false;
  bool rejectLegacyModelId = false;
  bool fileNotSaved = false;
  Completer<void>? fileUploadGate;
  final fileUploadGates = <String, Completer<void>>{};

  /// Error number the fake API returns for a file name.
  final fileErrors = <String, int>{};
  int maxTokens = 5120;
  Map<String, dynamic> modelFields = const {};
  List<Map<String, dynamic>> personas = [];
  Map<String, dynamic> page = {
    'chat': {'session_id': sid, 'title': 'Saved chat', 'is_pinned': false},
    'inputs': [],
    'outputs': [
      {
        'input_id': 'i-new',
        'output_id': oid,
        'session_id': sid,
        'status': 'running',
        'text': '',
      },
    ],
  };
  final open = StreamController<List<int>>();

  late final client = MockClient.streaming((request, body) async {
    final text = await utf8.decodeStream(body);
    final path = request.url.path.replaceFirst('/apps/cortex/v1', '');
    requests.add((
      request.method,
      '$path${request.url.hasQuery ? '?${request.url.query}' : ''}',
      text,
    ));
    http.StreamedResponse json(Object data, [int status = 200]) =>
        http.StreamedResponse(
          Stream.value(utf8.encode(jsonEncode(data))),
          status,
          headers: {'content-type': 'application/json'},
        );
    if (rejectLegacyModelId &&
        request.method == 'POST' &&
        (path == '/chats' || path == '/chats/$sid/inputs') &&
        (jsonDecode(text) as Map<String, dynamic>).containsKey('model_id')) {
      return json({
        'message': 'Unknown field: model_id',
        'data': {'error_number': 4220},
      }, 422);
    }
    if (path == '/models') {
      if (failModels) {
        return json({
          'message': 'Fixture model catalog unavailable',
          'data': {'error_number': 1001},
        }, 503);
      }
      return json({
        'message': 'Active model',
        'data': {
          'max_input_tokens': maxTokens,
          'estimate_rule': {
            'unit': 'utf8_bytes',
            'bytes_per_token': 3,
            'copies': 2,
          },
          ...modelFields,
        },
      });
    }
    if (path == '/me/settings') {
      return json({
        'message': '',
        'data': {
          'effort': 'low',
          'memory_scope': 'local',
          'thinking': false,
          'needs_web': false,
          'web_mode': 'fast',
          'cli_auto_update': false,
        },
      });
    }
    if (path == '/me/events' && request.method == 'GET') {
      return http.StreamedResponse(
        const Stream.empty(),
        200,
        headers: {'content-type': 'text/event-stream'},
      );
    }
    if (path == '/personas') return json({'message': '', 'data': personas});
    if (path == '/files') {
      final fileName = RegExp(r'filename="([^"]+)"').firstMatch(text)?.group(1);
      await fileUploadGates[fileName]?.future;
      await fileUploadGate?.future;
      if (fileNotSaved) {
        return json({
          'message': 'The file was not saved',
          'data': {'error_number': 1040},
        }, 503);
      }
      final error = fileErrors[fileName];
      if (error != null) {
        return json({
          'message': 'The file was refused',
          'data': {'error_number': error},
        }, 400);
      }
      return json({
        'message': 'File saved',
        'data': {'file_id': 'r-1'},
      }, 201);
    }
    if (path == '/chats' && request.method == 'GET') {
      return json({
        'message': '',
        'data': [
          {'session_id': sid, 'updated_at': '2026-11-10T10:00:00Z'},
        ],
      });
    }
    if (path == '/chats/$sid' && request.method == 'GET') {
      return json({'message': '', 'data': page});
    }
    if (request.method == 'PATCH') {
      return json({
        'message': 'ok',
        'data': {'session_id': sid, 'output_id': oid},
      });
    }
    final events = streamFor(request);
    if (events.isEmpty) {
      return json({
        'message': 'Are you kidding me, clown?',
        'data': {'error_number': 1014},
      }, 400);
    }
    final out = Stream.fromIterable(events.map(utf8.encode));
    final hold =
        keepOpen && (request.method == 'POST' || path.startsWith('/outputs/'));
    return http.StreamedResponse(
      hold ? StreamGroup.merge([out, open.stream]) : out,
      200,
      headers: {'content-type': 'text/event-stream'},
    );
  });
}

/// Merges streams without an extra package.
class StreamGroup {
  static Stream<T> merge<T>(List<Stream<T>> streams) async* {
    for (final s in streams) {
      yield* s;
    }
  }
}

Future<(ChatController, Api)> pump(
  WidgetTester tester, {
  String? session,
  Api? api,
  List<PickedFile> files = const [],
  Future<List<PickedFile>> Function()? picker,
  Size viewport = const Size(1200, 900),
  Locale locale = const Locale('en'),
  double textScale = 1,
  bool loadDefaults = false,
}) async {
  tester.view.physicalSize = viewport;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final fake = api ?? Api();
  final cortex = CortexApi(
    baseUrl: 'https://api.test/apps/cortex/v1',
    client: fake.client,
  );
  final chat = ChatController(
    api: cortex,
    sessionId: session,
    loadDefaults: loadDefaults,
    reconnectDelay: const Duration(milliseconds: 10),
  );
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: cortexTheme(Brightness.dark),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: ChatScreen(
          api: cortex,
          details: DetailsController(),
          sessionId: session,
          controller: chat,
          picker: picker ?? () async => files,
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 50));
  return (chat, fake);
}

Widget composerHost(
  ChatController chat,
  Future<List<PickedFile>> Function() picker,
) {
  chat.modelCatalog = ChatModelCatalog.fromJson({
    'models': [
      {
        'id': 'test-vision',
        'tier': 't0',
        'name': 'Test vision',
        'capabilities': ['vision'],
      },
    ],
    'default_model_id': 'test-vision',
    'max_input_tokens': 512,
  });
  chat.selectedModelId = 'test-vision';
  return MaterialApp(
    theme: cortexTheme(Brightness.dark),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Composer(
        key: const ValueKey('composer'),
        chat: chat,
        picker: picker,
      ),
    ),
  );
}

/// A closed test stream looks like a lost connection, and the controller keeps
/// reconnecting; remove the screen and stop it before the test ends.
Future<void> stopReconnecting(WidgetTester tester, ChatController chat) async {
  await tester.pumpWidget(const SizedBox());
  chat.dispose();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('composer-text')), text);
  await tester.pump();
  await tester.tap(find.byKey(const Key('send')));
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

void main() {
  test('temporary inputs preserve the chosen profile in the request', () async {
    final fake = Api()
      ..modelFields = {
        'default_model_id': 'bonsai25-uncensored',
        'models': [
          {
            'id': 'bonsai25-uncensored',
            'tier': 't1',
            'name': 'Bonsai Uncensored',
            'max_input_tokens': 4800,
          },
          {
            'id': 'bonsai25-official',
            'tier': 't1',
            'name': 'Bonsai Official',
            'max_input_tokens': 4700,
          },
        ],
      };
    final chat = ChatController(
      api: CortexApi(
        baseUrl: 'https://api.test/apps/cortex/v1',
        client: fake.client,
      ),
      temporary: true,
    );
    await chat.open();
    chat.selectModel('bonsai25-official');
    await chat.send('temporary prompt');
    await pumpEventQueue();

    final body =
        jsonDecode(
              fake.requests
                  .firstWhere((r) => r.$1 == 'POST' && r.$2 == '/chats')
                  .$3,
            )
            as Map<String, dynamic>;
    expect(body['model_id'], 'bonsai25-official');
    expect(body['temporary'], isTrue);
    chat.dispose();
  });

  test(
    'legacy budget-only API sends schema-valid new, continued and temporary inputs',
    () async {
      Future<Map<String, dynamic>> sendLegacy({
        String? session,
        bool temporary = false,
      }) async {
        final fake = Api()..rejectLegacyModelId = true;
        if (session != null) {
          fake.page = {
            'chat': {'session_id': session, 'title': 'Legacy chat'},
            'inputs': [],
            'outputs': [],
          };
        }
        final chat = ChatController(
          api: CortexApi(
            baseUrl: 'https://api.test/apps/cortex/v1',
            client: fake.client,
          ),
          sessionId: session,
          temporary: temporary,
        );
        await chat.open();
        expect(chat.modelCatalog!.hasExplicitProfiles, isFalse);
        await chat.send('legacy prompt');
        await pumpEventQueue();
        final request = fake.requests.firstWhere(
          (r) =>
              r.$1 == 'POST' &&
              r.$2 == (session == null ? '/chats' : '/chats/$sid/inputs'),
        );
        final body = jsonDecode(request.$3) as Map<String, dynamic>;
        expect(body.containsKey('model_id'), isFalse);
        expect(chat.exchanges.last.output.errorNumber, isNull);
        chat.dispose();
        return body;
      }

      final newBody = await sendLegacy();
      expect(newBody['app_id'], CortexApi.appId);
      final continuedBody = await sendLegacy(session: sid);
      expect(continuedBody['text'], 'legacy prompt');
      final temporaryBody = await sendLegacy(temporary: true);
      expect(temporaryBody['temporary'], isTrue);
    },
  );

  testWidgets('legacy T0 keeps the existing composer without a model picker', (
    tester,
  ) async {
    for (final viewport in [const Size(1200, 900), const Size(390, 844)]) {
      final (chat, _) = await pump(tester, api: Api(), viewport: viewport);
      expect(chat.modelCatalog!.hasExplicitProfiles, isFalse);
      expect(chat.selectedModelId, 'cortex-t0');
      expect(find.byKey(const Key('model-picker')), findsNothing);
      if (viewport.width < 600) {
        await tester.tap(find.byKey(const Key('composer-options')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('model-picker')), findsNothing);
        expect(find.byKey(const Key('thinking-switch')), findsOneWidget);
      } else {
        expect(find.byKey(const Key('web-choice')), findsOneWidget);
      }
      await stopReconnecting(tester, chat);
    }
  });

  testWidgets('legacy catalog exposes saved unavailable profile recovery', (
    tester,
  ) async {
    final api = Api()
      ..page = {
        'chat': {
          'session_id': sid,
          'title': 'Saved legacy model',
          'model_id': 'removed-t1-profile',
        },
        'inputs': [],
        'outputs': [],
      };
    final (chat, _) = await pump(
      tester,
      session: sid,
      api: api,
      viewport: const Size(1200, 900),
    );
    expect(chat.modelCatalog!.hasExplicitProfiles, isFalse);
    expect(chat.selectedModelId, 'removed-t1-profile');
    expect(chat.selectedModelUnavailable, isTrue);
    expect(find.byKey(const Key('model-picker')), findsOneWidget);
    await tester.tap(find.byKey(const Key('model-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('model-cortex-t0')));
    await tester.pump();
    expect(chat.selectedModelId, 'cortex-t0');
    await stopReconnecting(tester, chat);
  });

  testWidgets('new and continued inputs carry the selected catalog profile', (
    tester,
  ) async {
    final api = Api()
      ..modelFields = {
        'default_model_id': 'bonsai25-uncensored',
        'models': [
          {
            'id': 'cortex-t0',
            'tier': 't0',
            'name': 'Cortex T0',
            'max_input_tokens': 5000,
            'capabilities': ['text'],
          },
          {
            'id': 'bonsai25-uncensored',
            'tier': 't1',
            'name': 'Bonsai 2.5 27B Uncensored',
            'max_input_tokens': 4800,
            'capabilities': ['text'],
          },
          {
            'id': 'bonsai25-official',
            'tier': 't1',
            'name': 'Bonsai 2.5 27B Official',
            'max_input_tokens': 4700,
            'capabilities': ['text'],
          },
        ],
      };
    final (chat, fake) = await pump(tester, api: api);
    expect(chat.selectedModelId, 'bonsai25-uncensored');
    expect(chat.selectedInputLimit, 4800);

    await send(tester, 'first');
    final newChatBody =
        jsonDecode(
              fake.requests
                  .firstWhere((r) => r.$1 == 'POST' && r.$2 == '/chats')
                  .$3,
            )
            as Map<String, dynamic>;
    expect(newChatBody['model_id'], 'bonsai25-uncensored');

    chat.selectModel('bonsai25-official');
    expect(chat.selectedInputLimit, 4700);
    await send(tester, 'second');
    final continuedBody =
        jsonDecode(
              fake.requests
                  .firstWhere(
                    (r) => r.$1 == 'POST' && r.$2 == '/chats/$sid/inputs',
                  )
                  .$3,
            )
            as Map<String, dynamic>;
    expect(continuedBody['model_id'], 'bonsai25-official');
    await stopReconnecting(tester, chat);
  });

  testWidgets('saved chat restores its model ID and profile input limit', (
    tester,
  ) async {
    final api = Api()
      ..modelFields = {
        'default_model_id': 'bonsai25-uncensored',
        'models': [
          {
            'id': 'cortex-t0',
            'tier': 't0',
            'name': 'Cortex T0',
            'max_input_tokens': 5000,
          },
          {
            'id': 'bonsai25-uncensored',
            'tier': 't1',
            'name': 'Bonsai Uncensored',
            'max_input_tokens': 4800,
          },
          {
            'id': 'bonsai25-official',
            'tier': 't1',
            'name': 'Bonsai Official',
            'max_input_tokens': 4700,
          },
        ],
      }
      ..page = {
        'chat': {
          'session_id': sid,
          'title': 'Saved chat',
          'is_pinned': false,
          'model_id': 'bonsai25-official',
        },
        'inputs': [],
        'outputs': [],
      };
    final (chat, _) = await pump(tester, session: sid, api: api);
    expect(chat.selectedModelId, 'bonsai25-official');
    expect(chat.selectedInputLimit, 4700);
    await stopReconnecting(tester, chat);
  });

  testWidgets('unknown persisted model stays unavailable and cannot be sent', (
    tester,
  ) async {
    final api = Api()
      ..modelFields = {
        'default_model_id': 'bonsai25-uncensored',
        'models': [
          {
            'id': 'cortex-t0',
            'tier': 't0',
            'name': 'Cortex T0',
            'max_input_tokens': 5000,
          },
          {
            'id': 'bonsai25-uncensored',
            'tier': 't1',
            'name': 'Bonsai Uncensored',
            'max_input_tokens': 4800,
          },
        ],
      }
      ..page = {
        'chat': {
          'session_id': sid,
          'title': 'Unavailable model',
          'model_id': 'removed-profile',
        },
        'inputs': [],
        'outputs': [],
      };
    final (chat, fake) = await pump(tester, session: sid, api: api);
    expect(chat.selectedModelId, 'removed-profile');
    expect(chat.selectedModelUnavailable, isTrue);
    expect(chat.overLimit('hello'), isTrue);
    expect(find.byKey(const Key('model-unavailable')), findsOneWidget);
    expect(find.text('Unavailable profile: removed-profile'), findsOneWidget);
    await chat.send('hello');
    expect(fake.requests.where((r) => r.$1 == 'POST'), isEmpty);

    await tester.tap(find.byKey(const Key('model-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('model-cortex-t0')));
    await tester.pump();
    expect(chat.selectedModelId, 'cortex-t0');
    await send(tester, 'hello');
    final request =
        jsonDecode(fake.requests.firstWhere((r) => r.$1 == 'POST').$3)
            as Map<String, dynamic>;
    expect(request['model_id'], 'cortex-t0');
    await stopReconnecting(tester, chat);
  });

  testWidgets('composer model picker follows the catalog and selected limit', (
    tester,
  ) async {
    final api = Api()
      ..modelFields = {
        'default_model_id': 'bonsai25-uncensored',
        'models': [
          {
            'id': 'cortex-t0',
            'tier': 't0',
            'name': 'Cortex T0',
            'max_input_tokens': 5000,
            'capabilities': ['text', 'vision'],
          },
          {
            'id': 'bonsai25-uncensored',
            'tier': 't1',
            'name': 'Bonsai Uncensored',
            'max_input_tokens': 4800,
            'capabilities': ['text', 'vision'],
          },
          {
            'id': 'bonsai25-official',
            'tier': 't1',
            'name': 'Bonsai Official',
            'max_input_tokens': 4,
            'capabilities': ['text', 'vision'],
          },
        ],
      };
    final (chat, _) = await pump(tester, api: api);
    expect(find.byKey(const Key('model-picker')), findsOneWidget);
    expect(find.text('Model · Bonsai Uncensored'), findsOneWidget);

    await tester.tap(find.byKey(const Key('model-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('model-bonsai25-official')));
    await tester.pump();
    expect(chat.selectedModelId, 'bonsai25-official');
    expect(chat.selectedInputLimit, 4);

    await tester.enterText(find.byKey(const Key('composer-text')), '1234567');
    await tester.pump();
    expect(find.textContaining('over the input limit'), findsOneWidget);
    final sendButton = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const Key('send')),
        matching: find.byType(FilledButton),
      ),
    );
    expect(sendButton.onPressed, isNull);
    await stopReconnecting(tester, chat);
  });

  testWidgets('T1 image attachments disclose the Cortex vision prepass', (
    tester,
  ) async {
    final api = Api()
      ..modelFields = {
        'default_model_id': 'bonsai25-uncensored',
        'models': [
          {
            'id': 'bonsai25-uncensored',
            'tier': 't1',
            'name': 'Bonsai Uncensored',
            'max_input_tokens': 4800,
            'capabilities': ['text', 'vision'],
          },
        ],
      };
    final (chat, _) = await pump(tester, api: api);
    await chat.attach(AttachedFile('photo.jpg', 3, 'image/jpeg', [1, 2, 3]));
    await tester.pump();
    expect(find.byKey(const Key('model-vision-prepass')), findsOneWidget);
    expect(
      find.textContaining('Cortex vision summarizes images'),
      findsOneWidget,
    );
    await stopReconnecting(tester, chat);
  });

  testWidgets('catalog failure blocks sending and retries in place', (
    tester,
  ) async {
    final api = Api()..failModels = true;
    final (chat, fake) = await pump(tester, api: api);
    expect(chat.modelCatalogFailed, isTrue);
    expect(find.byKey(const Key('model-catalog-error')), findsOneWidget);
    expect(find.byKey(const Key('model-catalog-retry')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('composer-text')), 'hello');
    await tester.pump();
    final sendButton = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const Key('send')),
        matching: find.byType(FilledButton),
      ),
    );
    expect(sendButton.onPressed, isNull);
    expect(fake.requests.where((r) => r.$1 == 'POST'), isEmpty);

    api.failModels = false;
    await tester.tap(find.byKey(const Key('model-catalog-retry')));
    await tester.pumpAndSettle();
    expect(chat.modelCatalogFailed, isFalse);
    expect(chat.selectedModelId, 'cortex-t0');
    expect(find.byKey(const Key('model-catalog-error')), findsNothing);
    await stopReconnecting(tester, chat);
  });

  testWidgets('compact composer keeps the model picker inside Options', (
    tester,
  ) async {
    final api = Api()
      ..modelFields = {
        'default_model_id': 'bonsai25-uncensored',
        'models': [
          {
            'id': 'bonsai25-uncensored',
            'tier': 't1',
            'name': 'Bonsai Uncensored',
            'max_input_tokens': 4800,
            'capabilities': ['text'],
          },
          {
            'id': 'bonsai25-official',
            'tier': 't1',
            'name': 'Bonsai Official',
            'max_input_tokens': 4700,
            'capabilities': ['text'],
          },
        ],
      };
    final (chat, _) = await pump(
      tester,
      api: api,
      viewport: const Size(390, 844),
    );
    expect(find.byKey(const Key('composer-options')), findsOneWidget);
    expect(find.byKey(const Key('model-picker')), findsNothing);
    await tester.tap(find.byKey(const Key('composer-options')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('model-picker')), findsOneWidget);
    await tester.tap(find.byKey(const Key('model-picker')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('model-bonsai25-official')), findsOneWidget);
    await tester.tap(find.byKey(const Key('model-bonsai25-official')));
    await tester.pump();
    expect(chat.selectedModelId, 'bonsai25-official');
    await stopReconnecting(tester, chat);
  });

  for (final locale in [
    const Locale('en'),
    const Locale('pt'),
    const Locale('th'),
  ]) {
    for (final width in [320.0, 390.0]) {
      testWidgets(
        'large model menu fits ${locale.languageCode} at ${width.toInt()} px',
        (tester) async {
          final api = Api()
            ..modelFields = {
              'default_model_id': 'bonsai25-uncensored',
              'models': [
                {
                  'id': 'cortex-t0',
                  'tier': 't0',
                  'name': 'Cortex T0',
                  'max_input_tokens': 5000,
                  'capabilities': ['text', 'vision'],
                },
                {
                  'id': 'bonsai25-uncensored',
                  'tier': 't1',
                  'name': 'Bonsai 2.5 27B Uncensored',
                  'max_input_tokens': 4800,
                  'capabilities': ['text', 'vision'],
                },
                {
                  'id': 'bonsai25-official',
                  'tier': 't1',
                  'name': 'Bonsai 2.5 27B Official',
                  'max_input_tokens': 4700,
                  'capabilities': ['text', 'vision'],
                },
              ],
            };
          final (chat, _) = await pump(
            tester,
            api: api,
            viewport: Size(width, 844),
            locale: locale,
            textScale: 1.75,
          );
          await tester.tap(find.byKey(const Key('composer-options')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('model-picker')));
          await tester.pumpAndSettle();

          final key = const Key('model-bonsai25-uncensored');
          expect(find.byKey(key), findsOneWidget);
          expect(find.text('Bonsai 2.5 27B Uncensored · T1'), findsOneWidget);
          final rect = tester.getRect(find.byKey(key));
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(width));
          expect(rect.top, greaterThanOrEqualTo(0));
          expect(rect.bottom, lessThanOrEqualTo(844));
          final menuItem = tester.widget<MenuItemButton>(find.byKey(key));
          final selectedMark = menuItem.leadingIcon! as AppIcon;
          expect(selectedMark.icon, AppIcons.copied);
          expect(selectedMark.color, isNot(Colors.transparent));
          expect(chat.selectedModelId, 'bonsai25-uncensored');
          expect(tester.takeException(), isNull);
          await stopReconnecting(tester, chat);
        },
      );
    }
  }

  testWidgets('graph link is shown only when history provides a chat node', (
    tester,
  ) async {
    final fake = Api();
    (fake.page['chat'] as Map)['memory_node_id'] = 'resource:synthetic-chat';
    await pump(tester, session: sid, api: fake);
    expect(find.byKey(const Key('show-in-memory-graph')), findsOneWidget);
    expect(find.byTooltip('Show in memory graph'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    final empty = Api();
    await pump(tester, session: sid, api: empty);
    expect(find.byKey(const Key('show-in-memory-graph')), findsNothing);
  });

  testWidgets('composer uses the reading column and fits a narrow viewport', (
    tester,
  ) async {
    final (chat, _) = await pump(tester);
    expect(
      tester.getSize(find.byKey(const Key('composer'))).width,
      lessThanOrEqualTo(768),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('composer'))).dx,
      greaterThan(100),
    );
    tester.view.physicalSize = const Size(390, 844);
    await tester.pump();
    expect(
      tester.getSize(find.byKey(const Key('composer'))).width,
      lessThan(390),
    );
    expect(tester.takeException(), isNull);
    await stopReconnecting(tester, chat);
  });

  testWidgets(
    'full stream: steps, tokens, sources, memories and the stats line',
    (tester) async {
      final (chat, api) = await pump(tester);
      expect(find.text('What do you want to know?'), findsOneWidget);
      api.streamFor = (_) => stream(
        middle: [
          sse(4, 'sources', {
            'sources': [
              {'title': 'Rust blog', 'url': 'https://blog.rust-lang.org/x'},
            ],
          }),
          sse(5, 'memories', {
            'memories': [
              {'id': 'm-1', 'title': 'Usage balancer'},
            ],
          }),
          sse(6, 'token', {'text': 'Hello '}),
          sse(7, 'token', {'text': '**world**'}),
        ],
      );
      await send(tester, 'hi');
      final post = api.requests.firstWhere(
        (r) => r.$1 == 'POST' && r.$2 == '/chats',
      );
      final body = jsonDecode(post.$3) as Map;
      expect(body, containsPair('app_id', 'cortex'));
      expect(body, containsPair('stream', true));
      expect(body, containsPair('needs_web', false));
      expect(body, containsPair('use_memory', false));
      expect(body, containsPair('thinking', false));
      expect(find.textContaining('Hello'), findsOneWidget);
      expect(
        find.textContaining('Rust blog  blog.rust-lang.org'),
        findsOneWidget,
      );
      expect(find.text('Used 1 memories'), findsOneWidget);
      expect(find.byKey(const Key('stats-line')), findsOneWidget);
      expect(chat.sessionId, sid);
    },
  );

  testWidgets(
    'thinking streams, and Stop thinking sends PATCH thinking false',
    (tester) async {
      final api = Api()..keepOpen = true;
      api.streamFor = (_) => stream(
        done: false,
        middle: [
          sse(4, 'stage', {
            'stage': 'think',
            'status': 'started',
            'time_ms': 0,
          }),
          sse(5, 'thinking', {'role': 'plan', 'round': 1, 'text': 'step one'}),
        ],
      );
      final (chat, _) = await pump(tester, api: api);
      await send(tester, 'think');
      expect(find.byKey(const Key('thinking-section')), findsOneWidget);
      expect(find.textContaining('step one'), findsNothing);
      await tester.tap(find.byTooltip('Expand thinking'));
      await tester.pump();
      expect(find.textContaining('step one'), findsOneWidget);
      await tester.tap(find.byKey(const Key('stop-thinking')));
      await tester.pump(const Duration(milliseconds: 50));
      final patch = api.requests.lastWhere((r) => r.$1 == 'PATCH');
      expect(patch.$2, '/chats/$sid/outputs/$oid');
      expect(jsonDecode(patch.$3), {'thinking': false});
      await api.open.close();
      await stopReconnecting(tester, chat);
    },
  );

  testWidgets('Send becomes Stop, and Stop sends PATCH status cancelled', (
    tester,
  ) async {
    final api = Api()..keepOpen = true;
    api.streamFor = (_) => stream(done: false);
    final (chat, _) = await pump(tester, api: api);
    await send(tester, 'long');
    expect(find.byKey(const Key('send')), findsNothing);
    await tester.tap(find.byKey(const Key('stop')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(jsonDecode(api.requests.lastWhere((r) => r.$1 == 'PATCH').$3), {
      'status': 'cancelled',
    });
    await api.open.close();
    await stopReconnecting(tester, chat);
  });

  testWidgets('a lost connection reconnects with ?after and loses no token', (
    tester,
  ) async {
    final api = Api();
    api.streamFor = (r) => r.url.path.endsWith('/events')
        ? [
            sse(5, 'token', {'text': 'B'}),
            sse(6, 'token', {'text': 'C'}),
            sse(90, 'done', {
              'session_id': sid,
              'output_id': oid,
              'tokens': {'input': 1, 'output': 3},
              'total_ms': 10,
            }),
          ]
        : stream(
            done: false,
            middle: [
              sse(4, 'token', {'text': 'A'}),
            ],
          );
    final (chat, _) = await pump(tester, api: api);
    await send(tester, 'go');
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    final reconnect = api.requests.firstWhere((r) => r.$2.contains('/events'));
    expect(reconnect.$2, '/chats/$sid/outputs/$oid/events?after=4');
    expect(chat.exchanges.last.output.answer.toString(), 'ABC');
    expect(chat.exchanges.last.output.status, 'done');
    expect(find.byKey(const Key('reconnecting')), findsNothing);
  });

  testWidgets('a notice shows inline and the answer continues', (tester) async {
    final api = Api();
    api.streamFor = (_) => stream(
      middle: [
        sse(4, 'notice', {'notice_number': 1029}, 'Memory could not be loaded'),
        sse(5, 'token', {'text': 'still here'}),
      ],
    );
    await pump(tester, api: api);
    await send(tester, 'q');
    expect(find.text('Memory could not be loaded'), findsOneWidget);
    expect(find.textContaining('still here'), findsOneWidget);
  });

  testWidgets(
    'errors: the security block has an icon and no Retry; a model error has Retry',
    (tester) async {
      final api = Api();
      api.streamFor = (_) => const [];
      await pump(tester, api: api);
      await send(tester, 'bad');
      expect(find.text('Are you kidding me, clown?'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is AppIcon && w.icon == AppIcons.securityBlock,
        ),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsNothing);
      api.streamFor = (_) => stream(
        done: false,
        middle: [
          sse(4, 'error', {
            'error_number': 1012,
          }, 'The local model call failed'),
        ],
      );
      await send(tester, 'again');
      expect(find.text('The local model call failed'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    },
  );

  testWidgets(
    'token guardrail: counter near the limit and Send blocked over it',
    (tester) async {
      final api = Api()..maxTokens = 10;
      final (chat, _) = await pump(tester, api: api);
      expect(chat.budget.maxTokens, 10);
      // 15 bytes: ceil(15 / 3) * 2 = 10 tokens, above 80 % of the limit.
      await tester.enterText(
        find.byKey(const Key('composer-text')),
        'abcdefghijklmno',
      );
      await tester.pump();
      expect(find.text('10 of 10 tokens'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('composer-text')),
        'abcdefghijklmnopq',
      ); // 6 * 2 = 12
      await tester.pump();
      expect(find.textContaining('over the input limit'), findsOneWidget);
      final send = tester.widget<FilledButton>(
        find.descendant(
          of: find.byKey(const Key('send')),
          matching: find.byType(FilledButton),
        ),
      );
      expect(send.onPressed, isNull);
    },
  );

  group('chat settings (cortex 1.4)', () {
    List<Object?> settingsPatches(Api api) => [
      for (final r in api.requests)
        if (r.$1 == 'PATCH' && r.$2 == '/chats/$sid/settings') jsonDecode(r.$3),
    ];

    test('a saved chat uses its overrides over the account defaults', () async {
      final api = Api();
      api.page = {
        ...api.page,
        'chat': {
          'session_id': sid,
          'title': 'Saved chat',
          'effort_override': 'high',
          'needs_web_override': true,
          'web_mode_override': 'deep',
        },
      };
      final chat = ChatController(
        api: CortexApi(
          baseUrl: 'https://api.test/apps/cortex/v1',
          client: api.client,
        ),
        sessionId: sid,
        loadDefaults: true,
      );
      addTearDown(chat.dispose);
      await chat.open();
      expect(chat.options.effort, 'high');
      expect(chat.options.web, WebChoice.deep);
      expect(chat.options.memoryScope, 'local');
      expect(chat.hasOverrides, isTrue);

      // The account default value is stored as "inherit".
      await chat.setEffort('low');
      await chat.setMemoryScope('global');
      await chat.useAccountDefaults();
      expect(settingsPatches(api), [
        {'effort_override': null},
        {'memory_scope_override': 'global'},
        {
          'effort_override': null,
          'memory_scope_override': null,
          'thinking_override': null,
          'needs_web_override': null,
          'web_mode_override': null,
        },
      ]);
      expect(chat.hasOverrides, isFalse);
      expect(chat.options.web, WebChoice.off);
      expect(chat.options.memoryScope, 'local');
      expect(chat.options.effort, 'low');
    });

    testWidgets('a new chat saves its changed settings once it has an id', (
      tester,
    ) async {
      final (chat, api) = await pump(tester);
      await chat.setEffort('high');
      await chat.setWeb(WebChoice.medium);
      expect(settingsPatches(api), isEmpty);
      await send(tester, 'hello');
      final input = jsonDecode(
        api.requests.firstWhere((r) => r.$1 == 'POST' && r.$2 == '/chats').$3,
      );
      expect(input['effort'], 'high');
      expect(input['web_mode'], 'medium');
      expect(settingsPatches(api), [
        {
          'effort_override': 'high',
          'needs_web_override': true,
          'web_mode_override': 'medium',
        },
      ]);
      await stopReconnecting(tester, chat);
    });

    testWidgets('the options menu marks defaults and can reset the chat', (
      tester,
    ) async {
      // The fake account defaults: effort low, memory local, web off.
      final (chat, _) = await pump(
        tester,
        viewport: const Size(390, 844),
        loadDefaults: true,
      );
      await tester.tap(find.byKey(const Key('composer-options')));
      await tester.pumpAndSettle();
      expect(find.text('Effort: Low (default)'), findsOneWidget);
      expect(find.text('Memory: This chat (default)'), findsOneWidget);
      expect(find.text('Web: Off (default)'), findsOneWidget);
      expect(find.byKey(const Key('use-account-defaults')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('effort-high')));
      await tester.pumpAndSettle();
      expect(chat.overrides['effort'], 'high');
      await tester.tap(find.byKey(const Key('use-account-defaults')));
      await tester.pumpAndSettle();
      expect(chat.hasOverrides, isFalse);
      expect(chat.options.effort, 'low');
      await stopReconnecting(tester, chat);
    });
  });

  testWidgets('wide composer sets effort and memory scope for the chat', (
    tester,
  ) async {
    final (chat, _) = await pump(tester);
    await tester.tap(find.byKey(const Key('effort-choice')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('effort-high')));
    await tester.pumpAndSettle();
    expect(chat.options.effort, 'high');
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('memory-choice')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('memory-scope-global')));
    await tester.pumpAndSettle();
    expect(chat.options.memoryScope, 'global');
    expect(chat.overrides, {'effort': 'high', 'memory_scope': 'global'});
    expect(find.text('Memory: All memory'), findsWidgets);
    await stopReconnecting(tester, chat);
  });

  testWidgets('each attached file uploads alone and shows its own error', (
    tester,
  ) async {
    final api = Api()..fileErrors['tool.exe'] = 1030;
    final (chat, _) = await pump(
      tester,
      api: api,
      files: [
        (name: 'plan.pdf', contentType: 'application/pdf', bytes: [1]),
        (name: 'tool.exe', contentType: 'application/octet-stream', bytes: [2]),
        (name: 'talk.mp4', contentType: 'video/mp4', bytes: [3]),
      ],
    );
    await tester.tap(find.byKey(const Key('attach')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      api.requests.where((r) => r.$1 == 'POST' && r.$2 == '/files'),
      hasLength(3),
    );
    expect(api.requests.any((r) => r.$2 == '/files/batch'), isFalse);
    final byName = {for (final file in chat.files) file.name: file};
    expect(byName['plan.pdf']!.fileId, 'r-1');
    expect(byName['talk.mp4']!.fileId, 'r-1');
    expect(byName['tool.exe']!.fileId, isNull);
    expect(byName['tool.exe']!.errorNumber, 1030);
    expect(
      find.byTooltip(
        'The file type is not supported. Use PDF, DOC, DOCX, TXT, MD, CSV, '
        'an image, audio or video.',
      ),
      findsOneWidget,
    );
    expect(chat.hasUnreadyFiles, isTrue);
    await stopReconnecting(tester, chat);
  });

  testWidgets('a model without vision takes documents but holds images', (
    tester,
  ) async {
    final (chat, api) = await pump(
      tester,
      files: [
        (name: 'notes.md', contentType: 'text/markdown', bytes: [1]),
        (name: 'photo.png', contentType: 'image/png', bytes: [2]),
      ],
    );
    chat.modelCatalog = ChatModelCatalog.fromJson({
      'models': [
        {
          'id': 'text-only',
          'tier': 't0',
          'name': 'Text only',
          'capabilities': ['text'],
        },
      ],
      'default_model_id': 'text-only',
      'max_input_tokens': 512,
    });
    chat.selectedModelId = 'text-only';
    await tester.pump();
    final attach = tester.widget<IconButton>(find.byKey(const Key('attach')));
    expect(attach.onPressed, isNotNull);
    await tester.tap(find.byKey(const Key('attach')));
    await tester.pump(const Duration(milliseconds: 50));
    final uploads = api.requests.where((r) => r.$2 == '/files').toList();
    expect(uploads, hasLength(1));
    expect(uploads.single.$3, contains('filename="notes.md"'));
    final photo = chat.files.firstWhere((file) => file.name == 'photo.png');
    expect(photo.needsVision, isTrue);
    expect(
      find.byTooltip('This profile does not support image attachments.'),
      findsOneWidget,
    );
    await stopReconnecting(tester, chat);
  });

  testWidgets('a stalled upload ends with a retry message', (tester) async {
    final api = Api()..fileUploadGate = Completer<void>();
    final (chat, _) = await pump(
      tester,
      api: api,
      files: [
        (name: 'long.mp4', contentType: 'video/mp4', bytes: [1]),
      ],
    );
    await tester.tap(find.byKey(const Key('attach')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(chat.files.single.uploading, isTrue);
    await tester.pump(CortexApi.uploadTimeout);
    expect(chat.files.single.uploading, isFalse);
    expect(chat.files.single.timedOut, isTrue);
    expect(
      find.byTooltip('The upload took too long. Retry the file.'),
      findsOneWidget,
    );
    api.fileUploadGate!.complete();
    await stopReconnecting(tester, chat);
  });

  testWidgets('files upload first through POST /files, then go as file_ids', (
    tester,
  ) async {
    final (_, api) = await pump(
      tester,
      files: [
        (name: 'plan.pdf', contentType: 'application/pdf', bytes: [1, 2, 3]),
      ],
    );
    await tester.tap(find.byKey(const Key('attach')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(api.requests.any((r) => r.$1 == 'POST' && r.$2 == '/files'), isTrue);
    expect(find.textContaining('plan.pdf'), findsOneWidget);
    await send(tester, 'read it');
    final body =
        jsonDecode(
              api.requests
                  .firstWhere((r) => r.$2 == '/chats' && r.$1 == 'POST')
                  .$3,
            )
            as Map;
    expect(body['file_ids'], ['r-1']);
  });

  testWidgets('a saved file can be sent without a text prompt', (tester) async {
    final (chat, api) = await pump(
      tester,
      files: [
        (name: 'photo.png', contentType: 'image/png', bytes: [1, 2, 3]),
      ],
    );
    await tester.tap(find.byKey(const Key('attach')));
    await tester.pump(const Duration(milliseconds: 50));
    final sendButton = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const Key('send')),
        matching: find.byType(FilledButton),
      ),
    );
    expect(sendButton.onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('send')));
    await tester.pump(const Duration(milliseconds: 50));

    final body =
        jsonDecode(
              api.requests
                  .firstWhere(
                    (request) => request.$1 == 'POST' && request.$2 == '/chats',
                  )
                  .$3,
            )
            as Map;
    expect(body['text'], '');
    expect(body['file_ids'], ['r-1']);
    await stopReconnecting(tester, chat);
  });

  testWidgets('failed file upload blocks text send and can be retried', (
    tester,
  ) async {
    final api = Api()..fileNotSaved = true;
    final (chat, _) = await pump(
      tester,
      api: api,
      files: [
        (name: 'plan.pdf', contentType: 'application/pdf', bytes: [1, 2, 3]),
      ],
    );
    await tester.tap(find.byKey(const Key('attach')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const Key('attachment-upload-error')), findsOneWidget);
    expect(find.text('The file was not saved'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('composer-text')),
      'Read the attached plan',
    );
    await tester.pump();
    final sendButton = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const Key('send')),
        matching: find.byType(FilledButton),
      ),
    );
    expect(sendButton.onPressed, isNull);
    await chat.send('Read the attached plan');
    expect(
      api.requests.where(
        (request) => request.$1 == 'POST' && request.$2 == '/chats',
      ),
      isEmpty,
    );

    api.fileNotSaved = false;
    await tester.tap(find.byKey(const Key('attachment-retry')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const Key('attachment-upload-error')), findsNothing);
    expect(chat.files.single.fileId, 'r-1');

    await tester.tap(find.byKey(const Key('send')));
    await tester.pump(const Duration(milliseconds: 50));
    final body =
        jsonDecode(
              api.requests
                  .firstWhere(
                    (request) => request.$1 == 'POST' && request.$2 == '/chats',
                  )
                  .$3,
            )
            as Map;
    expect(body['text'], 'Read the attached plan');
    expect(body['file_ids'], ['r-1']);
    await stopReconnecting(tester, chat);
  });

  testWidgets('failed file can be removed before sending text', (tester) async {
    final api = Api()..fileNotSaved = true;
    final (chat, _) = await pump(
      tester,
      api: api,
      files: [
        (name: 'plan.pdf', contentType: 'application/pdf', bytes: [1, 2, 3]),
      ],
    );
    await tester.tap(find.byKey(const Key('attach')));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.enterText(
      find.byKey(const Key('composer-text')),
      'A question without an attachment',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('remove-file-plan.pdf')));
    await tester.pump();
    expect(chat.files, isEmpty);
    expect(find.byKey(const Key('attachment-upload-error')), findsNothing);
    final sendButton = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const Key('send')),
        matching: find.byType(FilledButton),
      ),
    );
    expect(sendButton.onPressed, isNotNull);
    await stopReconnecting(tester, chat);
  });

  testWidgets('send is blocked while an attachment upload is in flight', (
    tester,
  ) async {
    final api = Api()..fileUploadGate = Completer<void>();
    final (chat, _) = await pump(tester, api: api);
    final upload = chat.attach(
      AttachedFile('in-flight.pdf', 3, 'application/pdf', [1, 2, 3]),
    );
    await tester.pump();

    await chat.send('A question');
    expect(
      api.requests.where(
        (request) => request.$1 == 'POST' && request.$2 == '/chats',
      ),
      isEmpty,
    );

    api.fileUploadGate!.complete();
    await upload;
    await chat.send('A question');
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      api.requests.where(
        (request) => request.$1 == 'POST' && request.$2 == '/chats',
      ),
      hasLength(1),
    );
    await stopReconnecting(tester, chat);
  });

  testWidgets(
    'overlapping retries skip a file already saved by the other retry',
    (tester) async {
      final api = Api()..fileNotSaved = true;
      final (chat, _) = await pump(tester, api: api);
      final firstFile = AttachedFile('first.pdf', 3, 'application/pdf', [
        1,
        2,
        3,
      ]);
      final secondFile = AttachedFile('second.pdf', 3, 'application/pdf', [
        4,
        5,
        6,
      ]);
      await Future.wait([chat.attach(firstFile), chat.attach(secondFile)]);
      expect(chat.hasUnreadyFiles, isTrue);

      api.fileNotSaved = false;
      final firstGate = Completer<void>();
      final secondGate = Completer<void>();
      api.fileUploadGates
        ..['first.pdf'] = firstGate
        ..['second.pdf'] = secondGate;
      final firstRetry = chat.retryFailedUploads();
      await tester.pump();
      expect(
        api.requests.where(
          (request) =>
              request.$2 == '/files' &&
              request.$3.contains('filename="first.pdf"'),
        ),
        hasLength(2),
      );

      final secondRetry = chat.retryFailedUploads();
      await tester.pump();
      expect(
        api.requests.where(
          (request) =>
              request.$2 == '/files' &&
              request.$3.contains('filename="second.pdf"'),
        ),
        hasLength(2),
      );
      secondGate.complete();
      await tester.pump();
      await secondRetry;
      expect(secondFile.fileId, 'r-1');

      firstGate.complete();
      await tester.pump();
      await firstRetry;
      expect(firstFile.fileId, 'r-1');
      expect(secondFile.fileId, 'r-1');
      expect(
        api.requests.where(
          (request) =>
              request.$2 == '/files' &&
              request.$3.contains('filename="second.pdf"'),
        ),
        hasLength(2),
      );
      await stopReconnecting(tester, chat);
    },
  );

  testWidgets('disposing a retry batch prevents later file uploads', (
    tester,
  ) async {
    final api = Api()..fileNotSaved = true;
    final (chat, _) = await pump(tester, api: api);
    final firstFile = AttachedFile('first.pdf', 3, 'application/pdf', [
      1,
      2,
      3,
    ]);
    final secondFile = AttachedFile('second.pdf', 3, 'application/pdf', [
      4,
      5,
      6,
    ]);
    await Future.wait([chat.attach(firstFile), chat.attach(secondFile)]);

    api.fileNotSaved = false;
    final firstGate = Completer<void>();
    api.fileUploadGates['first.pdf'] = firstGate;
    final retry = chat.retryFailedUploads();
    await tester.pump();
    expect(
      api.requests.where(
        (request) =>
            request.$2 == '/files' &&
            request.$3.contains('filename="first.pdf"'),
      ),
      hasLength(2),
    );
    expect(
      api.requests.where(
        (request) =>
            request.$2 == '/files' &&
            request.$3.contains('filename="second.pdf"'),
      ),
      hasLength(1),
    );

    await tester.pumpWidget(const SizedBox());
    chat.dispose();
    firstGate.complete();
    await tester.pump();
    await retry;

    expect(
      api.requests.where(
        (request) =>
            request.$2 == '/files' &&
            request.$3.contains('filename="second.pdf"'),
      ),
      hasLength(1),
    );
  });

  testWidgets('picker failures show a safe localized message', (tester) async {
    final (chat, _) = await pump(
      tester,
      picker: () async => throw PlatformException(
        code: 'picker_failed',
        message: '/private/device/path/secret.pdf',
      ),
    );

    await tester.tap(find.byKey(const Key('attach')));
    await tester.pump();

    expect(find.byKey(const Key('attachment-picker-error')), findsOneWidget);
    expect(
      find.text("Couldn't open the file picker. Please try again."),
      findsOneWidget,
    );
    expect(find.textContaining('/private/device/path'), findsNothing);
    await stopReconnecting(tester, chat);
  });

  testWidgets('late picker result is discarded after the chat changes', (
    tester,
  ) async {
    final api = CortexApi(baseUrl: 'https://api.test', client: Api().client);
    final oldChat = ChatController(api: api);
    final newChat = ChatController(api: api);
    final pending = Completer<List<PickedFile>>();
    Future<List<PickedFile>> picker() => pending.future;

    await tester.pumpWidget(composerHost(oldChat, picker));
    await tester.tap(find.byKey(const Key('attach')));
    await tester.pump();
    await tester.pumpWidget(composerHost(newChat, picker));

    pending.complete([
      (name: 'late.pdf', contentType: 'application/pdf', bytes: [1, 2, 3]),
    ]);
    await tester.pump();

    expect(oldChat.files, isEmpty);
    expect(newChat.files, isEmpty);
    expect(find.byKey(const Key('attachment-picker-error')), findsNothing);

    await tester.pumpWidget(const SizedBox());
    oldChat.dispose();
    newChat.dispose();
  });

  testWidgets('late picker error is discarded after the chat changes', (
    tester,
  ) async {
    final api = CortexApi(baseUrl: 'https://api.test', client: Api().client);
    final oldChat = ChatController(api: api);
    final newChat = ChatController(api: api);
    final pending = Completer<List<PickedFile>>();
    pending.future.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    Future<List<PickedFile>> picker() => pending.future;

    await tester.pumpWidget(composerHost(oldChat, picker));
    await tester.tap(find.byKey(const Key('attach')));
    await tester.pump();
    await tester.pumpWidget(composerHost(newChat, picker));

    pending.completeError(
      PlatformException(
        code: 'picker_failed',
        message: '/private/device/path/secret.pdf',
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('attachment-picker-error')), findsNothing);
    expect(find.textContaining('/private/device/path'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    oldChat.dispose();
    newChat.dispose();
  });

  testWidgets('picker error clears when the chat changes', (tester) async {
    final api = CortexApi(baseUrl: 'https://api.test', client: Api().client);
    final oldChat = ChatController(api: api);
    final newChat = ChatController(api: api);

    await tester.pumpWidget(
      composerHost(
        oldChat,
        () async => throw PlatformException(code: 'picker_failed'),
      ),
    );
    await tester.tap(find.byKey(const Key('attach')));
    await tester.pump();
    expect(find.byKey(const Key('attachment-picker-error')), findsOneWidget);

    await tester.pumpWidget(composerHost(newChat, () async => const []));

    expect(find.byKey(const Key('attachment-picker-error')), findsNothing);

    await tester.pumpWidget(const SizedBox());
    oldChat.dispose();
    newChat.dispose();
  });

  testWidgets('opening a chat with a running output replays its events', (
    tester,
  ) async {
    final api = Api();
    api.page = {
      'chat': {'session_id': sid, 'title': 'Saved chat', 'is_pinned': false},
      'inputs': [
        {'input_id': 'i-1', 'text': 'earlier question'},
      ],
      'outputs': [
        {
          'input_id': 'i-1',
          'output_id': oid,
          'session_id': sid,
          'status': 'running',
          'text': '',
          'sources': [],
          'memories': [],
        },
      ],
    };
    api.streamFor = (r) => [
      sse(1, 'token', {'text': 'replayed'}),
      sse(2, 'done', {
        'session_id': sid,
        'output_id': oid,
        'tokens': {'input': 1, 'output': 1},
        'total_ms': 5,
      }),
    ];
    await pump(tester, session: sid, api: api);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(find.text('Saved chat'), findsOneWidget);
    expect(
      api.requests.any((r) => r.$2 == '/chats/$sid/outputs/$oid/events'),
      isTrue,
    );
    expect(find.textContaining('replayed'), findsOneWidget);
  });
  test(
    'history reload and older pages preserve chronological input/output pairs',
    () async {
      final fake = Api();
      Map<String, dynamic> page(int start) => {
        'chat': {'session_id': sid},
        'inputs': [
          for (var i = start + 19; i >= start; i--)
            {
              'input_id': 'i-$i',
              'text': 'question $i',
              'created_at': '2026-11-11T22:30:00Z',
            },
        ],
        'outputs': [
          for (var i = start; i < start + 20; i++)
            {
              'input_id': 'i-$i',
              'output_id': 'o-$i',
              'status': 'done',
              'text': 'answer $i',
            },
        ],
      };
      fake.page = page(20);
      final controller = ChatController(
        api: CortexApi(
          baseUrl: 'https://api.test/apps/cortex/v1',
          client: fake.client,
        ),
        sessionId: sid,
      );
      addTearDown(controller.dispose);
      await controller.open();
      expect(controller.exchanges.map((e) => e.text), [
        for (var i = 20; i < 40; i++) 'question $i',
      ]);
      await controller.open();
      expect(controller.exchanges.length, 20);
      fake.page = page(0);
      await Future.wait([controller.loadOlder(), controller.loadOlder()]);
      expect(controller.exchanges.map((e) => e.text), [
        for (var i = 0; i < 40; i++) 'question $i',
      ]);
      for (var i = 0; i < 40; i++) {
        expect(controller.exchanges[i].output.answer.toString(), 'answer $i');
      }
      expect(
        fake.requests.where((r) => r.$2.contains('before=i-20')).length,
        1,
      );
      expect(
        controller.exchanges.first.createdAt,
        DateTime.parse('2026-11-11T22:30:00Z').toLocal(),
      );
    },
  );

  testWidgets('both message roles copy and user timestamps use local time', (
    tester,
  ) async {
    final fake = Api();
    fake.page = {
      'chat': {'session_id': sid, 'title': 'Saved chat'},
      'inputs': [
        {
          'input_id': 'i-time',
          'text': 'Copy this question',
          'created_at': '2026-11-11T22:30:00Z',
        },
      ],
      'outputs': [
        {
          'input_id': 'i-time',
          'output_id': oid,
          'status': 'done',
          'text': 'Copy **this answer**',
        },
      ],
    };
    String? clipboard;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final (chat, _) = await pump(tester, session: sid, api: fake);
    expect(find.byType(SelectionArea), findsOneWidget);
    final stamp = tester.widget<Text>(
      find.byKey(const ValueKey('message-time-i-time')),
    );
    final context = tester.element(
      find.byKey(const ValueKey('message-time-i-time')),
    );
    final local = DateTime.parse('2026-11-11T22:30:00Z').toLocal();
    final format = MaterialLocalizations.of(context);
    expect(
      stamp.data,
      '${format.formatMediumDate(local)} ${format.formatTimeOfDay(TimeOfDay.fromDateTime(local), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}',
    );
    await tester.tap(find.byTooltip('Copy').first);
    await tester.pump();
    expect(clipboard, 'Copy this question');
    await tester.tap(find.byTooltip('Copy').last);
    await tester.pump();
    expect(clipboard, 'Copy **this answer**');
    await stopReconnecting(tester, chat);
  });

  testWidgets(
    'multi-file batch upload caps at 10, hydrates input_attachments, and sends effort/memory_scope',
    (tester) async {
      final fake = Api();
      fake.page = {
        'chat': {
          'session_id': sid,
          'title': 'Multi-file chat',
          'is_pinned': false,
          // The chat page returns the overrides of this chat (cortex_api).
          'effort_override': 'high',
          'memory_scope_override': 'local',
        },
        'inputs': [
          {
            'input_id': 'i-multi',
            'text': 'Check these files',
            'created_at': '2026-11-11T22:30:00Z',
          },
        ],
        'input_attachments': {
          'i-multi': [
            {'file_id': 'f-1', 'filename': 'notes.md'},
            {'file_id': 'f-2', 'filename': 'budget.csv'},
          ],
        },
        'outputs': [
          {
            'input_id': 'i-multi',
            'output_id': oid,
            'session_id': sid,
            'status': 'done',
            'text': 'Read both.',
          },
        ],
      };
      final (loaded, _) = await pump(tester, session: sid, api: fake);
      expect(find.text('notes.md'), findsOneWidget);
      expect(find.text('budget.csv'), findsOneWidget);
      expect(loaded.options.effort, 'high');
      expect(loaded.options.memoryScope, 'local');
      await stopReconnecting(tester, loaded);

      final picked = [
        for (var i = 1; i <= 12; i++)
          (
            name: 'doc_$i.txt',
            contentType: 'text/plain',
            bytes: utf8.encode('body $i'),
          ),
      ];
      final freshApi = Api();
      final freshCortex = CortexApi(
        baseUrl: 'https://api.test/apps/cortex/v1',
        client: freshApi.client,
      );
      final chat = ChatController(api: freshCortex);
      addTearDown(chat.dispose);
      chat.modelCatalog = ChatModelCatalog.fromJson({
        'models': [
          {
            'id': 'cortex-t0',
            'name': 'T0',
            'tier': 't0',
            'max_input_tokens': 5120,
          },
        ],
        'budget': {'unit': 'utf8_bytes', 'bytes_per_token': 3, 'copies': 2},
      });
      chat.selectedModelId = 'cortex-t0';
      await chat.attachMany([
        for (final f in picked)
          AttachedFile(f.name, f.bytes.length, f.contentType, f.bytes),
      ]);
      expect(chat.files.length, ChatController.maxAttachments);
      expect(chat.atFileLimit, isTrue);
      await tester.runAsync(() async {});
    },
  );

  testWidgets('empty chat greeting renders futuristic robot cast on wide screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final (chat, _) = await pump(tester, session: null);
    addTearDown(chat.dispose);

    final avatar = tester.widget<AsodyaFloatingAvatar>(
      find.byType(AsodyaFloatingAvatar),
    );
    expect(avatar.castMember, AsodyaCastMember.robot);
    expect(avatar.pose, AsodyaCastPose.welcome);
    expect(tester.takeException(), isNull);
  });
}
