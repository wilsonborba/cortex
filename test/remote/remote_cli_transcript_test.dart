import 'dart:async';
import 'dart:convert';

import 'package:cortex/dal/remote/remote_cli_api.dart';
import 'package:cortex/domain/models/api.dart';
import 'package:cortex/domain/models/remote_cli.dart';
import 'package:cortex/domain/models/remote_cli_history.dart';
import 'package:cortex/domain/services/remote_cli_controller.dart';
import 'package:cortex/domain/services/remote_cli_gateway.dart';
import 'package:cortex/domain/services/remote_cli_history_gateway.dart';
import 'package:cortex/domain/services/remote_cli_transcript_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';
final chat = id(1), otherChat = id(2), input = id(10), output = id(20);
Map<String, dynamic> pageJson({
  String? chatId,
  String status = 'done',
  String answer = 'Saved answer',
  List<int> entries = const [10],
}) => {
  'chat': {
    'session_id': chatId ?? chat,
    'app_id': 'cortex',
    'chat_origin': 'cli',
    'title': 'Saved CLI conversation',
    'updated_at': '2026-12-05T10:00:00Z',
  },
  'inputs': [
    for (final n in entries)
      {
        'input_id': id(n),
        'session_id': chatId ?? chat,
        'text': 'Repeated question',
        'created_at':
            '2026-12-05T10:00:${(n % 60).toString().padLeft(2, '0')}Z',
      },
  ],
  'outputs': [
    for (final n in entries)
      {
        'output_id': id(n + 10),
        'input_id': id(n),
        'session_id': chatId ?? chat,
        'status': n == 10 ? status : 'done',
        'text': n == 10 ? answer : 'Answer $n',
        'created_at':
            '2026-12-05T10:01:${(n % 60).toString().padLeft(2, '0')}Z',
      },
  ],
};
RemoteCliHistoryPage page({
  String? chatId,
  String status = 'done',
  String answer = 'Saved answer',
  List<int> entries = const [10],
}) => RemoteCliHistoryPage.fromJson(
  pageJson(chatId: chatId, status: status, answer: answer, entries: entries),
);
Future<void> flush() async {
  for (var n = 0; n < 8; n++) {
    await Future<void>.delayed(Duration.zero);
  }
}

class History implements RemoteCliHistoryGateway {
  RemoteCliHistoryPage current = page();
  Future<RemoteCliHistoryPage> Function(String, String?)? load;
  final requests = <({String chatId, String? before})>[];
  final streamRequests = <({String chatId, String outputId, int after})>[];
  final streams = <StreamController<ChatEvent>>[];
  @override
  Future<List<RemoteCliConversation>> conversations() async => [
    current.conversation,
  ];
  @override
  Future<RemoteCliHistoryPage> conversationPage(
    String chatId, {
    String? before,
    int limit = 20,
  }) async {
    requests.add((chatId: chatId, before: before));
    return load == null ? current : await load!(chatId, before);
  }

  @override
  Stream<ChatEvent> conversationEvents(
    String chatId,
    String outputId, {
    required int after,
  }) {
    streamRequests.add((chatId: chatId, outputId: outputId, after: after));
    final stream = StreamController<ChatEvent>();
    streams.add(stream);
    return stream.stream;
  }

  Future<void> close() async {
    for (final stream in streams) {
      await stream.close();
    }
  }

  final deletedChats = <String>[];
  @override
  Future<void> deleteConversation(String chatId) async {
    deletedChats.add(chatId);
  }
}

class Gateway extends History implements RemoteCliGateway {
  String? binding = chat;
  final sessionReplies = <Future<List<RemoteCliSession>>>[];
  final control = StreamController<RemoteCliEvent>.broadcast();
  Completer<int?>? pendingPrompt;
  Completer<int>? pendingCancel;
  final submittedPrompts = <String>[];
  RemoteCliSession get session => RemoteCliSession(
    id: id(100),
    deviceName: 'Laptop',
    platform: 'linux',
    lastSeen: DateTime.utc(2026),
    online: true,
    chatSessionId: binding,
  );
  @override
  Future<List<RemoteCliSession>> sessions() async =>
      sessionReplies.isEmpty ? [session] : await sessionReplies.removeAt(0);
  @override
  Stream<RemoteCliEvent> events(String sessionId, {required int after}) =>
      control.stream;
  @override
  Future<int?> sendPrompt(
    String sessionId,
    String prompt, {
    List<String> fileIds = const [],
  }) async {
    submittedPrompts.add(prompt);
    return pendingPrompt == null ? 7 : await pendingPrompt!.future;
  }

