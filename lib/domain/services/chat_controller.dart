import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../dal/remote/cortex_api.dart';
import '../models/api.dart';
import '../models/output.dart';

class AttachedFile {
  AttachedFile(this.name, this.size, this.contentType, this.bytes);
  final String name;
  final int size;
  final String contentType;
  final List<int> bytes;
  String? fileId;
  int? errorNumber;
  String? errorMessage;
  bool uploading = false;

  /// The selected model cannot read images, so the image was not uploaded.
  bool needsVision = false;

  /// The upload did not answer within [CortexApi.uploadTimeout].
  bool timedOut = false;
  bool get isImage => contentType.toLowerCase().startsWith('image/');
}

class Exchange {
  Exchange({
    required this.text,
    this.inputId,
    this.createdAt,
    this.files = const [],
    required this.output,
  });
  final String text;
  final String? inputId;
  final DateTime? createdAt;
  final List<String> files;
  final OutputView output;
}

enum WebChoice { off, fast, medium, deep }

/// Input options of the composer (30.2). Defaults: web off, memory off, thinking off.
class InputOptions {
  WebChoice web = WebChoice.off;
  bool memory = false;
  String memoryScope = 'off';
  String effort = 'low';
  String? topic;
  bool thinking = false;
  String? personaId;
  Map<String, Object?> toBody() {
    final effectiveScope = memoryScope != 'off'
        ? memoryScope
        : (memory ? 'local' : 'off');
    return {
      'needs_web': web != WebChoice.off,
      if (web != WebChoice.off) 'web_mode': web.name,
      'use_memory': memory || effectiveScope != 'off',
      'memory_scope': effectiveScope,
      'effort': effort,
      if ((memory || effectiveScope != 'off') &&
          topic != null &&
          topic!.isNotEmpty)
        'memory_topic': topic,
      'thinking': thinking,
    };
  }
}

/// State of one chat screen (issue #30).
class ChatController extends ChangeNotifier {
  static const int maxAttachments = 10;
  ChatController({
    required this.api,
    this.sessionId,
    this.temporary = false,
    this.loadDefaults = false,
    this.reconnectDelay = const Duration(seconds: 2),
  });
  final CortexApi api;
  String? sessionId;
  final bool temporary;
  final bool loadDefaults;
  final Duration reconnectDelay;
  final exchanges = <Exchange>[];
  final files = <AttachedFile>[];
  final options = InputOptions();
  InputBudget budget = InputBudget.fallback;
  ChatModelCatalog? modelCatalog;
  bool modelCatalogFailed = false;
  String? selectedModelId;
  bool _modelSelectionRestored = false;
  Map<String, dynamic>? chat;
  List<Map<String, dynamic>> personas = const [];
  bool loading = false;
  bool reconnecting = false;
  bool hasOlder = false;
  bool loadingOlder = false;
  ApiError? loadError;

  /// Account defaults from `/me/settings` (cortex 1.4).
  Map<String, Object?> defaults = const {};

  /// This chat's overrides; a missing or null value inherits the default.
  final overrides = <String, Object?>{};

  /// The last override save failed; the composer shows a notice.
  bool settingsSaveFailed = false;
  bool _overridesSaved = false;
  static const settingKeys = [
    'effort',
    'memory_scope',
    'thinking',
    'needs_web',
    'web_mode',
  ];
  StreamSubscription<ChatEvent>? _sub;
  bool _disposed = false;
  int _chatMutationRevision = 0;

