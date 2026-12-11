import 'dart:async';
import 'dart:convert';

import 'package:cortex/domain/models/remote_cli.dart';
import 'package:cortex/domain/models/remote_cli_history.dart';
import 'package:cortex/domain/models/api.dart';
import 'package:cortex/domain/services/remote_cli_controller.dart';
import 'package:cortex/domain/services/remote_cli_gateway.dart';
import 'package:cortex/core/utils/file_picker.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/screens/remote/remote_sessions_screen.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:cortex/presentation/frontend/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _validTestPng = base64.decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGP4z8DwHwAFAAH/iZk9HQAAAABJRU5ErkJggg==',
);

class _Gateway implements RemoteCliGateway {
  final incoming = StreamController<RemoteCliEvent>.broadcast();
  final uploads = <({String name, List<int> bytes, String contentType})>[];
  final prompts = <({String sessionId, String prompt, List<String> fileIds})>[];
  final approvals = <({String id, bool approved})>[];
  Completer<void>? promptGate;
  Object? sessionsError;
  bool failFirstSessionCall = false;
  int sessionCalls = 0;
  int cancelCount = 0;
  final cancelledTurnIds = <String?>[];
  final deletedSessions = <String>[];
  final artifactRequests = <String>[];
  final artifactErrors = <String, Object>{};
  List<RemoteCliSession>? sessionsOverride;

  @override
  Future<List<RemoteCliSession>> sessions() async {
    sessionCalls++;
    if (sessionsError != null &&
        (failFirstSessionCall ? sessionCalls == 1 : sessionCalls > 1)) {
      throw sessionsError!;
    }
    return sessionsOverride ??
        [
          _session('linux-session', 'Linux laptop', online: true),
          _session('offline-session', 'Office workstation', online: false),
        ];
  }

  @override
  Stream<RemoteCliEvent> events(String sessionId, {required int after}) =>
      incoming.stream;

  @override
  Future<int?> sendPrompt(
    String sessionId,
    String prompt, {
    List<String> fileIds = const [],
  }) async {
    prompts.add((sessionId: sessionId, prompt: prompt, fileIds: [...fileIds]));
    await promptGate?.future;
    return prompts.length;
  }

  @override
  Future<void> answerApproval(
    String sessionId,
    String approvalId, {
    required bool approved,
  }) async {
    approvals.add((id: approvalId, approved: approved));
  }

  @override
  Future<int> cancel(String sessionId, {String? turnId}) async {
    cancelCount++;
    cancelledTurnIds.add(turnId);
    return 41;
  }

  @override
  Future<String> uploadFile({
    required String name,
    required List<int> bytes,
    required String contentType,
  }) async {
    uploads.add((name: name, bytes: bytes, contentType: contentType));
    return 'selected-file-${uploads.length}';
  }

  @override
  Future<DownloadedFileContent> fileContent(
    String fileId, {
    int maxBytes = 5 * 1024 * 1024,
  }) async {
    artifactRequests.add(fileId);
    final error = artifactErrors[fileId];
    if (error != null) throw error;
    return DownloadedFileContent(
      contentType: 'image/png',
      bytes: _validTestPng,
    );
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    deletedSessions.add(sessionId);
  }

  Future<void> dispose() => incoming.close();
}

RemoteCliSession _session(String id, String name, {required bool online}) =>
    RemoteCliSession(
      id: id,
      deviceName: name,
      platform: 'linux',
      lastSeen: DateTime.utc(2026, 11, 25, 12),
      online: online,
    );

RemoteCliEvent _event(
  int id,
  String kind, [
  Map<String, dynamic> payload = const {},
]) => RemoteCliEvent(
  id: id,
  kind: kind,
  payload: payload,
  createdAt: DateTime.fromMillisecondsSinceEpoch(id * 1000),
);

