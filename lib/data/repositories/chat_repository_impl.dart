import '../../core/error/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';
import '../models/chat_message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  ChatRepositoryImpl({required this.remoteDataSource, required this.networkInfo});

  @override
  Stream<List<AppUser>> watchAllUsers(String currentUserId) {
    return remoteDataSource.watchAllUsers(currentUserId);
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String currentUserId, String otherUserId) {
    return remoteDataSource.watchMessages(currentUserId, otherUserId);
  }

  @override
  Stream<ChatMessage?> watchLastMessage(String currentUserId, String otherUserId) {
    return remoteDataSource.watchLastMessage(currentUserId, otherUserId);
  }

  @override
  Future<void> sendMessage(ChatMessage message) async {
    if (!await networkInfo.isConnected) {
      throw const NetworkFailure('No internet connection. Your message was not sent.');
    }
    final model = ChatMessageModel(
      id: message.id,
      senderId: message.senderId,
      receiverId: message.receiverId,
      text: message.text,
      timestamp: message.timestamp,
      wasEdited: message.wasEdited,
    );
    try {
      await remoteDataSource.sendMessage(model);
    } catch (_) {
      throw const ServerFailure('Failed to send message. Please try again.');
    }
  }

  @override
  Future<void> updateMessage(String currentUserId, String otherUserId, String messageId, String newText) async {
    if (!await networkInfo.isConnected) {
      throw const NetworkFailure('No internet connection. Please try again.');
    }
    try {
      await remoteDataSource.updateMessage(currentUserId, otherUserId, messageId, newText);
    } catch (_) {
      throw const ServerFailure('Failed to update message. Please try again.');
    }
  }

  @override
  Future<void> deleteMessage(String currentUserId, String otherUserId, String messageId) async {
    if (!await networkInfo.isConnected) {
      throw const NetworkFailure('No internet connection. Please try again.');
    }
    try {
      await remoteDataSource.deleteMessage(currentUserId, otherUserId, messageId);
    } catch (_) {
      throw const ServerFailure('Failed to delete message. Please try again.');
    }
  }

  @override
  Future<void> deleteChat(String currentUserId, String otherUserId) async {
    if (!await networkInfo.isConnected) {
      throw const NetworkFailure('No internet connection. Please try again.');
    }
    try {
      await remoteDataSource.deleteChat(currentUserId, otherUserId);
    } catch (_) {
      throw const ServerFailure('Failed to delete conversation. Please try again.');
    }
  }
}
