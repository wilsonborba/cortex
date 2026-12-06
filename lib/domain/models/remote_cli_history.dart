import 'output.dart';

bool isRemoteChatId(Object? value) =>
    value is String &&
    RegExp(
      r'^[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$',
    ).hasMatch(value);

/// Saved CLI chats are independent of an expiring Remote execution session.
class RemoteCliConversation {
  const RemoteCliConversation({
    required this.id,
    required this.title,
    required this.updatedAt,
  });
  final String id;
  final String title;
  final DateTime updatedAt;

  factory RemoteCliConversation.fromJson(Map<String, dynamic> json) {
    if (!isRemoteChatId(json['session_id']) ||
        json['app_id'] != 'cortex' ||
        json['chat_origin'] != 'cli' ||
        json['title'] is! String) {
      throw const FormatException('Invalid CLI conversation history.');
    }
    final updated = DateTime.tryParse('${json['updated_at']}');
    if (updated == null) {
      throw const FormatException('Invalid CLI conversation timestamp.');
    }
    return RemoteCliConversation(
      id: json['session_id'] as String,
      title: json['title'] as String,
      updatedAt: updated,
    );
  }
}

class RemoteCliAttachment {
  const RemoteCliAttachment({required this.name, required this.fileId});
  final String name;
  final String fileId;
}

class RemoteCliHistoryInput {
  const RemoteCliHistoryInput({
    required this.id,
    required this.text,
    required this.createdAt,
    this.attachments = const [],
  });
  final String id;
  final String text;
  final List<RemoteCliAttachment> attachments;
  final DateTime createdAt;
}

class RemoteCliHistoryOutput {
  const RemoteCliHistoryOutput({
    required this.id,
    required this.inputId,
    required this.createdAt,
    required this.snapshot,
  });
  final String id;
  final String inputId;
  final DateTime createdAt;
  final OutputView snapshot;
}

class RemoteCliHistoryPage {
  const RemoteCliHistoryPage({
    required this.conversation,
    required this.inputs,
    required this.outputs,
  });
  final RemoteCliConversation conversation;
  final List<RemoteCliHistoryInput> inputs;
  final List<RemoteCliHistoryOutput> outputs;

  factory RemoteCliHistoryPage.fromJson(Map<String, dynamic> json) {
    final rawChat = json['chat'];
    if (rawChat is! Map<String, dynamic> ||
        json['inputs'] is! List ||
        json['outputs'] is! List) {
      throw const FormatException('Invalid CLI history page.');
    }
    final chat = RemoteCliConversation.fromJson(rawChat);
    final inputs = <RemoteCliHistoryInput>[];
    final ids = <String>{};
    for (final row in json['inputs'] as List) {
      if (row is! Map<String, dynamic> ||
          !isRemoteChatId(row['input_id']) ||
          row['session_id'] != chat.id ||
          row['text'] is! String ||
          !ids.add(row['input_id'] as String)) {
        throw const FormatException('Invalid CLI history input.');
      }
      final created = DateTime.tryParse('${row['created_at']}');
      if (created == null) {
        throw const FormatException('Invalid input timestamp.');
      }
      inputs.add(
        RemoteCliHistoryInput(
          id: row['input_id'] as String,
          text: row['text'] as String,
          attachments: [
            for (final file
                in (json['input_attachments'] as Map?)?[row['input_id']]
                        as List? ??
                    const [])
              if (file is Map && file['file_id'] is String)
                RemoteCliAttachment(
                  name: file['name'] as String? ?? '',
                  fileId: file['file_id'] as String,
                ),
          ],
          createdAt: created,
        ),
      );
    }
    final outputs = <RemoteCliHistoryOutput>[];
    final outputIds = <String>{};
    for (final row in json['outputs'] as List) {
      if (row is! Map<String, dynamic> ||
          !isRemoteChatId(row['output_id']) ||
          row['session_id'] != chat.id ||
          !ids.contains(row['input_id']) ||
          row['text'] is! String ||
          !const {
            'running',
            'done',
            'failed',
            'cancelled',
          }.contains(row['status']) ||
          !outputIds.add(row['output_id'] as String)) {
        throw const FormatException('Invalid CLI history output.');
      }
      final created = DateTime.tryParse('${row['created_at']}');
      if (created == null) {
        throw const FormatException('Invalid output timestamp.');
      }
      outputs.add(
        RemoteCliHistoryOutput(
          id: row['output_id'] as String,
          inputId: row['input_id'] as String,
          createdAt: created,
          snapshot: OutputView.fromHistory(row),
        ),
      );
    }
    return RemoteCliHistoryPage(
      conversation: chat,
      inputs: inputs,
      outputs: outputs,
    );
  }
}
