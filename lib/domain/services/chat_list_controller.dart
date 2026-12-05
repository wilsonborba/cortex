import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../dal/remote/cortex_api.dart';
import '../models/api.dart';

/// The chat list of the sidebar (issue #31). The order comes from the API:
/// pinned first, then recent; the UI never sorts.
class ChatListController extends ChangeNotifier {
  ChatListController({required this.api});
  final CortexApi api;
  List<Map<String, dynamic>> chats = const [];
  Set<String> running = const {};
  bool loading = false;
  ApiError? error;
  int _refreshSequence = 0;
  int _dataRevision = 0;

  Future<void> refresh() async {
    final sequence = ++_refreshSequence;
    final revision = _dataRevision;
    loading = true;
    notifyListeners();
    try {
      final loadedChats = await api.chats();
      final loadedRunning = {
        for (final c in await api.chats(running: true)) '${c['session_id']}',
      };
      if (sequence == _refreshSequence && revision == _dataRevision) {
        chats = loadedChats;
        running = loadedRunning;
        error = null;
      }
    } on ApiError catch (e) {
      if (sequence == _refreshSequence && revision == _dataRevision) {
        error = e;
      }
    } catch (_) {
      if (sequence == _refreshSequence && revision == _dataRevision) {
        error = const ApiError(0, null, '');
      }
    }
    if (sequence == _refreshSequence) {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> rename(String session, String title) async {
    applyChatMutation(await api.patchChat(session, {'title': title}));
  }

  Future<void> togglePin(Map<String, dynamic> chat) async {
    applyChatMutation(
      await api.patchChat('${chat['session_id']}', {
        'is_pinned': chat['is_pinned'] != true,
      }),
    );
    // Pinning changes the API-defined list order. Keep the successful PATCH
    // visible immediately, then restore the server's authoritative order.
    await refresh();
  }

  /// Apply an authoritative PATCH response while retaining client-only fields
  /// that are added by the chat page (for example memory_node_id).
  void applyChatMutation(Map<String, dynamic> changed) {
    final id = '${changed['session_id']}';
    if (id.isEmpty || id == 'null') return;
    _dataRevision++;
    final hasRow = chats.any((current) => '${current['session_id']}' == id);
    chats = [
      for (final current in chats)
        if ('${current['session_id']}' == id)
          {...current, ...changed}
        else
          current,
    ];
    error = null;
    notifyListeners();
    if (!hasRow) unawaited(refresh());
  }

  /// A confirmed DELETE is authoritative; do not retain the row while an
  /// unnecessary refetch races with the next sidebar build.
  void removeDeletedChat(String session) {
    _dataRevision++;
    chats = [
      for (final chat in chats)
        if ('${chat['session_id']}' != session) chat,
    ];
    running = {...running}..remove(session);
    error = null;
    notifyListeners();
  }

  /// On an error the chat stays in the list (31.4); the caller offers Retry.
  Future<ApiError?> delete(String session) async {
    try {
      await api.deleteChat(session);
      removeDeletedChat(session);
      return null;
    } on ApiError catch (e) {
      return e;
    } catch (_) {
      return const ApiError(0, null, '');
    }
  }
}
