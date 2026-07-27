import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/chat_message.dart';

class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    required super.senderId,
    required super.receiverId,
    required super.text,
    required super.timestamp,
    super.wasEdited,
  });

  factory ChatMessageModel.fromMap(Map<String, dynamic> map, String documentId) {
    final rawTimestamp = map['timestamp'];
    return ChatMessageModel(
      id: documentId,
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      text: map['text'] ?? '',
      timestamp: rawTimestamp is Timestamp ? rawTimestamp.toDate() : DateTime.now(),
      wasEdited: map['wasEdited'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'wasEdited': wasEdited,
    };
  }
}