Future<void> _pump(
  WidgetTester tester,
  RemoteCliController controller, {
  required Size size,
  RemoteFilePicker? picker,
  Brightness brightness = Brightness.dark,
  double textScale = 1,
  double keyboardInset = 0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.viewInsets = FakeViewPadding(bottom: keyboardInset);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: cortexTheme(brightness),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(
            body: RemoteSessionsScreen(
              controller: controller,
              filePicker: picker,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'slash suggestions use only current CLI capabilities and color exact commands',
    (tester) async {
      final gateway = _Gateway();
      final controller = RemoteCliController(gateway: gateway);
      await _pump(tester, controller, size: const Size(390, 844));
      await tester.tap(find.byKey(const Key('remote-session-linux-session')));
      await tester.pumpAndSettle();
      gateway.incoming.add(
        _event(1, 'progress', {
          'stage': 'cli_commands_v1',
          'command_catalog': {
            'version': 1,
            'commands': [
              {
                'name': '/model',
                'description': 'Choose a Cortex model',
                'remote_safe': true,
              },
              {
                'name': '/stats',
                'description': 'Show actual usage',
                'remote_safe': true,
              },
              {
                'name': '/quit',
                'description': 'Exit locally',
                'remote_safe': false,
              },
              {
                'name': '/resume',
                'description': 'resume a saved chat by ID',
                'remote_safe': true,
              },
            ],
          },
        }),
      );
      await tester.pump();
      await tester.pump();
      final input = find.byKey(const Key('remote-prompt'));
      await tester.enterText(input, '/');
      await tester.pump();
      expect(find.text('/model'), findsOneWidget);
      expect(find.text('/stats'), findsOneWidget);
      expect(find.text('/quit'), findsNothing);
      // The phone resumes from its chat list, not from the command picker.
      expect(find.text('/resume'), findsNothing);
      expect(controller.commands.map((c) => c.name), contains('/resume'));
      await tester.enterText(input, '/mo');
      await tester.pump();
      expect(find.text('/model'), findsOneWidget);
      expect(find.text('/stats'), findsNothing);
      await tester.tap(find.text('/model'));
      await tester.pump();
      final field = tester.widget<TextField>(input);
      expect(field.controller!.text, '/model ');
      expect(gateway.prompts, isEmpty); // Selection is not execution.
      final context = tester.element(input);
      final validSpan = field.controller!.buildTextSpan(
        context: context,
        style: field.style,
        withComposing: false,
      );
      expect(
        validSpan.children!.first.style!.color,
        Palette.from(context).successForeground,
      );
      await tester.enterText(input, '/not-supported');
      await tester.pump();
      final unknownSpan = field.controller!.buildTextSpan(
        context: context,
        style: field.style,
        withComposing: false,
      );
      expect(unknownSpan.children, isNull); // Normal input color is retained.
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
      await gateway.incoming.close();
    },
  );

  testWidgets(
    'phone flow streams progress, approval, cancel, and explicit image',
    (tester) async {
      final gateway = _Gateway();
      final controller = RemoteCliController(
        gateway: gateway,
        reconnectDelay: const Duration(hours: 1),
      );
      addTearDown(gateway.dispose);
      addTearDown(controller.dispose);
      await _pump(
        tester,
        controller,
        size: const Size(390, 844),
        picker: () async => [
          (name: 'photo.jpg', contentType: 'image/jpeg', bytes: [1, 2, 3]),
          (
            name: 'notes.pdf',
            contentType: 'application/pdf',
            bytes: [37, 80, 68, 70],
          ),
          (
            name: 'brief.doc',
            contentType: 'application/octet-stream',
            bytes: [80, 75],
          ),
        ],
      );

      expect(find.text('Linux laptop'), findsOneWidget);
      expect(find.text('Online'), findsOneWidget);
      expect(find.text('Office workstation'), findsOneWidget);
      await tester.tap(find.byKey(const Key('remote-session-linux-session')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 10));
      expect(controller.activeSession?.id, 'linux-session');

      gateway.incoming.add(
        _event(1, 'progress', {'message': 'Reading the request'}),
      );
      await tester.pump();
      await tester.pump();
      expect(controller.events, hasLength(1));
      expect(find.byKey(const Key('remote-event-list')), findsOneWidget);
      expect(find.text('Reading the request'), findsOneWidget);
      expect(find.byTooltip('Cancel turn'), findsOneWidget);

      gateway.incoming.add(
        _event(2, 'approval_request', {
          'approval_id': 'approval-1',
          'description': 'Run this command?',
        }),
      );
      await tester.pump();
      expect(find.text('Run this command?'), findsOneWidget);
      await tester.tap(find.text('Deny'));
      await tester.pump();
      expect(gateway.approvals, [(id: 'approval-1', approved: false)]);
      gateway.incoming.add(_event(3, 'turn_end', {'status': 'complete'}));
      await tester.pump();

      await tester.tap(find.byTooltip('Attach files'));
      await tester.pumpAndSettle();
      expect(gateway.uploads.map((f) => f.name), [
        'photo.jpg',
        'notes.pdf',
        'brief.doc',
      ]);
      expect(gateway.uploads.last.contentType, 'application/octet-stream');
      expect(find.text('photo.jpg'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('remote-prompt')),
        'Summarize this image',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('remote-send')));
      await tester.pump();
      await tester.pump();
      expect(
        find.descendant(
          of: find.byKey(const Key('sent-file-selected-file-3')),
          matching: find.text('brief.doc'),
        ),
        findsOneWidget,
      );
      expect(controller.attachments, isEmpty);
      expect(gateway.prompts.single.prompt, 'Summarize this image');
      expect(gateway.prompts.single.fileIds, [
        'selected-file-1',
        'selected-file-2',
        'selected-file-3',
      ]);

      gateway.incoming.add(
        _event(4, 'progress', {
          'turn_id': 'turn-photo',
          'message': 'Rendering the requested image',
        }),
      );
      gateway.incoming.add(
        _event(5, 'answer_part', {
          'turn_id': 'turn-photo',
          'text': 'The image is ready.',
        }),
      );
      gateway.incoming.add(
        _event(6, 'turn_end', {'turn_id': 'turn-photo', 'status': 'complete'}),
      );
      gateway.incoming.add(
        _event(7, 'artifact', {
          'turn_id': 'turn-photo',
          'file_id': 'artifact-1',
          'name': 'result.png',
          'content_type': 'image/png',
        }),
      );
      await tester.pump();
      final photoTurn = controller.turns.singleWhere(
        (turn) => turn.prompt == 'Summarize this image',
      );
      final userPrompt = find.byKey(Key('remote-user-prompt-${photoTurn.key}'));
      final assistantAnswer = find.text('The image is ready.');
      expect(userPrompt, findsOneWidget);
      expect(tester.getRect(userPrompt).center.dx, greaterThan(195));
      expect(
        find.ancestor(of: assistantAnswer, matching: find.byType(Card)),
        findsNothing,
      );
      expect(find.text('Prompt'), findsNothing);
      expect(find.text('Answer'), findsNothing);
      expect(find.text('Prompt sent to the CLI session.'), findsNothing);
      expect(gateway.artifactRequests, isEmpty);
      await tester.tap(
        find.byKey(const Key('remote-artifact-preview-artifact-1')),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(gateway.artifactRequests, ['artifact-1']);
      final artifactImage = find.byKey(
        const Key('remote-artifact-image-artifact-1'),
      );
      expect(artifactImage, findsOneWidget);
      final decodedRawImage = find.descendant(
        of: artifactImage,
        matching: find.byType(RawImage),
      );
      expect(decodedRawImage, findsOneWidget);
      expect(tester.widget<RawImage>(decodedRawImage).image, isNotNull);
      await tester.tap(find.byTooltip('View image larger'));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('remote-prompt')),
        'Cancel the next request',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('remote-send')));
      await tester.pump();
      expect(gateway.prompts, hasLength(2));
      gateway.incoming.add(
        _event(8, 'progress', {
          'turn_id': 'turn-cancel',
          'message': 'Starting a cancellable request',
        }),
      );
      await tester.pump();
      await tester.tap(find.byTooltip('Cancel turn'));
      await tester.pump();
      await tester.pump();
      expect(gateway.cancelCount, 1);
      expect(gateway.cancelledTurnIds, ['turn-cancel']);
      expect(
        find.text('Cancellation requested; waiting for CLI status.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('artifact preview distinguishes expiry from request failure', (
    tester,
  ) async {
    final gateway = _Gateway()
      ..artifactErrors['expired-file'] = const ApiError(404, null, 'expired')
      ..artifactErrors['offline-file'] = const ApiError(503, null, 'offline');
    final controller = RemoteCliController(
      gateway: gateway,
      reconnectDelay: const Duration(hours: 1),
    );
    addTearDown(gateway.dispose);
    addTearDown(controller.dispose);
    await _pump(tester, controller, size: const Size(390, 844));
    await tester.tap(find.byKey(const Key('remote-session-linux-session')));
    await tester.pump(const Duration(milliseconds: 100));

    gateway.incoming.add(
      _event(1, 'progress', {
        'turn_id': 'turn-1',
        'message': 'Preparing the image',
      }),
    );
    gateway.incoming.add(
      _event(2, 'turn_end', {'turn_id': 'turn-1', 'status': 'complete'}),
    );
    gateway.incoming.add(
      _event(3, 'artifact', {
        'turn_id': 'turn-1',
        'file_id': 'expired-file',
        'name': 'expired.png',
      }),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const Key('remote-artifact-preview-expired-file')),
    );
    await tester.tap(
      find.byKey(const Key('remote-artifact-preview-expired-file')),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('This file is no longer available.'), findsOneWidget);

    gateway.incoming.add(
      _event(4, 'artifact', {
        'turn_id': 'turn-1',
        'file_id': 'offline-file',
        'name': 'offline.png',
      }),
    );
    await tester.pump();
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const Key('remote-artifact-preview-offline-file')),
    );
    await tester.tap(
      find.byKey(const Key('remote-artifact-preview-offline-file')),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.text('The request failed. Check your connection and try again.'),
      findsOneWidget,
    );
    expect(gateway.artifactRequests, ['expired-file', 'offline-file']);
  });

  testWidgets(
    'phone composer remains visible with answer, approval, error, and cancel',
    (tester) async {
      final gateway = _Gateway()
        ..sessionsError = const RemoteCliFailure(503, 'fixture failure');
      final controller = RemoteCliController(
        gateway: gateway,
        reconnectDelay: const Duration(hours: 1),
      );
      addTearDown(gateway.dispose);
      addTearDown(controller.dispose);
      await _pump(tester, controller, size: const Size(390, 844));
      await tester.tap(find.byKey(const Key('remote-session-linux-session')));
      await tester.pumpAndSettle();
      gateway.incoming.add(
        _event(1, 'progress', {'turn_id': 'turn-1', 'message': 'Working'}),
      );
      gateway.incoming.add(
        _event(2, 'answer_part', {
          'turn_id': 'turn-1',
          'text': 'Reviewing files',
        }),
      );
      gateway.incoming.add(
        _event(3, 'approval_request', {
          'turn_id': 'turn-1',
          'approval_id': 'approval-1',
          'action': 'Run this command?',
        }),
      );
      await tester.pump();
      await tester.pump();
      controller.commandStatus = RemoteCliCommandStatus.commandExpired;
      controller.attachments.add(
        const RemoteCliAttachment(name: 'photo.jpg', fileId: 'file-1'),
      );
      await controller.refreshSessions();
      await tester.pump();

      final prompt = find.byKey(const Key('remote-prompt'));
      expect(prompt, findsOneWidget);
      expect(find.text('photo.jpg'), findsOneWidget);
      expect(find.text('Reviewing files'), findsOneWidget);
      expect(find.text('Run this command?'), findsOneWidget);
      expect(find.byTooltip('Cancel turn'), findsOneWidget);
      expect(
        find.text('The command expired before the CLI received it.'),
        findsOneWidget,
      );
      final promptRect = tester.getRect(prompt);
      expect(promptRect.top, greaterThanOrEqualTo(0));
      expect(promptRect.bottom, lessThanOrEqualTo(844));
    },
  );

  testWidgets(
    'remote sidebar collapses without changing the session or prompt',
    (tester) async {
      final gateway = _Gateway();
      final controller = RemoteCliController(
        gateway: gateway,
        reconnectDelay: const Duration(hours: 1),
      );
      addTearDown(gateway.dispose);
      addTearDown(controller.dispose);
      await _pump(tester, controller, size: const Size(1024, 900));
      await tester.tap(find.byKey(const Key('remote-session-linux-session')));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(
        find.byKey(const Key('remote-prompt')),
        'Keep this draft',
      );
      final session = controller.activeSession;
      final epoch = controller.operationEpoch;
      final before = tester
          .getSize(find.byKey(const Key('remote-prompt')))
          .width;
      await tester.tap(find.byKey(const Key('remote-collapse-sidebar')));
      await tester.pump();
      expect(
        find.byKey(const Key('remote-session-linux-session')),
        findsNothing,
      );
      expect(find.byKey(const Key('remote-expand-sidebar')), findsOneWidget);
      expect(controller.activeSession, same(session));
      expect(controller.operationEpoch, epoch);
      expect(
        tester.getSize(find.byKey(const Key('remote-prompt'))).width,
        greaterThan(before),
      );
      expect(find.text('Keep this draft'), findsOneWidget);
      await tester.tap(find.byKey(const Key('remote-expand-sidebar')));
      await tester.pump();
      expect(
        find.byKey(const Key('remote-session-linux-session')),
        findsOneWidget,
      );
      expect(controller.activeSession, same(session));
      expect(controller.operationEpoch, epoch);
      expect(gateway.cancelCount, 0);
      expect(gateway.deletedSessions, isEmpty);
      expect(find.text('Keep this draft'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('tablet keeps the session list beside the selected session', (
    tester,
  ) async {
    final gateway = _Gateway();
    final controller = RemoteCliController(
      gateway: gateway,
      reconnectDelay: const Duration(hours: 1),
    );
    addTearDown(gateway.dispose);
    addTearDown(controller.dispose);
    await _pump(tester, controller, size: const Size(1024, 768));
    await tester.tap(find.byKey(const Key('remote-session-offline-session')));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Office workstation'), findsWidgets);
    expect(find.text('Offline'), findsWidgets);
    expect(find.byKey(const Key('remote-prompt')), findsOneWidget);
    expect(
      find.byKey(const Key('remote-session-linux-session')),
      findsOneWidget,
    );
  });

  testWidgets('remote composer fits compact, scaled, and desktop layouts', (
    tester,
  ) async {
    for (final size in const [
      Size(320, 844),
      Size(390, 844),
      Size(1440, 1200),
    ]) {
      final keyboardInset = size.width == 320 ? 280.0 : 0.0;
      final gateway = _Gateway();
      final controller = RemoteCliController(
        gateway: gateway,
        reconnectDelay: const Duration(hours: 1),
      );
      addTearDown(gateway.dispose);
      addTearDown(controller.dispose);
      await _pump(
        tester,
        controller,
        size: size,
        brightness: Brightness.light,
        textScale: size.width == 320 ? 1.3 : 1,
        keyboardInset: keyboardInset,
      );
      await tester.tap(find.byKey(const Key('remote-session-linux-session')));
      await tester.pumpAndSettle();
      controller.attachments.add(
        const RemoteCliAttachment(
          name: 'a-very-long-photo-attachment-name-for-layout-check.jpg',
          fileId: 'photo-1',
        ),
      );
      await tester.pump();
      final prompt = find.byKey(const Key('remote-prompt'));
      await tester.tap(prompt);
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        tester
            .widget<AnimatedFractionallySizedBox>(
              find.byKey(const Key('remote-composer-focus-bar')),
            )
            .widthFactor,
        1,
      );
      await tester.enterText(prompt, 'First line\nSecond line\nThird line');
      await tester.pumpAndSettle();

      final surface = tester.getRect(
        find.byKey(const Key('remote-composer-surface')),
      );
      final promptRect = tester.getRect(prompt);
      final attachRect = tester.getRect(find.byTooltip('Attach files'));
      final send = find.byKey(const Key('remote-send'));
      final sendRect = tester.getRect(send);
      final availableBottom = size.height - keyboardInset;

      expect(surface.width, lessThanOrEqualTo(Space.chatColumnWidth));
      expect(promptRect.width, greaterThan(180));
      expect(promptRect.top, lessThan(attachRect.top));
      expect(attachRect.width, greaterThanOrEqualTo(44));
      expect(attachRect.height, greaterThanOrEqualTo(44));
      expect(sendRect.width, greaterThanOrEqualTo(44));
      expect(sendRect.height, greaterThanOrEqualTo(44));
      expect(sendRect.bottom, lessThanOrEqualTo(availableBottom));
      expect(find.byTooltip('Send prompt'), findsOneWidget);
      expect(find.text('Send prompt'), findsNothing);
      expect(
        find.text('a-very-long-photo-attachment-name-for-layout-check.jpg'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('stream follows large growth only while reader is at latest', (
    tester,
  ) async {
    final gateway = _Gateway();
    final controller = RemoteCliController(
      gateway: gateway,
      reconnectDelay: const Duration(hours: 1),
    );
    addTearDown(gateway.dispose);
    addTearDown(controller.dispose);
    await _pump(tester, controller, size: const Size(390, 844));
    await tester.tap(find.byKey(const Key('remote-session-linux-session')));
    await tester.pumpAndSettle();

    for (var i = 1; i <= 18; i++) {
      gateway.incoming.add(
        _event(i, 'progress', {'message': 'Progress update $i'}),
      );
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 250));
    final list = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(const Key('remote-event-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(list.position.extentAfter, lessThanOrEqualTo(1));

    gateway.incoming.add(
      _event(19, 'progress', {'message': 'A large update\n' * 40}),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 250));
    expect(list.position.extentAfter, lessThanOrEqualTo(1));

    await tester.drag(
      find.byKey(const Key('remote-event-list')),
      const Offset(0, 700),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(list.position.extentAfter, greaterThan(96));
    final priorOffset = list.position.pixels;
    gateway.incoming.add(
      _event(20, 'progress', {
        'message': 'New update while reading older messages',
      }),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(list.position.pixels, closeTo(priorOffset, 1));
  });

  testWidgets('desktop detail asks for a session when the list is populated', (
    tester,
  ) async {
    final gateway = _Gateway();
    final controller = RemoteCliController(gateway: gateway);
    addTearDown(gateway.dispose);
    addTearDown(controller.dispose);
    await _pump(tester, controller, size: const Size(1024, 768));

    expect(find.text('Linux laptop'), findsOneWidget);
    expect(find.text('Select a CLI session'), findsOneWidget);
  });

  testWidgets('empty desktop list explains remote setup in the detail pane', (
    tester,
  ) async {
    final gateway = _Gateway()..sessionsOverride = [];
    final controller = RemoteCliController(gateway: gateway);
    addTearDown(gateway.dispose);
    addTearDown(controller.dispose);
    await _pump(
      tester,
      controller,
      size: const Size(1440, 1000),
      brightness: Brightness.light,
    );

    expect(find.text('No CLI sessions yet'), findsNWidgets(2));
    expect(find.text('Select a CLI session'), findsNothing);
    await expectLater(
      find.byType(RemoteSessionsScreen),
      matchesGoldenFile('goldens/remote-sessions-empty-desktop-en-light.png'),
    );
  });

  testWidgets('initial session load failure does not claim the list is empty', (
    tester,
  ) async {
    final gateway = _Gateway()
      ..sessionsError = const RemoteCliFailure(503, 'fixture failure')
      ..failFirstSessionCall = true;
    final controller = RemoteCliController(gateway: gateway);
    addTearDown(gateway.dispose);
    addTearDown(controller.dispose);

    await _pump(tester, controller, size: const Size(390, 844));

    expect(
      find.text('The request failed. Check your connection and try again.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('No CLI sessions yet'), findsNothing);
  });

  testWidgets('successful empty session load still explains remote setup', (
    tester,
  ) async {
    final gateway = _Gateway()..sessionsOverride = [];
    final controller = RemoteCliController(gateway: gateway);
    addTearDown(gateway.dispose);
    addTearDown(controller.dispose);

    await _pump(tester, controller, size: const Size(390, 844));

    expect(controller.failure, isNull);
    expect(find.text('No CLI sessions yet'), findsOneWidget);
    expect(
      find.text('The request failed. Check your connection and try again.'),
      findsNothing,
    );
  });

  testWidgets('retry after initial session failure shows the recovered list', (
    tester,
  ) async {
    final gateway = _Gateway()
      ..sessionsError = const RemoteCliFailure(503, 'fixture failure')
      ..failFirstSessionCall = true;
    final controller = RemoteCliController(gateway: gateway);
    addTearDown(gateway.dispose);
    addTearDown(controller.dispose);

    await _pump(tester, controller, size: const Size(390, 844));
    expect(find.text('No CLI sessions yet'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(gateway.sessionCalls, 2);
    expect(controller.failure, isNull);
    expect(find.text('Linux laptop'), findsOneWidget);
    expect(find.text('No CLI sessions yet'), findsNothing);
    expect(
      find.text('The request failed. Check your connection and try again.'),
      findsNothing,
    );
  });

  testWidgets(
    'refresh failure retains cached sessions without an empty claim',
    (tester) async {
      final gateway = _Gateway();
      final controller = RemoteCliController(gateway: gateway);
      addTearDown(gateway.dispose);
      addTearDown(controller.dispose);

      await _pump(tester, controller, size: const Size(390, 844));
      expect(find.text('Linux laptop'), findsOneWidget);
      gateway.sessionsError = const RemoteCliFailure(503, 'fixture failure');

      await controller.refreshSessions();
      await tester.pumpAndSettle();

      expect(find.text('Linux laptop'), findsOneWidget);
      expect(
        find.text('The request failed. Check your connection and try again.'),
        findsOneWidget,
      );
      expect(find.text('No CLI sessions yet'), findsNothing);
    },
  );

  testWidgets(
    'a completed picker cannot upload into a newly selected session',
    (tester) async {
      final gateway = _Gateway();
      final controller = RemoteCliController(gateway: gateway);
      final selected = Completer<List<PickedFile>>();
      addTearDown(gateway.dispose);
      addTearDown(controller.dispose);
      await _pump(
        tester,
        controller,
        size: const Size(390, 844),
        picker: () => selected.future,
      );
      await tester.tap(find.byKey(const Key('remote-session-linux-session')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Attach files'));
      await tester.pump();

      await controller.openSession(
        _session('other-session', 'Other device', online: true),
      );
      await tester.pump();
      selected.complete([
        (name: 'private.jpg', contentType: 'image/jpeg', bytes: [1]),
      ]);
      await tester.pump();
      await tester.pump();

      expect(controller.activeSession?.id, 'other-session');
      expect(gateway.uploads, isEmpty);
    },
  );

  testWidgets('old prompt completion preserves the new session draft', (
    tester,
  ) async {
    final gateway = _Gateway()..promptGate = Completer<void>();
    final controller = RemoteCliController(
      gateway: gateway,
      reconnectDelay: const Duration(hours: 1),
    );
    addTearDown(gateway.dispose);
    addTearDown(controller.dispose);
    await _pump(tester, controller, size: const Size(390, 844));
    await tester.tap(find.byKey(const Key('remote-session-linux-session')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('remote-prompt')), 'old draft');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('remote-send')));
    await tester.tap(find.byKey(const Key('remote-send')));
    await tester.pump();
    expect(gateway.prompts.single.prompt, 'old draft');
    expect(controller.sendingPrompt, isTrue);

    await controller.openSession(
      _session('other-session', 'Other device', online: true),
    );
    await tester.pump();
    await tester.enterText(find.byKey(const Key('remote-prompt')), 'new draft');
    gateway.promptGate!.complete();
    await tester.pump();

    expect(controller.activeSession?.id, 'other-session');
    expect(find.byKey(const Key('remote-prompt')), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('remote-prompt')))
          .controller!
          .text,
      'new draft',
    );
  });

  testWidgets('delete action confirms and removes opened remote session', (
    tester,
  ) async {
    final gateway = _Gateway();
    final controller = RemoteCliController(
      gateway: gateway,
      reconnectDelay: const Duration(hours: 1),
    );
    addTearDown(gateway.dispose);
    addTearDown(controller.dispose);
    await _pump(tester, controller, size: const Size(390, 844));

    await tester.tap(find.byKey(const Key('remote-session-linux-session')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('remote-delete-conversation')), findsOneWidget);

    await tester.tap(find.byKey(const Key('remote-delete-conversation')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(gateway.deletedSessions, ['linux-session']);
    expect(controller.activeSession, isNull);
    expect(controller.sessions.map((s) => s.id), ['offline-session']);
  });

  test('RemoteCliSession parses workspace_path', () {
    final parsed = RemoteCliSession.fromJson({
      'session_id': 's1',
      'device_name': 'Laptop',
      'platform': 'linux',
      'last_seen_ms': 1000,
      'online': true,
      'workspace_path': '/home/dev/project',
    });
    expect(parsed.workspacePath, '/home/dev/project');
  });

  testWidgets('failed turn card renders localized errorNumber and message', (
    tester,
  ) async {
    final gateway = _Gateway();
    final controller = RemoteCliController(
      gateway: gateway,
      reconnectDelay: const Duration(hours: 1),
    );
    addTearDown(gateway.dispose);
    addTearDown(controller.dispose);
    await _pump(tester, controller, size: const Size(1024, 900));
    await tester.tap(find.byKey(const Key('remote-session-linux-session')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('remote-prompt')), 'Fail test');
    await tester.tap(find.byKey(const Key('remote-send')));
    await tester.pump();
    gateway.incoming.add(
      _event(1, 'progress', {
        'turn_id': 'turn-err',
        'stage': 'parent_error',
        'error_number': 1003,
        'message': 'Upstream timeout',
      }),
    );
    await tester.pumpAndSettle();

    final turn = controller.turns.single;
    expect(turn.status, RemoteCliTurnStatus.failed);
    expect(find.byKey(ValueKey('remote-turn-error-${turn.key}')), findsOneWidget);
    expect(find.textContaining('Upstream timeout'), findsOneWidget);
  });

  testWidgets(
    'constrained pane collapses sidebar and disposal preserves active session',
    (tester) async {
      final gateway = _Gateway();
      final controller = RemoteCliController(
        gateway: gateway,
        reconnectDelay: const Duration(hours: 1),
      );
      addTearDown(gateway.dispose);
      addTearDown(controller.dispose);

      tester.view.physicalSize = const Size(1024, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // 1024 window minus 260 AppShell sidebar = 764 px pane width (< 850, >= 720).
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: cortexTheme(Brightness.dark),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 764,
                height: 900,
                child: RemoteSessionsScreen(controller: controller),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('remote-session-linux-session')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('remote-collapse-sidebar')));
      await tester.pump();
      expect(find.byKey(const Key('remote-expand-sidebar')), findsOneWidget);

      final activeBefore = controller.activeSession;
      expect(activeBefore, isNotNull);

      // Navigate away (dispose RemoteSessionsScreen) and back.
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: SizedBox.shrink())),
      );
      await tester.pumpAndSettle();

      expect(controller.activeSession, same(activeBefore));
      expect(controller.sessions, isNotEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}
