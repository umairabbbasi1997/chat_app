import '../repositories/chat_repository.dart';

class EditChatMessage {
  final ChatRepository repository;

  EditChatMessage(this.repository);

  Future<void> call({
    required String currentUserId,
    required String otherUserId,
    required String messageId,
    required String newText,
  }) {
    return repository.updateMessage(currentUserId, otherUserId, messageId, newText);
  }
}
