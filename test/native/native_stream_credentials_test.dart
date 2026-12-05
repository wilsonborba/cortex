import 'dart:async';
import 'dart:io';

import 'package:cortex/dal/remote/cortex_api.dart';
import 'package:cortex/dal/remote/remote_cli_api.dart';
import 'package:cortex/dal/remote/stream_client.dart';
import 'package:cortex/domain/models/api.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

// Only this fixture's loopback HTTP server is used. The production client
// factories remain unchanged by injection, including secure-storage wrapping.
class _LoopbackHttpOverrides extends HttpOverrides {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final previousHttpOverrides = HttpOverrides.current;
  setUpAll(() => HttpOverrides.global = _LoopbackHttpOverrides());
  tearDownAll(() => HttpOverrides.global = previousHttpOverrides);
  late HttpServer server;
  late String base;
  late Future<void> Function(HttpRequest) handle;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({
      'cortex.native.sid': 'fixture-session',
      'cortex.native.csrf': 'fixture-csrf',
    });
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    base = 'http://127.0.0.1:${server.port}';
    server.listen((request) async {
      await handle(request);
    });
  });
  tearDown(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await server.close(force: true);
  });

  bool authorized(HttpRequest request, {required bool mutation}) =>
      request.cookies.any(
        (c) => c.name == 'sid' && c.value == 'fixture-session',
      ) &&
      request.cookies.any(
        (c) => c.name == 'csrf' && c.value == 'fixture-csrf',
      ) &&
      (!mutation || request.headers.value('x-csrf-token') == 'fixture-csrf');

  Future<void> reject(HttpRequest request) async {
    request.response
      ..statusCode = 403
      ..headers.contentType = ContentType.json
      ..write('{"detail":"Missing Authentications Parameters..."}');
    await request.response.close();
  }

  test(
    'default native chat client authenticates and yields SSE before EOF',
    () async {
      final allowEnd = Completer<void>();
      addTearDown(() {
        if (!allowEnd.isCompleted) allowEnd.complete();
      });
      handle = (request) async {
        expect(request.method, 'POST');
        expect(request.uri.path, '/chats');
        if (!authorized(request, mutation: true)) return reject(request);
        await request.drain<void>();
        request.response
          ..bufferOutput = false
          ..headers.contentType = ContentType('text', 'event-stream')
          ..write('id: 1\nevent: token\ndata: {"data":{"text":"ready"}}\n\n');
        await request.response.flush();
        await allowEnd.future;
        request.response.write('id: 2\nevent: done\ndata: {"data":{}}\n\n');
        await request.response.close();
      };
      final iterator = StreamIterator(
        CortexApi(
          baseUrl: base,
        ).input(body: {'text': 'fixture', 'model_id': 'bonsai25-uncensored'}),
      );
      addTearDown(() async {
        if (!allowEnd.isCompleted) allowEnd.complete();
        await iterator.cancel();
      });
      expect(
        await iterator.moveNext().timeout(const Duration(seconds: 5)),
        isTrue,
      );
      expect(iterator.current.name, 'token');
      expect(iterator.current.data['text'], 'ready');
      expect(allowEnd.isCompleted, isFalse);
      allowEnd.complete();
      expect(
        await iterator.moveNext().timeout(const Duration(seconds: 5)),
        isTrue,
      );
      expect(iterator.current.name, 'done');
    },
  );

  test('default native remote event client carries the same session', () async {
    handle = (request) async {
      expect(request.method, 'GET');
      expect(request.uri.path, '/remote/sessions/session-1/events');
      expect(request.uri.queryParameters['cursor'], '4');
      if (!authorized(request, mutation: false)) return reject(request);
      request.response
        ..bufferOutput = false
        ..headers.contentType = ContentType('text', 'event-stream')
        ..write(
          'id: 5\ndata: {"id":5,"kind":"progress","payload":{"text":"ready"},"created_at_ms":1}\n\n',
        );
      await request.response.close();
    };
    final events = await RemoteCliApi(
      baseUrl: base,
    ).events('session-1', after: 4).toList();
    expect(events.single.id, 5);
    expect(events.single.kind, 'progress');
  });

  test(
    'default native stream client reads rotated credentials and clears logout',
    () async {
      final cookies = <String?>[];
      handle = (request) async {
        cookies.add(request.headers.value('cookie'));
        request.response.write('ok');
        await request.response.close();
      };
      final client = createStreamClient();
      addTearDown(client.close);
      await client.get(Uri.parse(base));
      FlutterSecureStorage.setMockInitialValues({
        'cortex.native.sid': 'replacement-session',
        'cortex.native.csrf': 'replacement-csrf',
      });
      await client.get(Uri.parse(base));
      FlutterSecureStorage.setMockInitialValues({});
      await client.get(Uri.parse(base));
      expect(cookies, [
        'sid=fixture-session; csrf=fixture-csrf',
        'sid=replacement-session; csrf=replacement-csrf',
        null,
      ]);
    },
  );

  test(
    'unsigned native chat remains rejected by the session/CSRF gate',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      handle = (request) async {
        expect(request.headers.value('cookie'), isNull);
        expect(request.headers.value('x-csrf-token'), isNull);
        return reject(request);
      };
      await expectLater(
        CortexApi(baseUrl: base).input(body: {'text': 'fixture'}).toList(),
        throwsA(isA<ApiError>().having((e) => e.status, 'status', 403)),
      );
    },
  );
}
