import '../entities/app_user.dart';
import '../entities/chat_message.dart';

abstract class ChatRepository {
  Stream<List<AppUser>> watchAllUsers(String currentUserId);

  Stream<List<ChatMessage>> watchMessages(String currentUserId, String otherUserId);

  Stream<ChatMessage?> watchLastMessage(String currentUserId, String otherUserId);

  Future<void> sendMessage(ChatMessage message);

  Future<void> updateMessage(String currentUserId, String otherUserId, String messageId, String newText);

  Future<void> deleteMessage(String currentUserId, String otherUserId, String messageId);

  Future<void> deleteChat(String currentUserId, String otherUserId);
}
