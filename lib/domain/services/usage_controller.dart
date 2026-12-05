import 'package:flutter/foundation.dart';
import '../../dal/remote/cortex_api.dart';
import '../models/api.dart';
import '../models/telemetry.dart';

/// Values and row access come from the API. Pages keep the server order.
class UsageController extends ChangeNotifier {
  UsageController({required this.api});
  final CortexApi api;
  UsageView view = UsageView.usage;
  UsageData? usage;
  List<TimingAverage>? timing;
  List<GroupStats>? stats;
  List<CallEvent>? events;
  ApiError? error;
  bool loading = false, _eventsHaveNext = false, _disposed = false;
  int _request = 0;
  static const pageSize = 20;
  final List<String?> _eventCursors = <String?>[null];
  String? _pendingEventCursor;
  _EventPageAction? _pendingEventAction;

  int get eventPageNumber => _eventCursors.length;
  bool get canGoPrevious => _eventCursors.length > 1;
  bool get canGoNext => _eventsHaveNext;

  Future<void> load(UsageView next) async {
    if (next == UsageView.events) {
      _eventCursors
        ..clear()
        ..add(null);
      _eventsHaveNext = false;
      events = null;
      await _loadEventPage(null, _EventPageAction.first);
      return;
    }
    final request = ++_request;
    view = next;
    loading = true;
    error = null;
    notifyListeners();
    try {
      switch (next) {
        case UsageView.usage:
          final value = await api.usage();
          if (_disposed || request != _request) return;
          usage = value;
        case UsageView.timing:
          final value = await api.timing();
          if (_disposed || request != _request) return;
          timing = value;
        case UsageView.stats:
          final value = await api.stats();
          if (_disposed || request != _request) return;
          stats = value;
        case UsageView.events:
          return;
      }
    } on ApiError catch (e) {
      if (_disposed || request != _request) return;
      error = e;
    } catch (_) {
      if (_disposed || request != _request) return;
      error = const ApiError(0, null, '');
    }
    loading = false;
    notifyListeners();
  }

  Future<void> loadNextEventsPage() async {
    final rows = events;
    if (view != UsageView.events ||
        loading ||
        !canGoNext ||
        rows == null ||
        rows.isEmpty) {
      return;
    }
    await _loadEventPage(rows.last.cursor, _EventPageAction.next);
  }

  Future<void> loadPreviousEventsPage() async {
    if (view != UsageView.events || loading || !canGoPrevious) return;
    await _loadEventPage(
      _eventCursors[_eventCursors.length - 2],
      _EventPageAction.previous,
    );
  }

  Future<void> retryCurrent() async {
    if (view == UsageView.events && _pendingEventAction != null) {
      await _loadEventPage(_pendingEventCursor, _pendingEventAction!);
      return;
    }
    await load(view);
  }

  Future<void> _loadEventPage(String? before, _EventPageAction action) async {
    final request = ++_request;
    view = UsageView.events;
    loading = true;
    error = null;
    _pendingEventCursor = before;
    _pendingEventAction = action;
    notifyListeners();
    try {
      // Fetch one sentinel row so an exact final page does not offer a
      // misleading Next action. Only the bounded visible page is retained.
      final fetched = await api.callEvents(before: before, limit: pageSize + 1);
      if (_disposed || request != _request) return;
      _eventsHaveNext = fetched.length > pageSize;
      events = fetched.take(pageSize).toList(growable: false);
      switch (action) {
        case _EventPageAction.first:
          _eventCursors
            ..clear()
            ..add(null);
        case _EventPageAction.next:
          _eventCursors.add(before);
        case _EventPageAction.previous:
          if (_eventCursors.length > 1) _eventCursors.removeLast();
      }
      _pendingEventCursor = null;
      _pendingEventAction = null;
    } on ApiError catch (e) {
      if (_disposed || request != _request) return;
      error = e;
    } catch (_) {
      if (_disposed || request != _request) return;
      error = const ApiError(0, null, '');
    } finally {
      if (!_disposed && request == _request) {
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

enum _EventPageAction { first, next, previous }
