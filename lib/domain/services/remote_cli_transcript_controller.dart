import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/api.dart';
import '../models/output.dart';
import '../models/remote_cli.dart';
import '../models/remote_cli_history.dart';
import 'remote_cli_history_gateway.dart';

/// Saved text comes from chat history/output replay, never the control channel.
class RemoteCliTranscriptController extends ChangeNotifier {
  RemoteCliTranscriptController({
    required this.gateway,
    this.reconnectDelay = const Duration(seconds: 2),
  });
  final RemoteCliHistoryGateway gateway;
  final Duration reconnectDelay;
  String? chatId;
  RemoteCliConversation? conversation;
  final inputs = <String, RemoteCliHistoryInput>{};
  final outputs = <String, RemoteCliHistoryOutput>{};
  final views = <String, OutputView>{};
  final outputFailures = <String, Object>{};
  bool loading = false;
  bool loadingOlder = false;
  bool hasOlder = false;
  Object? failure;
  int _epoch = 0;
  bool _disposed = false;
  bool _refreshing = false;
  Completer<void>? _refreshDone;
  bool _dirty = false;
  String? _oldestInput;
  int _paginationRevision = 0;
  final _subscriptions = <String, StreamSubscription<ChatEvent>>{};
  final _retry = <String, Timer>{};

  List<RemoteCliHistoryInput> get orderedInputs =>
      inputs.values.toList()..sort((a, b) {
        final date = a.createdAt.compareTo(b.createdAt);
        return date != 0 ? date : a.id.compareTo(b.id);
      });

  bool _current(int epoch, String id) =>
      !_disposed && _epoch == epoch && chatId == id;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> bind(String? id) async {
    if (id == chatId) {
      if (id != null) await refresh();
      return;
    }
    if (id != null && !isRemoteChatId(id)) {
      throw const FormatException('Invalid Remote conversation binding.');
    }
    _epoch++;
    _paginationRevision++;
    for (final sub in _subscriptions.values) {
      unawaited(sub.cancel());
    }
    for (final timer in _retry.values) {
      timer.cancel();
    }
    _subscriptions.clear();
    _retry.clear();
    inputs.clear();
    outputs.clear();
    views.clear();
    outputFailures.clear();
    conversation = null;
    failure = null;
    loading = false;
    loadingOlder = false;
    hasOlder = false;
    _oldestInput = null;
    _refreshing = false;
    _refreshDone = null;
    _dirty = false;
    chatId = id;
    _notify();
    if (id != null) await refresh();
  }

  /// Coalesces bursts but reruns when an acceptance/completion arrives mid-GET.
  Future<void> refresh() async {
    final id = chatId;
    if (_disposed || id == null) return;
    if (_refreshing) {
      _dirty = true;
      await _refreshDone?.future;
      return;
    }
    final epoch = _epoch;
    final done = Completer<void>();
    _refreshDone = done;
    _refreshing = true;
    loading = inputs.isEmpty;
    _notify();
    try {
      do {
        _dirty = false;
        final page = await gateway.conversationPage(id);
        if (!_current(epoch, id)) return;
        _applyPage(page, older: false);
        failure = null;
      } while (_dirty && _current(epoch, id));
    } catch (error) {
      if (_current(epoch, id)) failure = error;
    } finally {
      if (_current(epoch, id)) {
        _refreshing = false;
        loading = false;
        _notify();
      }
      if (!done.isCompleted) done.complete();
    }
  }

  Future<void> loadOlder() async {
    final id = chatId, before = _oldestInput;
    if (_disposed ||
        id == null ||
        before == null ||
        !hasOlder ||
        loadingOlder) {
      return;
    }
    final epoch = _epoch;
    final paginationRevision = _paginationRevision;
    loadingOlder = true;
    _notify();
    try {
      final page = await gateway.conversationPage(id, before: before);
      if (!_current(epoch, id)) return;
      if (page.inputs.any((input) => input.id == before)) {
        throw const FormatException('History cursor did not advance.');
      }
      _applyPage(
        page,
        older: true,
        updateCursor: paginationRevision == _paginationRevision,
      );
      failure = null;
    } catch (error) {
      if (_current(epoch, id)) failure = error;
    } finally {
      if (_current(epoch, id)) {
        loadingOlder = false;
        _notify();
      }
    }
  }

