import '../models/api.dart';
import '../models/remote_cli_history.dart';

/// Canonical conversation reads; these methods never submit an agent turn.
abstract interface class RemoteCliHistoryGateway {
  Future<List<RemoteCliConversation>> conversations();
  Future<RemoteCliHistoryPage> conversationPage(
    String chatId, {
    String? before,
    int limit = 20,
  });
  Stream<ChatEvent> conversationEvents(
    String chatId,
    String outputId, {
    required int after,
  });
  Future<void> deleteConversation(String chatId);
}
