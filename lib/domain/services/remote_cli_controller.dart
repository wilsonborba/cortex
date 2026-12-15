import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/api.dart';
import '../models/remote_cli.dart';
import '../models/remote_cli_history.dart';
import '../models/output.dart';
import 'remote_cli_gateway.dart';
import 'remote_cli_history_gateway.dart';
import 'remote_cli_transcript_controller.dart';

enum RemoteCliCommandStatus {
  none,
  promptSent,
  promptQueuedOffline,
  commandExpired,
  cancelPending,
  cancelled,
  turnFailed,
  turnIncomplete,
  turnNotActive,
  cancelStatusUnknown,
  promptStatusUnknown,
}

enum RemoteCliTurnStatus {
  queued,
  awaitingResponse,
  running,
  complete,
  incomplete,
  failed,
  cancelled,
}

enum RemoteCliResumeStatus { none, pending, unsupported, busy, failed }

/// One turn, keyed by its canonical output ID once the CLI accepts it.
class RemoteCliTurn {
  RemoteCliTurn({
    required this.key,
    required this.prompt,
    this.remoteTurnId,
    this.commandId,
    this.attachments = const [],
    this.status = RemoteCliTurnStatus.awaitingResponse,
  });

  final String key;
  String prompt;
  List<RemoteCliAttachment> attachments;
  String? remoteTurnId;
  int? commandId;
  int? cancelCommandId;
  bool cancelReplayTruncated = false;
  OutputView? transcriptOutput;
  String? inputId;
  bool childExecutionPending = false;
  bool remoteEnded = false;
  DateTime? serverCreatedAt;
  int? firstEventId;
  int? errorNumber;
  String? errorMessage;
  final List<RemoteCliEvent> events = [];
  final StringBuffer _answer = StringBuffer();
  RemoteCliTurnStatus status;
  bool cancelPending = false;
  bool get cancellationUnknown =>
      active && cancelReplayTruncated && !cancelPending;

  String get answer {
    final output = transcriptOutput;
    if (output == null) return _answer.toString();
    if (!output.running) return output.answer.toString();
    final streamed = output.answer.toString();
    final live = _answer.toString();
    return streamed.length >= live.length ? streamed : live;
  }

  bool get active =>
      status == RemoteCliTurnStatus.queued ||
      status == RemoteCliTurnStatus.awaitingResponse ||
      status == RemoteCliTurnStatus.running;

  void appendAnswer(Object? text) => _answer.write(text ?? '');
}

/// Owns remote-session state, stream reconnection and command deduplication.
class RemoteCliController extends ChangeNotifier {
  static const maxStoredEvents = 500;
  RemoteCliController({
    required this.gateway,
    RemoteCliHistoryGateway? historyGateway,
    this.reconnectDelay = const Duration(seconds: 2),
  }) {
    final history =
        historyGateway ??
        (gateway is RemoteCliHistoryGateway
            ? gateway as RemoteCliHistoryGateway
            : null);
    if (history != null) {
      transcript = RemoteCliTranscriptController(
        gateway: history,
        reconnectDelay: reconnectDelay,
      )..addListener(_syncTranscript);
    }
  }

  final RemoteCliGateway gateway;
  final Duration reconnectDelay;
  final sessions = <RemoteCliSession>[];
  final events = <RemoteCliEvent>[];
  RemoteCliTranscriptController? transcript;
  final conversations = <RemoteCliConversation>[];
  RemoteCliConversation? browsedConversation;
  Object? historyListFailure;
  bool _metadataRefreshing = false;
  bool _metadataDirty = false;
  int _metadataRevision = 0;
  final Set<String> _historyTurnIds = {};
  RemoteCliResumeStatus resumeStatus = RemoteCliResumeStatus.none;
  String? _resumeTargetChatId;
  bool _catalogReceived = false;
  Completer<bool>? _resumeCapability;
  final attachments = <RemoteCliAttachment>[];
  List<RemoteCliCommand> commands = const [];
  bool _commandReplayTruncated = false;
  final answeringApprovals = <String>{};
  final answeredApprovals = <String>{};

  RemoteCliSession? activeSession;
  bool loadingSessions = false;
  bool reconnecting = false;
  bool streamExpired = false;
  bool cancelQueued = false;
  bool sendingPrompt = false;
  bool get turnRunning =>
      _activeTurn?.status == RemoteCliTurnStatus.awaitingResponse ||
      _activeTurn?.status == RemoteCliTurnStatus.running;
  bool get promptAwaitingStart =>
      _activeTurn?.status == RemoteCliTurnStatus.awaitingResponse ||
      _activeTurn?.status == RemoteCliTurnStatus.queued;
  Object? failure;
  RemoteCliCommandStatus commandStatus = RemoteCliCommandStatus.none;
  int lastEventId = 0;
  int _generation = 0;
  int _sessionListGeneration = 0;
  int _sessionListRequest = 0;
  int _conversationsRequest = 0;
  bool _disposed = false;
  StreamIterator<RemoteCliEvent>? _eventIterator;
  final turns = <RemoteCliTurn>[];
  final Map<String, RemoteCliTurn> _turnsByRemoteId = {};
  final Map<int, RemoteCliTurn> _turnsByEventId = {};
  final Set<int> _expiredCommandIds = {};
  int _legacyTurnSequence = 0;
  RemoteCliTurn? _activeTurn;
  String get answerText =>
      turns.where((turn) => turn.answer.isNotEmpty).lastOrNull?.answer ?? '';
  int get operationEpoch => _generation;

  bool isCurrentSession(String sessionId, int epoch) =>
      !_disposed && _generation == epoch && activeSession?.id == sessionId;

  List<RemoteCliEvent> get approvalRequests => events
      .where((event) => event.kind == 'approval_request')
      .where((event) {
        final id = _approvalId(event);
        return id != null && !answeredApprovals.contains(id);
      })
      .toList(growable: false);