  void _applyPage(
    RemoteCliHistoryPage page, {
    required bool older,
    bool updateCursor = true,
  }) {
    if (page.conversation.id != chatId) {
      throw const FormatException('History belongs to another conversation.');
    }
    conversation = page.conversation;
    final overlaps = page.inputs.any((input) => inputs.containsKey(input.id));
    final missingMiddle =
        !older && inputs.isNotEmpty && page.inputs.length >= 20 && !overlaps;
    for (final input in page.inputs) {
      inputs[input.id] = input;
    }
    final sorted = orderedInputs;
    if (missingMiddle) _paginationRevision++;
    if (updateCursor && (older || _oldestInput == null || missingMiddle)) {
      final pageOrder = page.inputs.toList()
        ..sort((a, b) {
          final date = a.createdAt.compareTo(b.createdAt);
          return date != 0 ? date : a.id.compareTo(b.id);
        });
      _oldestInput = pageOrder.firstOrNull?.id ?? sorted.firstOrNull?.id;
      hasOlder = page.inputs.length >= 20;
    }
    for (final output in page.outputs) {
      final existing = views[output.id];
      if (output.snapshot.running && existing != null && !existing.running) {
        continue; // A delayed page cannot downgrade a terminal output.
      }
      outputs[output.id] = output;
      if (output.snapshot.running) {
        // SQL has no cursor for its text. Rebuild running text from event 1.
        views.putIfAbsent(
          output.id,
          () => OutputView(outputId: output.id)..sessionId = chatId,
        );
        if (views[output.id]!.running) _follow(output.id);
      } else {
        // Replace terminal text, never concatenate it with replayed tokens.
        views[output.id] = output.snapshot;
        _retry.remove(output.id)?.cancel();
        final subscription = _subscriptions.remove(output.id);
        if (subscription != null) unawaited(subscription.cancel());
        outputFailures.remove(output.id);
      }
    }
    _notify();
  }

  void _follow(String outputId) {
    final id = chatId;
    final view = views[outputId];
    final priorFailure = outputFailures[outputId];
    if (_disposed ||
        id == null ||
        view == null ||
        !view.running ||
        _subscriptions.containsKey(outputId) ||
        _retry.containsKey(outputId) ||
        (priorFailure != null && _isTerminalStreamError(priorFailure))) {
      return;
    }
    final epoch = _epoch;
    var ended = false;
    var broken = false;
    late StreamSubscription<ChatEvent> subscription;
    void lost(Object error) {
      if (!_current(epoch, id) || views[outputId] != view || broken) return;
      broken = true;
      outputFailures[outputId] = error;
      _subscriptions.remove(outputId);
      unawaited(subscription.cancel());
      unawaited(refresh());
      final terminal =
          _isTerminalStreamError(error) ||
          !view.running ||
          outputs[outputId]?.snapshot.running == false;
      if (!terminal) {
        _retry[outputId] = Timer(reconnectDelay, () {
          _retry.remove(outputId);
          if (_current(epoch, id) &&
              views[outputId] == view &&
              view.running &&
              outputs[outputId]?.snapshot.running != false) {
            _follow(outputId);
          }
        });
      }
      _notify();
    }

    subscription = gateway
        .conversationEvents(id, outputId, after: view.lastEventId)
        .listen(
          (event) {
            if (!_current(epoch, id) || views[outputId] != view || broken) {
              return;
            }
            if (event.name == 'replay_boundary') {
              if (event.data['session_id'] != id ||
                  event.data['output_id'] != outputId ||
                  event.data['protocol_version'] != 1) {
                lost(const FormatException('Invalid output replay identity.'));
              }
              return;
            }
            if (event.id <= view.lastEventId) return;
            if (event.id != view.lastEventId + 1) {
              lost(
                const FormatException('Output event sequence is incomplete.'),
              );
              return;
            }
            outputFailures.remove(outputId);
            ended = view.apply(event) || ended;
            if (ended) unawaited(refresh());
            _notify();
          },
          onError: (Object error) => lost(error),
          onDone: () {
            if (!_current(epoch, id) || views[outputId] != view || broken) {
              return;
            }
            _subscriptions.remove(outputId);
            if (ended) {
              unawaited(refresh());
            } else {
              lost(
                const FormatException('Output stream ended before completion.'),
              );
            }
          },
        );
    _subscriptions[outputId] = subscription;
  }

  static bool _isTerminalStreamError(Object error) {
    if (error is ApiError) {
      return error.status == 404 ||
          error.status == 410 ||
          error.status == 401 ||
          error.status == 403;
    }
    if (error is RemoteCliFailure) {
      return error.status == 404 ||
          error.status == 410 ||
          error.status == 401 ||
          error.status == 403 ||
          error.expired;
    }
    return false;
  }

  @override
  void dispose() {
    _disposed = true;
    _epoch++;
    for (final sub in _subscriptions.values) {
      unawaited(sub.cancel());
    }
    for (final timer in _retry.values) {
      timer.cancel();
    }
    _subscriptions.clear();
    _retry.clear();
    super.dispose();
  }
}