  @override
  Future<int> cancel(String sessionId, {String? turnId}) async =>
      pendingCancel == null ? 41 : await pendingCancel!.future;
  @override
  Future<void> answerApproval(
    String sessionId,
    String approvalId, {
    required bool approved,
  }) async {}
  @override
  Future<String> uploadFile({
    required String name,
    required List<int> bytes,
    required String contentType,
  }) async => 'selected-file';
  @override
  Future<DownloadedFileContent> fileContent(
    String fileId, {
    int maxBytes = 5 * 1024 * 1024,
  }) async => const DownloadedFileContent(contentType: 'image/png', bytes: []);
  final deletedSessions = <String>[];
  @override
  Future<void> deleteSession(String sessionId) async {
    deletedSessions.add(sessionId);
  }

  @override
  Future<void> close() async {
    await control.close();
    await super.close();
  }
}

RemoteCliEvent accept(int commandId) => RemoteCliEvent(
  id: 1,
  kind: 'progress',
  payload: {
    'event': 'stage',
    'stage': 'accept',
    'status': 'started',
    'command_id': commandId,
    'turn_id': id(21),
  },
  createdAt: DateTime.utc(2026),
);

void main() {
  test(
    'history rejects web or foreign conversation data instead of mixing partitions',
    () {
      final raw = pageJson();
      (raw['chat'] as Map)['chat_origin'] = 'web';
      expect(() => RemoteCliHistoryPage.fromJson(raw), throwsFormatException);
      final foreign = pageJson();
      (foreign['outputs'] as List).first['session_id'] = otherChat;
      expect(
        () => RemoteCliHistoryPage.fromJson(foreign),
        throwsFormatException,
      );
    },
  );
  test(
    'completed saved prompts and answers survive without a Remote event stream',
    () async {
      final gateway = History()..current = page(entries: [11, 10]);
      final controller = RemoteCliTranscriptController(gateway: gateway);
      await controller.bind(chat);
      expect(controller.orderedInputs.map((e) => e.id), [id(10), id(11)]);
      expect(controller.inputs.values.map((e) => e.text).toSet(), {
        'Repeated question',
      });
      expect(controller.views[output]!.answer.toString(), 'Saved answer');
      expect(gateway.streamRequests, isEmpty);
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'running replay deduplicates cursors and replaces terminal snapshot exactly once',
    () async {
      final gateway = History()
        ..current = page(status: 'running', answer: 'Cursorless SQL text');
      final controller = RemoteCliTranscriptController(gateway: gateway);
      await controller.bind(chat);
      expect(controller.views[output]!.answer.toString(), isEmpty);
      final events = gateway.streams.single;
      events.add(const ChatEvent(1, 'token', '', {'text': 'Hello'}));
      events.add(const ChatEvent(1, 'token', '', {'text': 'Hello'}));
      await flush();
      expect(controller.views[output]!.answer.toString(), 'Hello');
      gateway.current = page(answer: 'Hello');
      events.add(
        ChatEvent(2, 'done', '', {'session_id': chat, 'output_id': output}),
      );
      await flush();
      expect(controller.views[output]!.answer.toString(), 'Hello');
      expect(controller.views[output]!.status, 'done');
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'stale history cannot overwrite a newly selected conversation',
    () async {
      final delayed = Completer<RemoteCliHistoryPage>();
      final gateway = History()
        ..load = (id, _) async => id == chat
            ? delayed.future
            : page(chatId: otherChat, answer: 'New conversation');
      final controller = RemoteCliTranscriptController(gateway: gateway);
      final old = controller.bind(chat);
      await flush();
      await controller.bind(otherChat);
      delayed.complete(page(answer: 'Old conversation'));
      await old;
      expect(controller.chatId, otherChat);
      expect(controller.views[output]!.answer.toString(), 'New conversation');
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'a refresh during an outstanding history read schedules a fresh read',
    () async {
      final delayed = Completer<RemoteCliHistoryPage>();
      var calls = 0;
      final gateway = History()
        ..load = (_, _) async =>
            ++calls == 1 ? delayed.future : page(entries: [11, 10]);
      final controller = RemoteCliTranscriptController(gateway: gateway);
      final initial = controller.bind(chat);
      await flush();
      final refreshing = controller.refresh();
      delayed.complete(page());
      await initial;
      await refreshing;
      expect(calls, 2);
      expect(controller.inputs, hasLength(2));
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'a missing output event never fabricates completion or appends out-of-order text',
    () async {
      final gateway = History()..current = page(status: 'running', answer: '');
      final controller = RemoteCliTranscriptController(
        gateway: gateway,
        reconnectDelay: const Duration(hours: 1),
      );
      await controller.bind(chat);
      final events = gateway.streams.single;
      events.add(const ChatEvent(1, 'token', '', {'text': 'A'}));
      events.add(const ChatEvent(3, 'token', '', {'text': 'C'}));
      await flush();
      expect(controller.views[output]!.answer.toString(), 'A');
      expect(controller.views[output]!.running, isTrue);
      expect(controller.outputFailures.containsKey(output), isTrue);
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'older pages preserve the active output buffer and do not subscribe twice',
    () async {
      final gateway = History()
        ..current = page(
          status: 'running',
          answer: '',
          entries: List.generate(20, (i) => i + 10),
        );
      gateway.load = (_, before) async =>
          before == null ? gateway.current : page(entries: [9]);
      final controller = RemoteCliTranscriptController(gateway: gateway);
      await controller.bind(chat);
      gateway.streams.single.add(
        const ChatEvent(1, 'token', '', {'text': 'Live'}),
      );
      await flush();
      await controller.loadOlder();
      expect(controller.orderedInputs.first.id, id(9));
      expect(controller.views[output]!.answer.toString(), 'Live');
      expect(gateway.streamRequests, hasLength(1));
      expect(controller.hasOlder, isFalse);
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'phone acceptance merges the pending prompt by command ID after early history',
    () async {
      final gateway = Gateway()..pendingPrompt = Completer<int?>();
      final controller = RemoteCliController(gateway: gateway);
      await controller.openSession(gateway.session);
      await flush();
      final sending = controller.sendPrompt('Repeated question');
      await flush();
      gateway.current = page(entries: [11, 10]);
      await controller.transcript!.refresh();
      gateway.control.add(accept(7));
      await flush();
      gateway.pendingPrompt!.complete(7);
      await sending;
      await flush();
      expect(
        controller.turns.where((t) => t.prompt == 'Repeated question'),
        hasLength(2),
      );
      expect(
        controller.turns.where((t) => t.remoteTurnId == id(21)),
        hasLength(1),
      );
      expect(controller.turns.last.commandId, 7);
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'terminal history releases a history-born running turn without Remote turn_end',
    () async {
      final gateway = Gateway()..current = page(status: 'running', answer: '');
      final controller = RemoteCliController(gateway: gateway);
      await controller.openSession(gateway.session);
      await flush();
      expect(controller.turnRunning, isTrue);
      gateway.current = page(answer: 'Finished');
      await controller.transcript!.refresh();
      expect(controller.turns.single.status, RemoteCliTurnStatus.complete);
      expect(controller.turnRunning, isFalse);
      expect(controller.turns.single.answer, 'Finished');
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'parent snapshot completion preserves an explicitly running child',
    () async {
      final gateway = Gateway()..current = page(status: 'running', answer: '');
      final controller = RemoteCliController(gateway: gateway);
      await controller.openSession(gateway.session);
      await flush();
      gateway.control.add(
        RemoteCliEvent(
          id: 1,
          kind: 'progress',
          payload: {
            'turn_id': output,
            'stage': 'child_running',
            'status': 'running',
          },
          createdAt: DateTime.utc(2026),
        ),
      );
      await flush();
      gateway.current = page(answer: 'Parent answer');
      await controller.transcript!.refresh();
      expect(controller.turnRunning, isTrue);
      expect(controller.turns.single.childExecutionPending, isTrue);
      gateway.control.add(
        RemoteCliEvent(
          id: 2,
          kind: 'progress',
          payload: {
            'turn_id': output,
            'stage': 'child_complete',
            'status': 'completed',
          },
          createdAt: DateTime.utc(2026),
        ),
      );
      await flush();
      expect(controller.turnRunning, isFalse);
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'delayed running page cannot downgrade a newer terminal snapshot',
    () async {
      final oldPage = Completer<RemoteCliHistoryPage>();
      final gateway = History()
        ..current = page(
          status: 'running',
          answer: '',
          entries: List.generate(20, (i) => i + 10),
        );
      gateway.load = (_, before) async =>
          before == null ? gateway.current : oldPage.future;
      final controller = RemoteCliTranscriptController(gateway: gateway);
      await controller.bind(chat);
      final older = controller.loadOlder();
      await flush();
      gateway.current = page(answer: 'Final answer');
      await controller.refresh();
      oldPage.complete(page(status: 'running', answer: '', entries: [9, 10]));
      await older;
      expect(controller.views[output]!.running, isFalse);
      expect(controller.outputs[output]!.snapshot.status, 'done');
      expect(controller.views[output]!.answer.toString(), 'Final answer');
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'a disjoint latest-page refresh retains its gap cursor against an older request',
    () async {
      final oldPage = Completer<RemoteCliHistoryPage>();
      final gateway = History()
        ..current = page(entries: List.generate(20, (i) => i + 30));
      gateway.load = (_, before) async =>
          before == null ? gateway.current : oldPage.future;
      final controller = RemoteCliTranscriptController(gateway: gateway);
      await controller.bind(chat);
      final older = controller.loadOlder();
      await flush();
      gateway.current = page(entries: List.generate(20, (i) => i + 50));
      await controller.refresh();
      oldPage.complete(page(entries: [29]));
      await older;
      gateway.load = (_, before) async => page(entries: [49]);
      await controller.loadOlder();
      final expectedCursor = gateway.current.inputs.toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      expect(gateway.requests.last.before, expectedCursor.first.id);
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'an older sessions-list response cannot roll back a newly bound conversation',
    () async {
      final gateway = Gateway();
      final controller = RemoteCliController(gateway: gateway);
      await controller.openSession(gateway.session);
      await flush();
      final oldSession = gateway.session;
      final oldList = Completer<List<RemoteCliSession>>();
      gateway.sessionReplies.add(oldList.future);
      final refresh = controller.refreshSessions();
      await flush();
      gateway.binding = otherChat;
      gateway.current = page(chatId: otherChat, answer: 'New binding');
      gateway.control.add(
        RemoteCliEvent(
          id: 1,
          kind: 'progress',
          payload: {'stage': 'accept', 'status': 'started', 'turn_id': output},
          createdAt: DateTime.utc(2026),
        ),
      );
      await flush();
      expect(controller.activeSession!.chatSessionId, otherChat);
      oldList.complete([oldSession]);
      await refresh;
      await flush();
      expect(controller.activeSession!.chatSessionId, otherChat);
      expect(controller.transcript!.chatId, otherChat);
      expect(controller.turns.single.answer, 'New binding');
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'history merge preserves pending cancel request ownership across prompt HTTP completion',
    () async {
      final gateway = Gateway()
        ..pendingPrompt = Completer<int?>()
        ..pendingCancel = Completer<int>();
      final controller = RemoteCliController(gateway: gateway);
      await controller.openSession(gateway.session);
      await flush();
      final sending = controller.sendPrompt('Repeated question');
      await flush();
      final cancelling = controller.cancel();
      await flush();
      final raw = pageJson(entries: [11, 10]);
      (raw['outputs'] as List).first['status'] = 'running';
      (raw['outputs'] as List).first['text'] = '';
      gateway.current = RemoteCliHistoryPage.fromJson(raw);
      await controller.transcript!.refresh();
      gateway.control.add(accept(7));
      await flush();
      gateway.pendingPrompt!.complete(7);
      await sending;
      await flush();
      final turn = controller.turns
          .where((t) => t.remoteTurnId == id(21))
          .single;
      expect(turn.cancelPending, isTrue);
      gateway.pendingCancel!.complete(41);
      await cancelling;
      expect(turn.cancelCommandId, 41);
      gateway.control.add(
        RemoteCliEvent(
          id: 2,
          kind: 'progress',
          payload: {'command_id': 41, 'status': 'no_active_turn'},
          createdAt: DateTime.utc(2026),
        ),
      );
      await flush();
      expect(controller.cancelQueued, isFalse);
      expect(turn.active, isFalse);
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'a lost queue HTTP reply preserves observed work and reports delivery uncertainty',
    () async {
      final gateway = Gateway()
        ..binding = null
        ..pendingPrompt = Completer<int?>();
      final controller = RemoteCliController(gateway: gateway);
      await controller.openSession(gateway.session);
      final sending = controller.sendPrompt('Repeated question');
      await flush();
      gateway.control.add(accept(7));
      await flush();
      gateway.pendingPrompt!.completeError(
        const ApiError(0, null, 'Lost reply'),
      );
      expect(await sending, isFalse);
      expect(
        controller.commandStatus,
        RemoteCliCommandStatus.promptStatusUnknown,
      );
      expect(controller.turns.single.remoteTurnId, id(21));
      expect(controller.turns.single.status, RemoteCliTurnStatus.running);
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'Android Remote lists only explicitly shared top-level CLI conversations',
    () async {
      final api = RemoteCliApi(
        baseUrl: 'https://api.test/apps/cortex/v1',
        client: MockClient((request) async {
          expect(request.url.queryParameters, {
            'chat_origin': 'cli',
            'top_level_only': 'true',
            'remote_controlled_only': 'true',
          });
          return http.Response(
            jsonEncode({
              'data': [pageJson()['chat']],
            }),
            200,
          );
        }),
      );
      expect((await api.conversations()).single.id, chat);
    },
  );
  test(
    'Android resumes a saved conversation through advertised explicit UUID command',
    () async {
      final gateway = Gateway()
        ..binding = otherChat
        ..current = page(chatId: otherChat);
      final controller = RemoteCliController(gateway: gateway);
      final resuming = controller.resumeOnDevice(
        page().conversation,
        gateway.session,
      );
      await flush();
      gateway.control.add(
        RemoteCliEvent(
          id: 1,
          kind: 'progress',
          payload: {
            'stage': 'cli_commands_v1',
            'command_catalog': {
              'version': 1,
              'commands': [
                {
                  'name': '/resume',
                  'description': 'Resume a CLI conversation',
                  'remote_safe': true,
                },
              ],
            },
          },
          createdAt: DateTime.utc(2026),
        ),
      );
      expect(await resuming, isTrue);
      expect(gateway.submittedPrompts, ['/resume $chat']);
      expect(controller.resumeStatus, RemoteCliResumeStatus.pending);
      gateway.binding = chat;
      gateway.current = page();
      gateway.control.add(
        RemoteCliEvent(
          id: 2,
          kind: 'progress',
          payload: {
            'stage': 'cli_command_result_v1',
            'command_id': 7,
            'status': 'completed',
            'command_result': {'version': 1, 'text': 'Conversation resumed.'},
          },
          createdAt: DateTime.utc(2026),
        ),
      );
      await flush();
      expect(controller.activeSession!.chatSessionId, chat);
      expect(controller.transcript!.chatId, chat);
      expect(controller.resumeStatus, RemoteCliResumeStatus.none);
      expect(controller.turns.single.answer, 'Saved answer');
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'Android never sends unsupported remote resume or resumes over running work',
    () async {
      for (final supported in [false, true]) {
        final gateway = Gateway()
          ..binding = otherChat
          ..current = page(
            chatId: otherChat,
            status: supported ? 'running' : 'done',
            answer: supported ? '' : 'Saved answer',
          );
        final controller = RemoteCliController(gateway: gateway);
        final resuming = controller.resumeOnDevice(
          page().conversation,
          gateway.session,
        );
        await flush();
        gateway.control.add(
          RemoteCliEvent(
            id: 1,
            kind: 'progress',
            payload: {
              'stage': 'cli_commands_v1',
              'command_catalog': {
                'version': 1,
                'commands': [
                  {
                    'name': supported ? '/resume' : '/stats',
                    'description': 'CLI capability',
                    'remote_safe': true,
                  },
                ],
              },
            },
            createdAt: DateTime.utc(2026),
          ),
        );
        expect(await resuming, isFalse);
        expect(gateway.submittedPrompts, isEmpty);
        expect(
          controller.resumeStatus,
          supported
              ? RemoteCliResumeStatus.busy
              : RemoteCliResumeStatus.unsupported,
        );
        controller.dispose();
        await gateway.close();
      }
    },
  );
  test(
    'leaving while awaiting capabilities cancels resume without sending a command',
    () async {
      final gateway = Gateway()
        ..binding = otherChat
        ..current = page(chatId: otherChat);
      final controller = RemoteCliController(gateway: gateway);
      final resuming = controller.resumeOnDevice(
        page().conversation,
        gateway.session,
      );
      await flush();
      await controller.closeSession();
      expect(await resuming, isFalse);
      expect(gateway.submittedPrompts, isEmpty);
      expect(controller.activeSession, isNull);
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'fast resume capability waits for pending history before deciding the CLI is idle',
    () async {
      final delayed = Completer<RemoteCliHistoryPage>();
      final gateway = Gateway()
        ..binding = otherChat
        ..current = page(chatId: otherChat, status: 'running', answer: '');
      gateway.load = (_, _) => delayed.future;
      final controller = RemoteCliController(gateway: gateway);
      final resuming = controller.resumeOnDevice(
        page().conversation,
        gateway.session,
      );
      await flush();
      gateway.control.add(
        RemoteCliEvent(
          id: 1,
          kind: 'progress',
          payload: {
            'stage': 'cli_commands_v1',
            'command_catalog': {
              'version': 1,
              'commands': [
                {
                  'name': '/resume',
                  'description': 'Resume a CLI conversation',
                  'remote_safe': true,
                },
              ],
            },
          },
          createdAt: DateTime.utc(2026),
        ),
      );
      await flush();
      expect(gateway.submittedPrompts, isEmpty);
      delayed.complete(gateway.current);
      expect(await resuming, isFalse);
      expect(controller.resumeStatus, RemoteCliResumeStatus.busy);
      expect(gateway.submittedPrompts, isEmpty);
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'navigation in the session-open microtask cannot leave resume pending on another session',
    () async {
      final gateway = Gateway()
        ..binding = otherChat
        ..current = page(chatId: otherChat);
      final controller = RemoteCliController(gateway: gateway);
      final resuming = controller.resumeOnDevice(
        page().conversation,
        gateway.session,
      );
      await controller.closeSession();
      expect(await resuming, isFalse);
      expect(controller.activeSession, isNull);
      expect(controller.resumeStatus, RemoteCliResumeStatus.none);
      expect(gateway.submittedPrompts, isEmpty);
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'late expired list failure cannot close a newer conversation binding',
    () async {
      final gateway = Gateway();
      final controller = RemoteCliController(gateway: gateway);
      await controller.openSession(gateway.session);
      await flush();
      final oldList = Completer<List<RemoteCliSession>>();
      gateway.sessionReplies.add(oldList.future);
      final refresh = controller.refreshSessions();
      await flush();
      gateway.binding = otherChat;
      gateway.current = page(chatId: otherChat, answer: 'New conversation');
      gateway.control.add(
        RemoteCliEvent(
          id: 1,
          kind: 'progress',
          payload: {'stage': 'accept', 'status': 'started', 'turn_id': output},
          createdAt: DateTime.utc(2026),
        ),
      );
      await flush();
      expect(controller.activeSession!.chatSessionId, otherChat);
      oldList.completeError(const RemoteCliFailure(404, 'Old session expired'));
      await refresh;
      await flush();
      expect(controller.activeSession!.chatSessionId, otherChat);
      expect(controller.transcript!.chatId, otherChat);
      expect(controller.turns.single.answer, 'New conversation');
      expect(controller.streamExpired, isFalse);
      expect(controller.failure, isNull);
      expect(controller.loadingSessions, isFalse);
      controller.dispose();
      await gateway.close();
    },
  );
  test(
    'CLI conversation pages explicitly select origin and before cursor',
    () async {
      final api = RemoteCliApi(
        baseUrl: 'https://api.test/apps/cortex/v1',
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.queryParameters, {
            'chat_origin': 'cli',
            'limit': '20',
            'before': id(99),
          });
          return http.Response(jsonEncode({'data': pageJson()}), 200);
        }),
      );
      expect(
        (await api.conversationPage(chat, before: id(99))).conversation.id,
        chat,
      );
    },
  );
  test(
    'canonical SSE keeps replay boundary identity even without an event ID',
    () async {
      final body =
          'event: replay_boundary\ndata: ${jsonEncode({
            'message': '',
            'data': {'protocol_version': 1, 'session_id': chat, 'output_id': output, 'replay_through': 0},
          })}\n\nid: 1\nevent: token\ndata: {"message":"","data":{"text":"Hello"}}\n\n';
      final api = RemoteCliApi(
        baseUrl: 'https://api.test/apps/cortex/v1',
        client: MockClient((request) async {
          expect(
            request.url.path,
            '/apps/cortex/v1/chats/$chat/outputs/$output/events',
          );
          expect(request.url.queryParameters, {'after': '0'});
          expect(request.headers['Accept'], 'text/event-stream');
          return http.Response(
            body,
            200,
            headers: {'content-type': 'text/event-stream'},
          );
        }),
      );
      final events = await api
          .conversationEvents(chat, output, after: 0)
          .toList();
      expect(events.map((e) => e.name), ['replay_boundary', 'token']);
      expect(events.first.data['session_id'], chat);
    },
  );

  test(
    'slash command /web stays before later DB-synced prompts across transcript refreshes',
    () async {
      final gateway = Gateway()
        ..binding = chat
        ..current = page(entries: [10], status: 'done', answer: 'Sunny');
      final controller = RemoteCliController(gateway: gateway);
      await controller.openSession(gateway.session);
      await flush();

      expect(await controller.sendPrompt('/web'), isTrue);
      gateway.control.add(
        RemoteCliEvent(
          id: 1,
          kind: 'progress',
          payload: {
            'stage': 'cli_command_result_v1',
            'command_id': 7,
            'status': 'completed',
            'command_result': {'version': 1, 'text': 'Web search is on.'},
          },
          createdAt: DateTime.utc(2026, 12, 5, 10, 0, 20),
        ),
      );
      await flush();

      gateway.pendingPrompt = Completer<int?>()..complete(8);
      gateway.current = RemoteCliHistoryPage.fromJson({
        'chat': pageJson(chatId: chat)['chat'],
        'inputs': [
          {
            'input_id': id(10),
            'session_id': chat,
            'text': 'Repeated question',
            'created_at': '2026-12-05T10:00:10Z',
          },
          {
            'input_id': id(11),
            'session_id': chat,
            'text': 'both files are related?',
            'created_at': '2026-12-05T10:02:00Z',
          },
        ],
        'outputs': [
          {
            'output_id': id(20),
            'input_id': id(10),
            'session_id': chat,
            'status': 'done',
            'text': 'Sunny',
            'created_at': '2026-12-05T10:00:12Z',
          },
          {
            'output_id': id(21),
            'input_id': id(11),
            'session_id': chat,
            'status': 'running',
            'text': '',
            'created_at': '2026-12-05T10:02:01Z',
          },
        ],
      });

      expect(await controller.sendPrompt('both files are related?'), isTrue);
      gateway.control.add(
        RemoteCliEvent(
          id: 2,
          kind: 'progress',
          payload: {
            'event': 'stage',
            'stage': 'accept',
            'status': 'started',
            'command_id': 8,
            'turn_id': id(21),
          },
          createdAt: DateTime.utc(2026, 12, 5, 10, 2, 1),
        ),
      );
      gateway.control.add(
        RemoteCliEvent(
          id: 3,
          kind: 'answer_part',
          payload: {'turn_id': id(21), 'text': 'Live streamed chunk'},
          createdAt: DateTime.utc(2026, 12, 5, 10, 2, 2),
        ),
      );
      await flush();

      expect(controller.turns.map((t) => t.prompt).toList(), [
        'Repeated question',
        '/web',
        'both files are related?',
      ]);
      expect(controller.turns.last.transcriptOutput?.running, isTrue);
      expect(controller.turns.last.answer, 'Live streamed chunk');

      controller.dispose();
      await gateway.close();
    },
  );

  test(
    'deleteConversation removes history, bound sessions, and closes open transcript',
    () async {
      final gateway = Gateway()
        ..binding = chat
        ..current = page();
      final controller = RemoteCliController(gateway: gateway);
      await controller.refreshSessions();
      await controller.openSession(controller.sessions.single);
      await flush();

      expect(await controller.deleteConversation(chat), isTrue);
      expect(gateway.deletedChats, [chat]);
      expect(controller.conversations, isEmpty);
      expect(controller.sessions, isEmpty);
      expect(controller.activeSession, isNull);
      expect(controller.turns, isEmpty);

      controller.dispose();
      await gateway.close();
    },
  );

  test(
    'transcript _follow stops retry loop on terminal 404 EVENTS_UNAVAILABLE',
    () async {
      final gateway = History()
        ..current = page(status: 'running', answer: '');
      var eventCalls = 0;
      final delayedGateway = _StreamErrorTranscriptGateway(
        gateway,
        onEvents: () {
          eventCalls++;
          return Stream<ChatEvent>.error(
            const ApiError(404, 1007, 'Events unavailable'),
          );
        },
      );
      final controller = RemoteCliTranscriptController(
        gateway: delayedGateway,
        reconnectDelay: const Duration(milliseconds: 20),
      );
      await controller.bind(chat);
      await Future<void>.delayed(const Duration(milliseconds: 90));

      expect(eventCalls, 1);
      expect(controller.outputFailures[output], isA<ApiError>());

      controller.dispose();
      await gateway.close();
    },
  );

  test(
    'parent_error and /new switch refresh conversations and keep SSE cursor',
    () async {
      final gateway = _CursorGateway()
        ..binding = chat
        ..current = page(chatId: chat, status: 'failed', answer: '');
      final controller = RemoteCliController(gateway: gateway);
      await controller.openSession(gateway.session);
      await flush();
      expect(gateway.eventCursors, [0]);

      gateway.conversationCalls = 0;
      gateway.control.add(
        RemoteCliEvent(
          id: 10,
          kind: 'progress',
          payload: {
            'turn_id': output,
            'stage': 'parent_error',
            'error_number': 1003,
            'message': 'Model timed out',
          },
          createdAt: DateTime.utc(2026),
        ),
      );
      await flush();
      expect(controller.turns.single.status, RemoteCliTurnStatus.failed);
      expect(gateway.conversationCalls, greaterThanOrEqualTo(1));

      // Simulate CLI switching to a new conversation via /new.
      gateway.binding = otherChat;
      gateway.current = page(chatId: otherChat, answer: 'Fresh session');
      gateway.control.add(
        RemoteCliEvent(
          id: 11,
          kind: 'turn_end',
          payload: {'turn_id': output, 'status': 'complete'},
          createdAt: DateTime.utc(2026),
        ),
      );
      await flush();

      expect(controller.activeSession?.chatSessionId, otherChat);
      expect(controller.transcript?.chatId, otherChat);
      expect(controller.turns.single.answer, 'Fresh session');
      expect(gateway.eventCursors, [0]);

      controller.dispose();
      await gateway.close();
    },
  );
}

class _StreamErrorTranscriptGateway implements RemoteCliHistoryGateway {
  _StreamErrorTranscriptGateway(this._inner, {required this.onEvents});
  final History _inner;
  final Stream<ChatEvent> Function() onEvents;

  @override
  Future<List<RemoteCliConversation>> conversations() => _inner.conversations();

  @override
  Future<RemoteCliHistoryPage> conversationPage(
    String chatId, {
    String? before,
    int limit = 20,
  }) => _inner.conversationPage(chatId, before: before, limit: limit);

  @override
  Stream<ChatEvent> conversationEvents(
    String chatId,
    String outputId, {
    required int after,
  }) => onEvents();

  @override
  Future<void> deleteConversation(String chatId) =>
      _inner.deleteConversation(chatId);
}

class _CursorGateway extends Gateway {
  final eventCursors = <int>[];
  int conversationCalls = 0;

  @override
  Future<List<RemoteCliConversation>> conversations() async {
    conversationCalls++;
    return super.conversations();
  }

  @override
  Stream<RemoteCliEvent> events(String sessionId, {required int after}) {
    eventCursors.add(after);
    return super.events(sessionId, after: after);
  }
}