  static String? _approvalId(RemoteCliEvent event) {
    final id = event.payload['approval_id'];
    return id is String && id.isNotEmpty ? id : null;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> refreshSessions() async {
    final generation = _sessionListGeneration;
    final request = ++_sessionListRequest;
    final executionEpoch = _generation;
    final revision = ++_metadataRevision;
    loadingSessions = true;
    failure = null;
    _notify();
    try {
      final updated = await gateway.sessions();
      if (_disposed ||
          generation != _sessionListGeneration ||
          executionEpoch != _generation ||
          revision != _metadataRevision) {
        return;
      }
      sessions
        ..clear()
        ..addAll(updated);
      final current = activeSession;
      if (current != null) {
        activeSession = sessions.where((s) => s.id == current.id).firstOrNull;
        if (activeSession == null) {
          unawaited(closeSession());
        } else if (current.chatSessionId != null &&
            activeSession!.chatSessionId != current.chatSessionId) {
          await _switchConversation(activeSession!);
        } else {
          unawaited(transcript?.bind(activeSession!.chatSessionId));
        }
      }
      await _refreshConversations();
    } catch (error) {
      if (_disposed ||
          generation != _sessionListGeneration ||
          request != _sessionListRequest ||
          executionEpoch != _generation ||
          revision != _metadataRevision) {
        return;
      }
      failure = error;
      if (error is RemoteCliFailure && error.expired) {
        final closing = closeSession(clearSessions: true);
        final closeEpoch = _generation;
        await closing;
        if (_disposed ||
            closeEpoch != _generation ||
            request != _sessionListRequest) {
          return;
        }
        failure = error;
        streamExpired = true;
      }
    } finally {
      // This request may itself reopen a newly bound session. Its loading
      // indicator belongs to the list request, not that execution epoch.
      if (!_disposed &&
          generation == _sessionListGeneration &&
          request == _sessionListRequest) {
        loadingSessions = false;
        _notify();
      }
    }
  }

  Future<void> openSession(RemoteCliSession session) async {
    if (_resumeCapability?.isCompleted == false) {
      _resumeCapability!.complete(false);
    }
    _resumeCapability = null;
    _generation++;
    _metadataRevision++;
    final previous = _eventIterator;
    _eventIterator = null;
    if (previous != null) {
      unawaited(previous.cancel().catchError((Object _) {}));
    }
    activeSession = session;
    browsedConversation = null;
    resumeStatus = RemoteCliResumeStatus.none;
    _resumeTargetChatId = null;
    _catalogReceived = false;
    _metadataRefreshing = false;
    _metadataDirty = false;
    events.clear();
    turns.clear();
    _clearTurns();
    attachments.clear();
    answeringApprovals.clear();
    answeredApprovals.clear();
    lastEventId = 0;
    streamExpired = false;
    reconnecting = false;
    cancelQueued = false;
    sendingPrompt = false;
    commandStatus = RemoteCliCommandStatus.none;
    failure = null;
    _notify();
    unawaited(transcript?.bind(session.chatSessionId));
    unawaited(_listen(session.id, _generation));
  }

  Future<void> openConversation(RemoteCliConversation conversation) async {
    final connected =
        sessions.where((s) => s.chatSessionId == conversation.id).toList()
          ..sort((a, b) {
            if (a.online != b.online) return a.online ? -1 : 1;
            return b.lastSeen.compareTo(a.lastSeen);
          });
    if (connected.isNotEmpty) {
      await openSession(connected.first);
      return;
    }
    await closeSession();
    browsedConversation = conversation;
    await transcript?.bind(conversation.id);
    _notify();
  }

  Future<bool> resumeOnDevice(
    RemoteCliConversation conversation,
    RemoteCliSession device,
  ) async {
    if (_disposed ||
        !device.online ||
        transcript == null ||
        !isRemoteChatId(conversation.id)) {
      return false;
    }
    final opening = openSession(device);
    final generation = _generation;
    await opening;
    if (!isCurrentSession(device.id, generation)) return false;
    if (device.chatSessionId == conversation.id) return true;
    resumeStatus = RemoteCliResumeStatus.pending;
    _resumeTargetChatId = conversation.id;
    _notify();
    final ready = Completer<bool>();
    _resumeCapability = ready;
    void changed() {
      if (ready.isCompleted) {
        return;
      }
      if (!isCurrentSession(device.id, generation)) {
        ready.complete(false);
      } else if (_catalogReceived) {
        ready.complete(
          commands.any(
            (command) => command.name == '/resume' && command.remoteSafe,
          ),
        );
      }
    }

    addListener(changed);
    changed();
    bool supported;
    try {
      supported = await ready.future.timeout(
        const Duration(seconds: 8),
        onTimeout: () => false,
      );
    } finally {
      removeListener(changed);
      if (identical(_resumeCapability, ready)) _resumeCapability = null;
    }
    if (!isCurrentSession(device.id, generation)) return false;
    if (!supported) {
      resumeStatus = RemoteCliResumeStatus.unsupported;
      _resumeTargetChatId = null;
      _notify();
      return false;
    }
    await transcript!.refresh();
    if (!isCurrentSession(device.id, generation)) return false;
    if (transcript!.failure != null) {
      resumeStatus = RemoteCliResumeStatus.failed;
      _resumeTargetChatId = null;
      _notify();
      return false;
    }
    if (turnRunning || promptAwaitingStart || sendingPrompt) {
      resumeStatus = RemoteCliResumeStatus.busy;
      _resumeTargetChatId = null;
      _notify();
      return false;
    }
    final queued = await sendPrompt('/resume ${conversation.id}');
    if (!isCurrentSession(device.id, generation)) {
      return activeSession?.id == device.id &&
          activeSession?.chatSessionId == conversation.id;
    }
    if (!queued) {
      resumeStatus = RemoteCliResumeStatus.failed;
      _resumeTargetChatId = null;
      _notify();
    }
    return queued;
  }

  Future<void> _refreshConversations() async {
    final history = transcript?.gateway;
    if (_disposed || history == null) return;
    final generation = _sessionListGeneration;
    final currentRequest = ++_conversationsRequest;
    try {
      final saved = await history.conversations();
      if (_disposed ||
          generation != _sessionListGeneration ||
          currentRequest != _conversationsRequest) {
        return;
      }
      conversations
        ..clear()
        ..addAll(saved);
      historyListFailure = null;
    } catch (error) {
      if (!_disposed &&
          generation == _sessionListGeneration &&
          currentRequest == _conversationsRequest) {
        historyListFailure = error;
      }
    }
    if (!_disposed &&
        generation == _sessionListGeneration &&
        currentRequest == _conversationsRequest) {
      _notify();
    }
  }

  Future<void> _switchConversation(RemoteCliSession current) async {
    if (_disposed) return;
    activeSession = current;
    browsedConversation = null;
    if (current.chatSessionId == _resumeTargetChatId) {
      _resumeTargetChatId = null;
      resumeStatus = RemoteCliResumeStatus.none;
    } else if (_resumeTargetChatId != null) {
      _resumeTargetChatId = null;
      resumeStatus = RemoteCliResumeStatus.none;
    }
    _clearTurns();
    attachments.clear();
    answeringApprovals.clear();
    answeredApprovals.clear();
    cancelQueued = false;
    sendingPrompt = false;
    commandStatus = RemoteCliCommandStatus.none;
    failure = null;
    _notify();
    await transcript?.bind(current.chatSessionId);
  }

  /// Events announce activity; the session metadata identifies its saved chat.
  Future<void> _refreshBinding(
    String sessionId,
    int generation, {
    bool refreshHistoryList = false,
  }) async {
    if (_disposed || generation != _generation) return;
    if (_metadataRefreshing) {
      _metadataDirty = true;
      return;
    }
    _metadataRefreshing = true;
    try {
      do {
        _metadataDirty = false;
        final revision = ++_metadataRevision;
        final updated = await gateway.sessions();
        if (_disposed ||
            generation != _generation ||
            activeSession?.id != sessionId ||
            revision != _metadataRevision) {
          return;
        }
        final current = updated.where((s) => s.id == sessionId).firstOrNull;
        if (current == null) return;
        final oldBinding = activeSession?.chatSessionId;
        if (oldBinding != null && oldBinding != current.chatSessionId) {
          sessions
            ..clear()
            ..addAll(updated);
          await _switchConversation(current);
          unawaited(_refreshConversations());
          return;
        }
        activeSession = current;
        if (current.chatSessionId == _resumeTargetChatId) {
          _resumeTargetChatId = null;
          resumeStatus = RemoteCliResumeStatus.none;
        }
        sessions
          ..clear()
          ..addAll(updated);
        await transcript?.bind(current.chatSessionId);
        if (refreshHistoryList || oldBinding != current.chatSessionId) {
          unawaited(_refreshConversations());
        }
      } while (_metadataDirty && generation == _generation);
    } catch (error) {
      if (!_disposed && generation == _generation) failure = error;
    } finally {
      if (!_disposed && generation == _generation) {
        _metadataRefreshing = false;
        _notify();
      }
    }
  }

  void _syncTranscript() {
    final history = transcript;
    if (_disposed || history == null) return;
    if (history.chatId == null) {
      _notify();
      return;
    }
    final order = <RemoteCliTurn>[];
    final dbCreatedAt = <RemoteCliTurn, DateTime>{};
    for (final input in history.orderedInputs) {
      final outputs =
          history.outputs.values.where((o) => o.inputId == input.id).toList()
            ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      for (final output in outputs) {
        final turn = _turnsByRemoteId.putIfAbsent(
          output.id,
          () => RemoteCliTurn(
            key: 'remote-${output.id}',
            prompt: input.text,
            remoteTurnId: output.id,
            status: switch (output.snapshot.status) {
              'running' => RemoteCliTurnStatus.running,
              'cancelled' => RemoteCliTurnStatus.cancelled,
              'failed' => RemoteCliTurnStatus.failed,
              _ => RemoteCliTurnStatus.complete,
            },
          ),
        );
        turn
          ..inputId = input.id
          ..prompt = input.text
          ..transcriptOutput = history.views[output.id];
        if (input.attachments.isNotEmpty) turn.attachments = input.attachments;
        final view = history.views[output.id];
        if (view != null && !view.running && !turn.childExecutionPending) {
          turn.status = switch (view.status) {
            'cancelled' => RemoteCliTurnStatus.cancelled,
            'failed' => RemoteCliTurnStatus.failed,
            _ => RemoteCliTurnStatus.complete,
          };
          turn.cancelPending = false;
          if (identical(_activeTurn, turn)) {
            _activeTurn = null;
            cancelQueued = false;
            commandStatus = switch (view.status) {
              'cancelled' => RemoteCliCommandStatus.cancelled,
              'failed' => RemoteCliCommandStatus.turnFailed,
              _ => RemoteCliCommandStatus.none,
            };
          }
        } else if (view?.running == true &&
            !turn.remoteEnded &&
            _activeTurn == null) {
          _activeTurn = turn;
        }
        if (!_historyTurnIds.contains(output.id) && !turns.contains(turn)) {
          turns.add(turn);
        }
        _historyTurnIds.add(output.id);
        order.add(turn);
        dbCreatedAt[turn] = input.createdAt;
      }
    }
    final merged = _mergeTranscriptTurns(order, dbCreatedAt);
    turns
      ..clear()
      ..addAll(merged);
    _notify();
  }

  List<RemoteCliTurn> _mergeTranscriptTurns(
    List<RemoteCliTurn> order,
    Map<RemoteCliTurn, DateTime> dbCreatedAt,
  ) {
    final orderSet = order.toSet();
    final previousIndex = <RemoteCliTurn, int>{
      for (var i = 0; i < turns.length; i++) turns[i]: i,
    };
    final remaining = turns.where((t) => !orderSet.contains(t)).toList();
    final nextOrderAnchor = <RemoteCliTurn, RemoteCliTurn?>{};
    for (final turn in remaining) {
      final start = previousIndex[turn];
      RemoteCliTurn? anchor;
      if (start != null) {
        for (var i = start + 1; i < turns.length; i++) {
          if (orderSet.contains(turns[i])) {
            anchor = turns[i];
            break;
          }
        }
      }
      nextOrderAnchor[turn] = anchor;
    }
    final merged = <RemoteCliTurn>[];
    final placed = <RemoteCliTurn>{};
    for (final item in order) {
      final itemIndex = previousIndex[item];
      final itemTime = dbCreatedAt[item];
      for (final candidate in remaining) {
        if (placed.contains(candidate)) continue;
        final anchor = nextOrderAnchor[candidate];
        if (identical(anchor, item)) {
          merged.add(candidate);
          placed.add(candidate);
          continue;
        }
        if (anchor == null) {
          final candidateIndex = previousIndex[candidate];
          final wasAfterItem =
              itemIndex != null &&
              candidateIndex != null &&
              itemIndex < candidateIndex;
          final candidateTime = candidate.serverCreatedAt;
          if (!wasAfterItem &&
              candidateTime != null &&
              itemTime != null &&
              candidateTime.isBefore(itemTime)) {
            merged.add(candidate);
            placed.add(candidate);
          }
        }
      }
      merged.add(item);
    }
    for (final candidate in remaining) {
      if (placed.add(candidate)) merged.add(candidate);
    }
    return merged;
  }

  Future<void> _listen(String sessionId, int generation) async {
    while (!_disposed && generation == _generation && !streamExpired) {
      final iterator = StreamIterator<RemoteCliEvent>(
        gateway.events(sessionId, after: lastEventId),
      );
      _eventIterator = iterator;
      try {
        while (await iterator.moveNext()) {
          if (_disposed || generation != _generation) return;
          final event = iterator.current;
          if (event.id <= lastEventId) continue;
          lastEventId = event.id;
          if (!_observeCliControl(event)) {
            _recordAnswer(event);
            _observe(event);
          }
          _retainEvent(event);
          final stage = event.payload['stage'];
          final isTerminal =
              event.kind == 'turn_end' ||
              (event.kind == 'progress' &&
                  (stage == 'parent_complete' || stage == 'parent_error'));
          if (transcript != null &&
              (isTerminal ||
                  (event.kind == 'progress' &&
                      (stage == 'accept' ||
                          stage == 'cli_command_result_v1')) ||
                  (activeSession?.chatSessionId == null &&
                      event.kind == 'answer_part'))) {
            if (activeSession?.chatSessionId != null &&
                transcript!.chatId == activeSession!.chatSessionId &&
                stage != 'cli_command_result_v1') {
              unawaited(transcript!.refresh());
            }
            unawaited(
              _refreshBinding(
                sessionId,
                generation,
                refreshHistoryList:
                    isTerminal ||
                    (event.kind == 'progress' && stage == 'accept'),
              ),
            );
          }
          reconnecting = false;
          failure = null;
          _notify();
        }
        if (_disposed || generation != _generation) return;
        reconnecting = true;
        _notify();
      } catch (error) {
        if (_disposed || generation != _generation) return;
        if (error is RemoteCliFailure && error.expired) {
          streamExpired = true;
          reconnecting = false;
          failure = error;
          _notify();
          return;
        }
        reconnecting = true;
        failure = error;
        _notify();
      } finally {
        if (identical(_eventIterator, iterator)) _eventIterator = null;
        await iterator.cancel();
      }
      await Future<void>.delayed(reconnectDelay);
    }
  }

  bool _observeCliControl(RemoteCliEvent event) {
    if (event.kind != 'progress') return false;
    if (_observeCancelAcknowledgement(event)) return true;
    final stage = event.payload['stage'];
    if (stage == 'cli_commands_v1') {
      commands = RemoteCliCommand.parseCatalog(
        event.payload['command_catalog'],
      );
      _catalogReceived = true;
      return true;
    }
    if (stage != 'cli_command_result_v1') return false;
    final id = event.payload['command_id'];
    final status = event.payload['status'];
    if (id is! int ||
        id <= 0 ||
        !const {'completed', 'failed', 'unsupported'}.contains(status)) {
      return true;
    }
    final turn = turns.where((turn) => turn.commandId == id).firstOrNull;
    if (turn != null) {
      _finishCliCommand(turn, event);
    }
    return true;
  }

  bool _observeCancelAcknowledgement(RemoteCliEvent event) {
    final id = event.payload['command_id'];
    final status = event.payload['status'];
    if (event.payload['stage'] != null ||
        _remoteTurnId(event) != null ||
        id is! int ||
        id <= 0 ||
        !const {
          'no_active_turn',
          'output_not_active',
          'cancel_failed',
          'cancel_requested',
          'cancel_pending',
          'cancelled',
        }.contains(status)) {
      return false;
    }
    // These are command acknowledgements, not new work. A late reply can only
    // affect the turn that owns that exact cancellation command.
    final turn = turns.where((turn) => turn.cancelCommandId == id).firstOrNull;
    if (turn == null ||
        !turn.active ||
        (!turn.cancelPending && !turn.cancelReplayTruncated)) {
      return true;
    }
    turn.cancelReplayTruncated = false;
    turn.events.add(event);
    _turnsByEventId[event.id] = turn;
    if (status == 'cancel_failed') {
      turn.cancelPending = false;
      if (identical(_activeTurn, turn)) {
        cancelQueued = false;
        commandStatus = RemoteCliCommandStatus.none;
      }
    } else if (status == 'no_active_turn' ||
        status == 'output_not_active' ||
        status == 'cancelled') {
      turn.cancelPending = false;
      turn.status = status == 'cancelled'
          ? RemoteCliTurnStatus.cancelled
          : RemoteCliTurnStatus.incomplete;
      if (identical(_activeTurn, turn)) {
        _activeTurn = null;
        cancelQueued = false;
        commandStatus = status == 'cancelled'
            ? RemoteCliCommandStatus.cancelled
            : RemoteCliCommandStatus.turnNotActive;
      }
    } else {
      turn.cancelPending = true;
      if (identical(_activeTurn, turn)) {
        cancelQueued = true;
        commandStatus = RemoteCliCommandStatus.cancelPending;
      }
    }
    return true;
  }

  void _finishCliCommand(RemoteCliTurn turn, RemoteCliEvent event) {
    if (!turn.active) return;
    turn.serverCreatedAt ??= event.createdAt;
    turn.firstEventId ??= event.id;
    turn.events.add(event);
    _turnsByEventId[event.id] = turn;
    final success = event.payload['status'] == 'completed';
    if (_resumeTargetChatId != null &&
        turn.prompt == '/resume $_resumeTargetChatId' &&
        !success) {
      resumeStatus = RemoteCliResumeStatus.failed;
      _resumeTargetChatId = null;
    }
    turn.status = success
        ? RemoteCliTurnStatus.complete
        : RemoteCliTurnStatus.failed;
    turn.cancelPending = false;
    if (identical(_activeTurn, turn)) {
      _activeTurn = null;
      cancelQueued = false;
      commandStatus = success
          ? RemoteCliCommandStatus.none
          : RemoteCliCommandStatus.turnFailed;
    }
  }

  void _observe(RemoteCliEvent event) {
    final suppliedTurnId = _remoteTurnId(event);
    final turn = _turnForEvent(event, suppliedTurnId);
    if (turn != null) {
      turn.serverCreatedAt ??= event.createdAt;
      turn.firstEventId ??= event.id;
      _turnsByEventId[event.id] = turn;
      turn.events.add(event);
    }
    switch (event.kind) {
      case 'command_expired':
        final commandId = event.payload['command_id'];
        if (commandId is num) {
          final expiredTurn = turns
              .where((item) => item.commandId == commandId.toInt())
              .firstOrNull;
          if (expiredTurn != null && expiredTurn.active) {
            expiredTurn.status = RemoteCliTurnStatus.failed;
            if (identical(_activeTurn, expiredTurn)) {
              _activeTurn = null;
              commandStatus = RemoteCliCommandStatus.commandExpired;
            }
          } else if (expiredTurn == null && sendingPrompt) {
            _expiredCommandIds.add(commandId.toInt());
          }
        }
        break;
      case 'turn_end':
        final target =
            turn ?? (_activeTurn != null && _activeTurn!.active ? _activeTurn : null);
        if (target == null) break;
        if (turn == null) {
          target.serverCreatedAt ??= event.createdAt;
          target.firstEventId ??= event.id;
          _turnsByEventId[event.id] = target;
          target.events.add(event);
        }
        target.remoteEnded = true;
        target.childExecutionPending = false;
        if (!target.active) break;
        final wasCurrentTurn = identical(_activeTurn, target);
        final status = event.payload['status'];
        target.status = switch (status) {
          'cancelled' => RemoteCliTurnStatus.cancelled,
          'error' || 'failed' => RemoteCliTurnStatus.failed,
          'incomplete' => RemoteCliTurnStatus.incomplete,
          _ => RemoteCliTurnStatus.complete,
        };
        if (target.status == RemoteCliTurnStatus.failed) {
          final msg = event.payload['message'];
          if (msg is String && msg.trim().isNotEmpty) {
            target.errorMessage ??= msg.trim();
          }
          final numVal =
              event.payload['error_number'] ?? event.payload['number'];
          if (numVal is int) {
            target.errorNumber ??= numVal;
          }
        }
        target.cancelPending = false;
        target.remoteEnded = true;
        target.childExecutionPending = false;
        if (wasCurrentTurn) {
          _activeTurn = null;
          cancelQueued = false;
          commandStatus = switch (status) {
            'cancelled' => RemoteCliCommandStatus.cancelled,
            'error' || 'failed' => RemoteCliCommandStatus.turnFailed,
            'incomplete' => RemoteCliCommandStatus.turnIncomplete,
            _ => RemoteCliCommandStatus.none,
          };
        }
        break;
      case 'approval_answer':
        final id = event.payload['approval_id'];
        if (id is String) answeredApprovals.add(id);
        break;
      case 'cancel':
        if (turn != null && turn.active && identical(_activeTurn, turn)) {
          turn.cancelPending = true;
          cancelQueued = true;
          commandStatus = RemoteCliCommandStatus.cancelPending;
        }
        break;
      case 'progress':
        if (turn != null &&
            !turn.remoteEnded &&
            event.payload['stage'] == 'child_running') {
          turn.childExecutionPending = true;
          turn.status = RemoteCliTurnStatus.running;
          _activeTurn = turn;
        }
        if (turn != null && event.payload['stage'] == 'child_complete') {
          turn.childExecutionPending = false;
          _syncTranscript();
        }
        if (event.payload['stage'] == 'parent_error') {
          if (turn != null) {
            final msg = event.payload['message'];
            if (msg is String && msg.trim().isNotEmpty) {
              turn.errorMessage = msg.trim();
            }
            final numVal =
                event.payload['error_number'] ?? event.payload['number'];
            if (numVal is int) {
              turn.errorNumber = numVal;
            }
            turn.remoteEnded = true;
            turn.childExecutionPending = false;
            turn.cancelPending = false;
            if (turn.active) {
              turn.status = RemoteCliTurnStatus.failed;
            }
            if (identical(_activeTurn, turn)) {
              _activeTurn = null;
              cancelQueued = false;
              commandStatus = RemoteCliCommandStatus.turnFailed;
            }
          }
          break;
        }
        if (turn != null && turn.active) {
          turn.status = RemoteCliTurnStatus.running;
          if (_activeTurn == null || identical(_activeTurn, turn)) {
            _activeTurn = turn;
          }
          if (identical(_activeTurn, turn)) {
            switch (event.payload['status']) {
              case 'cancel_requested':
              case 'cancel_pending':
                turn.cancelPending = true;
                cancelQueued = true;
                commandStatus = RemoteCliCommandStatus.cancelPending;
              case 'cancel_failed':
                turn.cancelPending = false;
                cancelQueued = false;
                if (commandStatus == RemoteCliCommandStatus.cancelPending) {
                  commandStatus = RemoteCliCommandStatus.none;
                }
            }
          }
        }
        break;
      case 'answer_part':
      case 'approval_request':
      case 'artifact':
        if (turn != null && turn.active) {
          turn.status = RemoteCliTurnStatus.running;
          if (_activeTurn == null || identical(_activeTurn, turn)) {
            _activeTurn = turn;
          }
        }
        break;
    }
  }

  void _recordAnswer(RemoteCliEvent event) {
    if (event.kind != 'answer_part') return;
    final turn =
        _turnsByEventId[event.id] ?? _turnForEvent(event, _remoteTurnId(event));
    if (turn == null) return;
    turn.serverCreatedAt ??= event.createdAt;
    turn.firstEventId ??= event.id;
    turn.appendAnswer(event.payload['text']);
  }

  void _clearTurns() {
    turns.clear();
    _turnsByRemoteId.clear();
    _turnsByEventId.clear();
    _expiredCommandIds.clear();
    _commandReplayTruncated = false;
    commands = const [];
    _legacyTurnSequence = 0;
    _activeTurn = null;
    _historyTurnIds.clear();
  }

  void _retainEvent(RemoteCliEvent event) {
    events.add(event);
    while (events.length > maxStoredEvents) {
      final removed = events.removeAt(0);
      final cancelling = _activeTurn;
      if (cancelling != null &&
          cancelling.cancelPending &&
          cancelling.cancelCommandId == null &&
          removed.kind == 'progress' &&
          removed.payload['command_id'] is int &&
          _remoteTurnId(removed) == null &&
          removed.payload['stage'] == null &&
          const {
            'no_active_turn',
            'output_not_active',
            'cancel_failed',
            'cancel_requested',
            'cancel_pending',
            'cancelled',
          }.contains(removed.payload['status'])) {
        cancelling.cancelReplayTruncated = true;
      }
      if (sendingPrompt &&
          _activeTurn?.commandId == null &&
          removed.kind == 'progress' &&
          removed.payload['stage'] == 'cli_command_result_v1') {
        _commandReplayTruncated = true;
      }
      final turn = _turnsByEventId.remove(removed.id);
      turn?.events.removeWhere((item) => item.id == removed.id);
    }
    _pruneTurns();
  }

  void _pruneTurns() {
    // Explicitly loaded canonical history is not an ephemeral control buffer.
    while (turns.where((turn) => turn.inputId == null).length >
        maxStoredEvents) {
      final index = turns.indexWhere(
        (turn) => turn.inputId == null && !identical(turn, _activeTurn),
      );
      if (index < 0) return;
      final removed = turns.removeAt(index);
      final remoteTurnId = removed.remoteTurnId;
      if (remoteTurnId != null &&
          identical(_turnsByRemoteId[remoteTurnId], removed)) {
        _turnsByRemoteId.remove(remoteTurnId);
      }
      final removedEventIds = _turnsByEventId.entries
          .where((entry) => identical(entry.value, removed))
          .map((entry) => entry.key)
          .toSet();
      _turnsByEventId.removeWhere((_, turn) => identical(turn, removed));
      events.removeWhere((event) => removedEventIds.contains(event.id));
      removed.events.clear();
    }
  }

  static String? _remoteTurnId(RemoteCliEvent event) {
    final id = event.payload['turn_id'];
    return id is String && id.isNotEmpty ? id : null;
  }

  RemoteCliTurn? _turnForEvent(RemoteCliEvent event, String? remoteTurnId) {
    if (event.kind == 'progress' &&
        event.payload['stage'] == 'accept' &&
        event.payload['status'] == 'started' &&
        remoteTurnId != null) {
      final commandId = event.payload['command_id'];
      final optimistic = commandId is int
          ? turns.where((t) => t.commandId == commandId).firstOrNull
          : null;
      if (optimistic != null) {
        final canonical = _turnsByRemoteId[remoteTurnId];
        if (canonical != null && !identical(canonical, optimistic)) {
          // Preserve the object owning in-flight prompt/cancel HTTP requests.
          optimistic
            ..remoteTurnId = remoteTurnId
            ..inputId = canonical.inputId
            ..transcriptOutput = canonical.transcriptOutput
            ..childExecutionPending =
                canonical.childExecutionPending ||
                optimistic.childExecutionPending
            ..remoteEnded = canonical.remoteEnded || optimistic.remoteEnded;
          final retained = optimistic.events.map((event) => event.id).toSet();
          optimistic.events.addAll(
            canonical.events.where((event) => !retained.contains(event.id)),
          );
          optimistic.events.sort((a, b) => a.id.compareTo(b.id));
          if (optimistic._answer.isEmpty &&
              canonical.transcriptOutput == null) {
            optimistic.appendAnswer(canonical.answer);
          }
          if (identical(_activeTurn, canonical)) _activeTurn = optimistic;
          _turnsByRemoteId[remoteTurnId] = optimistic;
          _turnsByEventId.updateAll(
            (_, value) => identical(value, canonical) ? optimistic : value,
          );
          final position = turns.indexOf(canonical);
          turns.remove(optimistic);
          turns.remove(canonical);
          turns.insert(position.clamp(0, turns.length), optimistic);
          _syncTranscript();
          return optimistic;
        }
        optimistic.remoteTurnId = remoteTurnId;
        _turnsByRemoteId[remoteTurnId] = optimistic;
        return optimistic;
      }
    }
    if (event.kind == 'command_expired' || event.kind == 'command') {
      final commandId = event.payload['command_id'];
      if (commandId is! num) return null;
      return turns
          .where((turn) => turn.commandId == commandId.toInt())
          .firstOrNull;
    }
    if (event.kind == 'progress' &&
        event.payload['status'] == 'command_received' &&
        remoteTurnId == null) {
      final commandId = event.payload['command_id'];
      if (commandId is! num) return null;
      final id = commandId.toInt();
      final existing = turns.where((turn) => turn.commandId == id).firstOrNull;
      if (existing != null) return existing;
      if (id <= 0) return null;
      final turn =
          RemoteCliTurn(
              key: 'cmd-$id',
              commandId: id,
              prompt: '',
              status: RemoteCliTurnStatus.running,
            )
            ..serverCreatedAt = event.createdAt
            ..firstEventId = event.id;
      turns.add(turn);
      _pruneTurns();
      return turn;
    }
    final lifecycleOnly =
        event.kind == 'turn_end' ||
        event.kind == 'approval_answer' ||
        event.kind == 'cancel' ||
        event.kind == 'artifact' ||
        (event.kind == 'progress' &&
            const {
              'cancel_requested',
              'cancel_pending',
              'cancel_failed',
              'cancelled',
            }.contains(event.payload['status']));
    if (remoteTurnId != null) {
      final known = _turnsByRemoteId[remoteTurnId];
      if (known != null) return known;
      if (event.kind == 'artifact') return null;
      final commandId = event.payload['command_id'];
      if (commandId is num) {
        final byCommand = turns
            .where((t) => t.commandId == commandId.toInt())
            .firstOrNull;
        if (byCommand != null) {
          byCommand.remoteTurnId ??= remoteTurnId;
          _turnsByRemoteId[remoteTurnId] = byCommand;
          return byCommand;
        }
      }
      final active = _activeTurn;
      if (active != null && active.active && active.remoteTurnId == null) {
        active.remoteTurnId = remoteTurnId;
        _turnsByRemoteId[remoteTurnId] = active;
        return active;
      }
      if (lifecycleOnly) return null;
      return _turnsByRemoteId.putIfAbsent(remoteTurnId, () {
        final turn = RemoteCliTurn(
          key: 'remote-$remoteTurnId',
          remoteTurnId: remoteTurnId,
          prompt: '',
        );
        turns.add(turn);
        _pruneTurns();
        return turn;
      });
    }
    if (lifecycleOnly) return _activeTurn;
    if (event.kind == 'progress' &&
        !event.payload.containsKey('event') &&
        !event.payload.containsKey('stage') &&
        !event.payload.containsKey('step') &&
        !event.payload.containsKey('notice') &&
        !event.payload.containsKey('message')) {
      return null;
    }
    final current = _activeTurn;
    if (current != null) return current;
    final turn = RemoteCliTurn(
      key: 'implicit-${++_legacyTurnSequence}',
      prompt: '',
    );
    turns.add(turn);
    _activeTurn = turn;
    _pruneTurns();
    return turn;
  }

  Future<bool> sendPrompt(String prompt) async {
    final session = activeSession;
    final generation = _generation;
    final text = prompt.trim();
    if (session == null ||
        text.isEmpty ||
        sendingPrompt ||
        promptAwaitingStart ||
        turnRunning) {
      return false;
    }
    final sentAttachments = List<RemoteCliAttachment>.of(attachments);
    final turn = RemoteCliTurn(
      key: 'local-${++_legacyTurnSequence}',
      prompt: text,
      attachments: sentAttachments,
      status: session.online
          ? RemoteCliTurnStatus.awaitingResponse
          : RemoteCliTurnStatus.queued,
    );
    turns.add(turn);
    _activeTurn = turn;
    _pruneTurns();
    sendingPrompt = true;
    failure = null;
    commandStatus = RemoteCliCommandStatus.none;
    _notify();
    try {
      final commandId = await gateway.sendPrompt(
        session.id,
        text,
        fileIds: [for (final file in sentAttachments) file.fileId],
      );
      if (!isCurrentSession(session.id, generation)) return false;
      turn.commandId = commandId;
      final acceptance = events
          .where(
            (event) =>
                event.kind == 'progress' &&
                event.payload['stage'] == 'accept' &&
                event.payload['status'] == 'started' &&
                commandId != null &&
                event.payload['command_id'] == commandId &&
                _remoteTurnId(event) != null,
          )
          .firstOrNull;
      if (acceptance != null) {
        _turnForEvent(acceptance, _remoteTurnId(acceptance));
      }
      // Reuse bounded durable replay history rather than a second short buffer.
      // A result can precede the HTTP response which supplies its command ID.
      final commandResult = events.reversed
          .where(
            (event) =>
                event.kind == 'progress' &&
                event.payload['stage'] == 'cli_command_result_v1' &&
                event.payload['command_id'] == commandId &&
                const {
                  'completed',
                  'failed',
                  'unsupported',
                }.contains(event.payload['status']),
          )
          .firstOrNull;
      if (commandResult != null) {
        _finishCliCommand(turn, commandResult);
      } else if (_commandReplayTruncated &&
          text.startsWith('/') &&
          turn.active) {
        // Lost history means unknown completion, not a fabricated failure or
        // indefinite awaiting state. The UI reports incomplete status.
        turn.status = RemoteCliTurnStatus.incomplete;
        if (identical(_activeTurn, turn)) _activeTurn = null;
        commandStatus = RemoteCliCommandStatus.turnIncomplete;
      }
      if (commandId != null && _expiredCommandIds.remove(commandId)) {
        turn.status = RemoteCliTurnStatus.failed;
        if (identical(_activeTurn, turn)) _activeTurn = null;
        commandStatus = RemoteCliCommandStatus.commandExpired;
      }
      attachments.removeWhere(sentAttachments.contains);
      if (turn.active &&
          commandStatus != RemoteCliCommandStatus.commandExpired) {
        commandStatus = session.online
            ? RemoteCliCommandStatus.promptSent
            : RemoteCliCommandStatus.promptQueuedOffline;
      }
      _expiredCommandIds.clear();
      return true;
    } catch (error) {
      if (!isCurrentSession(session.id, generation)) return false;
      if (turn.remoteTurnId != null || turn.transcriptOutput != null) {
        // Observable work does not prove which queue request was accepted when
        // its HTTP command ID was lost (another controller may also submit).
        // Keep the live turn, draft and attachments; never retry automatically.
        commandStatus = RemoteCliCommandStatus.promptStatusUnknown;
        failure = error;
        return false;
      }
      turn.status = RemoteCliTurnStatus.incomplete;
      if (identical(_activeTurn, turn)) _activeTurn = null;
      commandStatus = RemoteCliCommandStatus.promptStatusUnknown;
      failure = error;
      return false;
    } finally {
      if (isCurrentSession(session.id, generation)) {
        sendingPrompt = false;
        _commandReplayTruncated = false;
        _notify();
      }
    }
  }

  Future<void> attachFile({
    required String name,
    required List<int> bytes,
    required String contentType,
  }) async {
    final session = activeSession;
    if (session == null) return;
    final generation = _generation;
    failure = null;
    _notify();
    try {
      final id = await gateway.uploadFile(
        name: name,
        bytes: bytes,
        contentType: contentType,
      );
      if (_disposed || generation != _generation) return;
      attachments.add(RemoteCliAttachment(name: name, fileId: id));
    } catch (error) {
      if (_disposed || generation != _generation) return;
      failure = error;
    }
    _notify();
  }

  void removeAttachment(RemoteCliAttachment attachment) {
    attachments.remove(attachment);
    _notify();
  }

  Future<void> answerApproval(
    String approvalId, {
    required bool approved,
  }) async {
    final session = activeSession;
    if (session == null ||
        answeredApprovals.contains(approvalId) ||
        !answeringApprovals.add(approvalId)) {
      return;
    }
    final generation = _generation;
    failure = null;
    _notify();
    try {
      await gateway.answerApproval(session.id, approvalId, approved: approved);
      if (_disposed || generation != _generation) return;
      answeredApprovals.add(approvalId);
    } catch (error) {
      if (_disposed || generation != _generation) return;
      if (error is RemoteCliFailure && error.status == 409) {
        answeredApprovals.add(approvalId);
      } else {
        failure = error;
      }
    } finally {
      answeringApprovals.remove(approvalId);
      _notify();
    }
  }

  Future<void> cancel({String? turnId}) async {
    final session = activeSession;
    final turn = _activeTurn;
    if (session == null || turn == null || !turn.active || turn.cancelPending) {
      return;
    }
    final generation = _generation;
    final activeKey = turn.key;
    failure = null;
    turn.cancelPending = true;
    turn.cancelCommandId = null;
    turn.cancelReplayTruncated = false;
    cancelQueued = true;
    commandStatus = RemoteCliCommandStatus.cancelPending;
    _notify();
    try {
      final commandId = await gateway.cancel(
        session.id,
        turnId: turnId ?? turn.remoteTurnId,
      );
      if (!isCurrentSession(session.id, generation) ||
          _activeTurn?.key != activeKey) {
        return;
      }
      turn.cancelCommandId = commandId;
      // The event stream can deliver the acknowledgement before this HTTP
      // response. Reuse the existing bounded replay rather than another queue.
      final acknowledgement = events.reversed
          .where(
            (event) =>
                event.kind == 'progress' &&
                event.payload['command_id'] == commandId &&
                event.payload['stage'] == null &&
                _remoteTurnId(event) == null &&
                const {
                  'no_active_turn',
                  'output_not_active',
                  'cancel_failed',
                  'cancel_requested',
                  'cancel_pending',
                  'cancelled',
                }.contains(event.payload['status']),
          )
          .firstOrNull;
      if (acknowledgement != null) {
        _observeCancelAcknowledgement(acknowledgement);
      } else if (turn.cancelReplayTruncated) {
        // Lost cancellation history is uncertainty, not evidence that the work
        // completed. Keep the turn active and allow an explicit cancel retry.
        turn.cancelPending = false;
        cancelQueued = false;
        commandStatus = RemoteCliCommandStatus.cancelStatusUnknown;
      }
    } catch (error) {
      if (!isCurrentSession(session.id, generation) ||
          _activeTurn?.key != activeKey) {
        return;
      }
      turn.cancelPending = false;
      cancelQueued = false;
      failure = error;
    }
    _notify();
  }

  Future<DownloadedFileContent?> artifactImage(
    String fileId, {
    required String sessionId,
    required int epoch,
  }) async {
    if (!isCurrentSession(sessionId, epoch)) return null;
    final content = await gateway.fileContent(fileId);
    return isCurrentSession(sessionId, epoch) ? content : null;
  }

  Future<void> handleRemoteChatDeleted(String chatId) async {
    if (_disposed) return;
    conversations.removeWhere((item) => item.id == chatId);
    sessions.removeWhere((item) => item.chatSessionId == chatId);
    final matchesCurrent =
        activeSession?.chatSessionId == chatId ||
        browsedConversation?.id == chatId ||
        transcript?.chatId == chatId;
    if (matchesCurrent) {
      await closeSession();
    } else {
      _notify();
    }
  }

  Future<bool> deleteConversation(String chatId) async {
    final history = transcript?.gateway;
    if (_disposed || history == null) return false;
    final generation = _generation;
    await history.deleteConversation(chatId);
    if (_disposed || generation != _generation) return false;
    conversations.removeWhere((item) => item.id == chatId);
    sessions.removeWhere((item) => item.chatSessionId == chatId);
    final matchesCurrent =
        activeSession?.chatSessionId == chatId ||
        browsedConversation?.id == chatId ||
        transcript?.chatId == chatId;
    if (matchesCurrent) {
      await closeSession();
    } else {
      _notify();
    }
    return true;
  }

  Future<bool> deleteSession(String sessionId) async {
    if (_disposed) return false;
    final generation = _generation;
    await gateway.deleteSession(sessionId);
    if (_disposed || generation != _generation) return false;
    sessions.removeWhere((item) => item.id == sessionId);
    if (activeSession?.id == sessionId) {
      await closeSession();
    } else {
      _notify();
    }
    return true;
  }

  Future<void> closeSession({bool clearSessions = false}) async {
    if (_resumeCapability?.isCompleted == false) {
      _resumeCapability!.complete(false);
    }
    _resumeCapability = null;
    _generation++;
    _metadataRevision++;
    if (clearSessions) _sessionListGeneration++;
    final previous = _eventIterator;
    _eventIterator = null;
    activeSession = null;
    browsedConversation = null;
    resumeStatus = RemoteCliResumeStatus.none;
    _resumeTargetChatId = null;
    _catalogReceived = false;
    unawaited(transcript?.bind(null));
    if (clearSessions) sessions.clear();
    events.clear();
    _clearTurns();
    attachments.clear();
    answeringApprovals.clear();
    answeredApprovals.clear();
    lastEventId = 0;
    reconnecting = false;
    streamExpired = false;
    cancelQueued = false;
    failure = null;
    commandStatus = RemoteCliCommandStatus.none;
    loadingSessions = false;
    sendingPrompt = false;
    _notify();
    if (previous != null) {
      unawaited(previous.cancel().catchError((Object _) {}));
    }
  }

  @override
  void dispose() {
    if (_resumeCapability?.isCompleted == false) {
      _resumeCapability!.complete(false);
    }
    _resumeCapability = null;
    _disposed = true;
    transcript?.removeListener(_syncTranscript);
    transcript?.dispose();
    _generation++;
    _sessionListGeneration++;
    final iterator = _eventIterator;
    _eventIterator = null;
    if (iterator != null) {
      unawaited(iterator.cancel().catchError((Object _) {}));
    }
    sessions.clear();
    activeSession = null;
    events.clear();
    attachments.clear();
    answeringApprovals.clear();
    answeredApprovals.clear();
    _clearTurns();
    lastEventId = 0;
    loadingSessions = false;
    reconnecting = false;
    streamExpired = false;
    cancelQueued = false;
    failure = null;
    commandStatus = RemoteCliCommandStatus.none;
    super.dispose();
  }
}
