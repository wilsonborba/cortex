import 'dart:convert';

/// One CLI session owned by the signed-in account.
class RemoteCliSession {
  const RemoteCliSession({
    required this.id,
    required this.deviceName,
    required this.platform,
    required this.lastSeen,
    required this.online,
    this.chatSessionId,
    this.workspacePath,
  });

  final String id;
  final String deviceName;
  final String platform;
  final DateTime lastSeen;
  final bool online;
  final String? chatSessionId;
  final String? workspacePath;

  factory RemoteCliSession.fromJson(Map<String, dynamic> json) =>
      RemoteCliSession(
        id: '${json['session_id'] ?? ''}',
        deviceName: '${json['device_name'] ?? ''}',
        platform: '${json['platform'] ?? ''}',
        lastSeen: DateTime.fromMillisecondsSinceEpoch(
          (json['last_seen_ms'] as num?)?.toInt() ?? 0,
        ),
        online: json['online'] == true,
        chatSessionId: json['chat_session_id'] as String?,
        workspacePath: json['workspace_path'] as String?,
      );
}

/// An event stored by cortex_api for the CLI command or controller stream.
class RemoteCliEvent {
  const RemoteCliEvent({
    required this.id,
    required this.kind,
    required this.payload,
    required this.createdAt,
  });

  final int id;
  final String kind;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  factory RemoteCliEvent.fromJson(Map<String, dynamic> json) => RemoteCliEvent(
    id: (json['id'] as num).toInt(),
    kind: '${json['kind'] ?? ''}',
    payload: ((json['payload'] as Map?) ?? const {}).cast(),
    createdAt: DateTime.fromMillisecondsSinceEpoch(
      (json['created_at_ms'] as num?)?.toInt() ?? 0,
    ),
  );
}

class RemoteCliFailure implements Exception {
  const RemoteCliFailure(this.status, this.message, {this.number});

  final int status;
  final int? number;
  final String message;

  bool get expired =>
      number == 1051 || status == 404 || status == 401 || status == 403;

  @override
  String toString() => message.isEmpty ? 'Remote CLI request failed' : message;
}

/// Capabilities advertised by the connected Cortex CLI, never guessed by UI.
class RemoteCliCommand {
  const RemoteCliCommand({
    required this.name,
    required this.description,
    required this.remoteSafe,
  });
  final String name;
  final String description;
  final bool remoteSafe;

  static List<RemoteCliCommand> parseCatalog(Object? value) {
    if (value is! Map ||
        value['version'] is! int ||
        value['version'] != 1 ||
        value.keys.any((key) => key != 'version' && key != 'commands')) {
      return const [];
    }
    final items = value['commands'];
    if (items is! List ||
        items.length > 16 ||
        utf8.encode(jsonEncode(value)).length > 8192) {
      return const [];
    }
    final names = <String>{};
    final commands = <RemoteCliCommand>[];
    for (final item in items) {
      if (item is! Map ||
          item.length != 3 ||
          item['name'] is! String ||
          item['description'] is! String ||
          item['remote_safe'] is! bool) {
        return const [];
      }
      final name = item['name'] as String;
      final description = item['description'] as String;
      if (RegExp(r'^/[a-z][a-z0-9_-]{0,31}$').stringMatch(name) != name ||
          !names.add(name) ||
          description.trim().isEmpty ||
          utf8.encode(description).length > 256 ||
          description.runes.any((c) => c < 32 || (c >= 127 && c <= 159))) {
        return const [];
      }
      commands.add(
        RemoteCliCommand(
          name: name,
          description: description,
          remoteSafe: item['remote_safe'] as bool,
        ),
      );
    }
    return List.unmodifiable(commands);
  }
}

/// Plain command output is distinct from the short progress label.
class RemoteCliCommandResult {
  const RemoteCliCommandResult(this.text);
  final String text;
  static RemoteCliCommandResult? parse(Object? value) {
    if (value is! Map ||
        value.length != 2 ||
        value['version'] is! int ||
        value['version'] != 1 ||
        value['text'] is! String) {
      return null;
    }
    final text = value['text'] as String;
    if (text.trim().isEmpty ||
        utf8.encode(text).length > 16384 ||
        text.runes.any(
          (c) => c != 9 && c != 10 && (c < 32 || (c >= 127 && c <= 159)),
        )) {
      return null;
    }
    return RemoteCliCommandResult(text);
  }
}
