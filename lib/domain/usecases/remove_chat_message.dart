import '../repositories/chat_repository.dart';

class RemoveChatMessage {
  final ChatRepository repository;

  RemoveChatMessage(this.repository);

  Future<void> call({
    required String currentUserId,
    required String otherUserId,
    required String messageId,
  }) {
    return repository.deleteMessage(currentUserId, otherUserId, messageId);
  }
}