  OutputView? get running =>
      exchanges.where((e) => e.output.running).lastOrNull?.output;
  bool get isNew => sessionId == null;
  bool get hasUnreadyFiles => files.any(
    (file) =>
        file.uploading || file.fileId == null || file.fileId!.trim().isEmpty,
  );
  bool get atFileLimit => files.length >= maxAttachments;
  ChatModelProfile? get selectedModel => modelCatalog?.find(selectedModelId);
  bool get selectedModelUnavailable => selectedModel == null;
  int get selectedInputLimit => selectedModel?.maxInputTokens ?? 0;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }

  Future<void> open() async {
    loading = true;
    _notify();
    try {
      modelCatalog = await api.modelCatalog();
      modelCatalogFailed = false;
      budget = modelCatalog!.budget;
      if (!_modelSelectionRestored && isNew) {
        selectedModelId = modelCatalog!.defaultModelId;
        _modelSelectionRestored = true;
      }
    } catch (_) {
      modelCatalog = null;
      modelCatalogFailed = true;
    }
    if (isNew && !temporary) {
      try {
        personas = await api.botPersonas();
      } catch (_) {}
    }
    if (loadDefaults && !temporary) {
      try {
        defaults = await api.meSettings().timeout(const Duration(seconds: 5));
        _applyEffective();
      } catch (_) {}
    }
    if (sessionId != null) await _loadPage();
    loading = false;
    _notify();
    // Reconnect to a running output of this chat (10.4).
    final run = running;
    if (run != null && run.outputId != null && !temporary) {
      _follow(run, reconnect: true);
    }
  }

  Future<void> _loadPage({String? before}) async {
    final requestedSession = sessionId;
    final mutationRevision = _chatMutationRevision;
    try {
      final page = await api.page(sessionId!, before: before);
      if (requestedSession != sessionId) return;
      final loadedChat = (page['chat'] as Map?)?.cast<String, dynamic>();
      if (mutationRevision != _chatMutationRevision) {
        chat = {...?loadedChat, ...?chat};
      } else {
        chat = loadedChat;
      }
      if (!_modelSelectionRestored && before == null) {
        final persistedModel = chat?['model_id'];
        // Older saved chats predate model selection and use T0. Keep that
        // compatibility explicit; an unknown persisted ID remains unavailable.
        selectedModelId = persistedModel is String && persistedModel.isNotEmpty
            ? persistedModel
            : 'cortex-t0';
        _modelSelectionRestored = true;
      }
      if (before == null && chat != null) {
        overrides
          ..clear()
          ..addAll({
            for (final key in settingKeys)
              if (chat!['${key}_override'] != null)
                key: chat!['${key}_override'],
          });
        _overridesSaved = true;
        _applyEffective();
      }
      final rawAttachments =
          (page['input_attachments'] as Map?)?.cast<String, dynamic>() ??
          const <String, dynamic>{};
      final outputs = {
        for (final o in (page['outputs'] as List? ?? const []))
          o['input_id']: o,
      };
      final older = [
        for (final i in (page['inputs'] as List? ?? const []).reversed)
          Exchange(
            text: '${i['text']}',
            inputId: '${i['input_id']}',
            createdAt: DateTime.tryParse('${i['created_at']}')?.toLocal(),
            files: _filenamesForInput(rawAttachments['${i['input_id']}']),
            output: outputs[i['input_id']] == null
                ? OutputView(status: 'failed')
                : OutputView.fromHistory(
                    (outputs[i['input_id']] as Map).cast(),
                  ),
          ),
      ];
      hasOlder = older.length >= 20;
      if (before == null) exchanges.clear();
      exchanges.insertAll(0, older);
      loadError = null;
    } on ApiError catch (e) {
      loadError = e;
    } catch (_) {
      loadError = const ApiError(0, null, '');
    }
  }

  Future<void> loadOlder() async {
    if (!hasOlder || exchanges.isEmpty || loadingOlder) return;
    loadingOlder = true;
    try {
      await _loadPage(before: exchanges.first.inputId);
    } finally {
      loadingOlder = false;
      _notify();
    }
  }

  int estimate(String text) => budget.estimate(utf8.encode(text).length);
  bool overLimit(String text) =>
      selectedModel == null || estimate(text) > selectedInputLimit;

  void selectModel(String modelId) {
    if (modelCatalog?.find(modelId) == null) return;
    selectedModelId = modelId;
    _modelSelectionRestored = true;
    _notify();
  }

  static List<String> _filenamesForInput(Object? raw) {
    if (raw is! List) return const [];
    final out = <String>[];
    for (final item in raw) {
      if (item is String && item.trim().isNotEmpty) {
        out.add(item.trim());
      } else if (item is Map) {
        final name = item['filename'] ?? item['name'];
        if (name is String && name.trim().isNotEmpty) {
          out.add(name.trim());
        }
      }
    }
    return out;
  }

  /// The value in use: this chat's override, else the account default.
  Object? setting(String key) => overrides[key] ?? defaults[key];

  /// The composer shows the effective settings of this chat.
  void _applyEffective() =>
      _applySettingsMap({for (final key in settingKeys) key: setting(key)});

  bool get hasOverrides => overrides.values.any((value) => value != null);

  Future<void> setEffort(String effort) => _setSettings({'effort': effort});
  Future<void> setMemoryScope(String scope) =>
      _setSettings({'memory_scope': scope});
  Future<void> setThinking(bool thinking) =>
      _setSettings({'thinking': thinking});
  Future<void> setWeb(WebChoice web) => _setSettings(
    web == WebChoice.off
        ? {'needs_web': false}
        : {'needs_web': true, 'web_mode': web.name},
  );

  /// Clears every override of this chat, so it follows the account defaults.
  Future<void> useAccountDefaults() =>
      _setSettings({for (final key in settingKeys) key: null});

  /// A value equal to the account default is stored as "inherit" (null), so a
  /// later change of the default still reaches this chat.
  Future<void> _setSettings(Map<String, Object?> change) async {
    final stored = {
      for (final MapEntry(:key, :value) in change.entries)
        key: value != null && value == defaults[key] ? null : value,
    };
    overrides.addAll(stored);
    _applyEffective();
    settingsSaveFailed = false;
    _notify();
    if (temporary || sessionId == null) return;
    await _saveOverrides(stored);
  }

  Future<void> _saveOverrides(Map<String, Object?> change) async {
    final session = sessionId;
    if (session == null || change.isEmpty) return;
    try {
      await api.patchChatSettings(session, {
        for (final MapEntry(:key, :value) in change.entries)
          '${key}_override': value,
      });
      _overridesSaved = true;
    } catch (_) {
      settingsSaveFailed = true;
      _notify();
    }
  }

  /// A new chat keeps its changed settings once the server gives its id.
  void _sessionKnown() {
    if (_overridesSaved || temporary || sessionId == null) return;
    _overridesSaved = true;
    if (!hasOverrides) return;
    unawaited(
      _saveOverrides({
        for (final key in settingKeys)
          if (overrides[key] != null) key: overrides[key],
      }),
    );
  }

  void _applySettingsMap(Map<String, dynamic> map) {
    final effort = map['effort'];
    if (effort == 'low' || effort == 'medium' || effort == 'high') {
      options.effort = effort as String;
    }
    final scope = map['memory_scope'];
    if (scope == 'off' || scope == 'local' || scope == 'global') {
      options.memoryScope = scope as String;
      options.memory = scope != 'off';
    }
    if (map['thinking'] is bool) options.thinking = map['thinking'] as bool;
    if (map['needs_web'] == true) {
      final mode = map['web_mode'];
      options.web = switch (mode) {
        'medium' => WebChoice.medium,
        'deep' => WebChoice.deep,
        _ => WebChoice.fast,
      };
    } else if (map['needs_web'] == false) {
      options.web = WebChoice.off;
    }
  }

  /// Files go first through POST /files (or /files/batch), then file_ids in the input (30.3).
  Future<void> attach(AttachedFile file) async {
    if (_disposed || files.length >= maxAttachments) return;
    files.add(file);
    await _uploadFile(file);
  }

  /// Attaches up to [maxAttachments] files. Each file is uploaded on its own
  /// request, so each file shows its own result or its own error.
  Future<void> attachMany(List<AttachedFile> incoming) async {
    if (_disposed || incoming.isEmpty) return;
    final room = maxAttachments - files.length;
    if (room <= 0) return;
    final accepted = incoming.take(room).toList();
    files.addAll(accepted);
    _notify();
    await Future.wait([for (final file in accepted) _uploadFile(file)]);
  }

  Future<void> retryFailedUploads() async {
    final retryable = files
        .where(
          (file) =>
              !file.uploading &&
              (file.fileId == null || file.fileId!.trim().isEmpty),
        )
        .toList();
    for (final file in retryable) {
      await _uploadFile(file);
    }
  }

  Future<void> _uploadFile(AttachedFile file) async {
    if (_disposed ||
        !files.contains(file) ||
        file.uploading ||
        (file.fileId?.trim().isNotEmpty ?? false)) {
      return;
    }
    file
      ..fileId = null
      ..errorNumber = null
      ..errorMessage = null
      ..timedOut = false
      ..needsVision = file.isImage && selectedModel?.supportsVision != true;
    if (file.needsVision) {
      _notify();
      return;
    }
    file.uploading = true;
    _notify();
    try {
      final result = await api.upload(
        file.name,
        file.bytes,
        file.contentType,
        temporary: temporary,
      );
      if (_disposed || !files.contains(file)) return;
      file.fileId = result.fileId;
      file.errorNumber = result.noticeNumber;
    } on ApiError catch (e) {
      file.errorNumber = e.number;
      file.errorMessage = e.message;
    } on TimeoutException {
      file.timedOut = true;
    } catch (_) {
      file.errorMessage = '';
    }
    if (_disposed || !files.contains(file)) return;
    file.uploading = false;
    _notify();
  }

  void removeFile(AttachedFile file) {
    files.remove(file);
    _notify();
  }

  Future<void> send(String text) async {
    final profile = selectedModel;
    if (profile == null ||
        running != null ||
        overLimit(text) ||
        (text.trim().isEmpty && files.isEmpty) ||
        hasUnreadyFiles) {
      return;
    }
    final ids = [for (final f in files) f.fileId!];
    final names = [for (final f in files) f.name];
    final output = OutputView();
    exchanges.add(
      Exchange(
        text: text,
        createdAt: DateTime.now(),
        files: names,
        output: output,
      ),
    );
    final body = <String, Object?>{
      'text': text,
      'file_ids': ids,
      ...options.toBody(),
    };
    if (modelCatalog?.hasExplicitProfiles == true) {
      body['model_id'] = profile.id;
    }
    if (isNew) {
      body['app_id'] = CortexApi.appId;
      if (temporary) body['temporary'] = true;
      if (options.personaId != null && !temporary) {
        body['persona_id'] = options.personaId;
      }
    }
    files.clear();
    _notify();
    _listen(output, api.input(session: sessionId, body: body));
  }

  /// Continue the saved answer [source] with its recorded alternative
  /// (cortex#82, cortex_api#125). The server builds the prefix from saved
  /// data; the client sends only ids. The new answer repeats the source
  /// question. Temporary chats save no alternatives and cannot continue.
  Future<void> continueFrom(Exchange source, ContinueSource from) async {
    final profile = selectedModel;
    if (profile == null || running != null || temporary || sessionId == null) {
      return;
    }
    final output = OutputView()..continuedFrom = from;
    exchanges.add(
      Exchange(text: source.text, createdAt: DateTime.now(), output: output),
    );
    _notify();
    final body = <String, Object?>{
      'continue_from': {
        'output_id': from.outputId,
        'token_position': from.tokenPosition,
        'alternative_rank': from.rank,
      },
    };
    if (modelCatalog?.hasExplicitProfiles == true) {
      body['model_id'] = profile.id;
    }
    _listen(output, api.input(session: sessionId, body: body));
  }

  void _listen(OutputView output, Stream<ChatEvent> stream) {
    _sub?.cancel();
    var ended = false;
    _sub = stream.listen(
      (e) {
        if (e.name == 'done') {
          sessionId ??= e.data['session_id'] as String?;
          output.outputId ??= e.data['output_id'] as String?;
          _sessionKnown();
        }
        ended = output.apply(e) || ended;
        if (e.name == 'stage' &&
            e.data['stage'] == 'accept' &&
            e.data['status'] != 'started' &&
            e.data['status'] != 'failed') {
          _resolveIds(output);
        }
        _notify();
      },
      onError: (Object error) {
        if (error is ApiError) {
          output
            ..errorNumber = error.number
            ..errorMessage = error.message
            ..status = 'failed';
          ended = true;
          _notify();
        } else {
          _lost(output);
        }
      },
      onDone: () {
        if (!ended) _lost(output);
      },
    );
  }

  /// The stream sends the ids only in `done`; Stop and reconnect need them
  /// earlier, so they come from the aligned running list and chat page (10.4.4).
  Future<void> _resolveIds(OutputView output) async {
    if (output.outputId != null || temporary) return;
    try {
      if (sessionId == null) {
        final running = await api.chats(running: true);
        running.sort(
          (a, b) => '${b['updated_at']}'.compareTo('${a['updated_at']}'),
        );
        sessionId = running.firstOrNull?['session_id'] as String?;
        chat = running.firstOrNull;
        _sessionKnown();
      }
      if (sessionId == null) return;
      final page = await api.page(sessionId!, limit: 1);
      final out = (page['outputs'] as List? ?? const [])
          .where((o) => o['status'] == 'running')
          .lastOrNull;
      output.outputId ??= out?['output_id'] as String?;
      chat ??= (page['chat'] as Map?)?.cast();
      _notify();
    } catch (_) {}
  }

  /// A lost connection: the banner shows and the events replay with ?after (10.4).
  Future<void> _lost(OutputView output) async {
    // The ids may not be known yet when the connection drops early.
    if (!temporary && output.outputId == null) await _resolveIds(output);
    if (temporary || sessionId == null || output.outputId == null) {
      output.status = 'failed';
      _notify();
      return;
    }
    reconnecting = true;
    _notify();
    Future.delayed(reconnectDelay, () {
      if (!_disposed) _follow(output, reconnect: true);
    });
  }

  void _follow(OutputView output, {bool reconnect = false}) {
    reconnecting = reconnect;
    _notify();
    final stream = api.events(
      sessionId!,
      output.outputId!,
      after: output.lastEventId,
    );
    _listen(
      output,
      stream.map((e) {
        if (reconnecting) {
          reconnecting = false;
        }
        return e;
      }),
    );
  }

  /// Stop = PATCH {"status": "cancelled"} (30.7).
  Future<void> stop() async {
    final run = running;
    if (run?.outputId == null || sessionId == null) {
      return;
    }
    await api.cancel(sessionId!, run!.outputId!);
  }

  /// Stop thinking = PATCH {"thinking": false} (30.5.b).
  Future<void> stopThinking() async {
    final run = running;
    if (run?.outputId == null || sessionId == null) {
      return;
    }
    await api.stopThinking(sessionId!, run!.outputId!);
  }

  Future<Map<String, dynamic>> rename(String title) async {
    final changed = await api.patchChat(sessionId!, {'title': title});
    applyChatSummary(changed);
    return changed;
  }

  /// Merge the API's authoritative Chat fields without dropping page-only
  /// enrichment returned by GET /chats/{session_id}.
  void applyChatSummary(Map<String, dynamic> changed) {
    _chatMutationRevision++;
    chat = {...?chat, ...changed};
    _notify();
  }

  Future<void> togglePin() async {
    chat = await api.patchChat(sessionId!, {
      'is_pinned': !(chat?['is_pinned'] == true),
    });
    _notify();
  }

  Future<void> delete() => api.deleteChat(sessionId!);
}
