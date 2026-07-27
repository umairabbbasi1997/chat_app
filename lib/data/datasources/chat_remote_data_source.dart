import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user_model.dart';
import '../models/chat_message_model.dart';

abstract class ChatRemoteDataSource {
  Stream<List<AppUserModel>> watchAllUsers(String currentUserId);

  Stream<List<ChatMessageModel>> watchMessages(String currentUserId, String otherUserId);

  Stream<ChatMessageModel?> watchLastMessage(String currentUserId, String otherUserId);

  Future<void> sendMessage(ChatMessageModel message);

  Future<void> updateMessage(String currentUserId, String otherUserId, String messageId, String newText);

  Future<void> deleteMessage(String currentUserId, String otherUserId, String messageId);

  Future<void> deleteChat(String currentUserId, String otherUserId);
}

String buildChatId(String firstUserId, String secondUserId) {
  final ids = [firstUserId, secondUserId]..sort();
  return '${ids[0]}_${ids[1]}';
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore firestore;

  ChatRemoteDataSourceImpl({required this.firestore});

  @override
  Stream<List<AppUserModel>> watchAllUsers(String currentUserId) {
    return firestore.collection('users').orderBy('name').snapshots().map((snapshot) {
      return snapshot.docs
          .where((doc) => doc.id != currentUserId)
          .map((doc) => AppUserModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  @override
  Stream<List<ChatMessageModel>> watchMessages(String currentUserId, String otherUserId) {
    final chatId = buildChatId(currentUserId, otherUserId);
    return firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ChatMessageModel.fromMap(doc.data(), doc.id)).toList();
    });
  }

  @override
  Stream<ChatMessageModel?> watchLastMessage(String currentUserId, String otherUserId) {
    final chatId = buildChatId(currentUserId, otherUserId);
    return firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      final doc = snapshot.docs.first;
      return ChatMessageModel.fromMap(doc.data(), doc.id);
    });
  }

  @override
  Future<void> sendMessage(ChatMessageModel message) async {
    final chatId = buildChatId(message.senderId, message.receiverId);
    final chatRef = firestore.collection('chats').doc(chatId);
    await chatRef.set({
      'participants': [message.senderId, message.receiverId],
      'updatedAt': Timestamp.fromDate(message.timestamp),
    }, SetOptions(merge: true));
    await chatRef.collection('messages').add(message.toMap());
  }

  @override
  Future<void> updateMessage(String currentUserId, String otherUserId, String messageId, String newText) async {
    final chatId = buildChatId(currentUserId, otherUserId);
    await firestore.collection('chats').doc(chatId).collection('messages').doc(messageId).update({
      'text': newText,
      'wasEdited': true,
    });
  }

  @override
  Future<void> deleteMessage(String currentUserId, String otherUserId, String messageId) async {
    final chatId = buildChatId(currentUserId, otherUserId);
    await firestore.collection('chats').doc(chatId).collection('messages').doc(messageId).delete();
  }

  @override
  Future<void> deleteChat(String currentUserId, String otherUserId) async {
    final chatId = buildChatId(currentUserId, otherUserId);
    // Fetch all messages in the conversation to delete them in a batch
    final messages = await firestore.collection('chats').doc(chatId).collection('messages').get();

    final batch = firestore.batch();
    for (var doc in messages.docs) {
      batch.delete(doc.reference);
    }
    // Delete the parent chat document as well
    batch.delete(firestore.collection('chats').doc(chatId));
    await batch.commit();
  }
}
