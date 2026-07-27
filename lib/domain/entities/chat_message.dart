import 'package:equatable/equatable.dart';

class ChatMessage extends Equatable {
  final String id;
  final String senderId;
  final String receiverId;
  final String text;
  final DateTime timestamp;
  final bool wasEdited;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.timestamp,
    this.wasEdited = false,
  });

  ChatMessage copyWith({String? text, bool? wasEdited}) {
    return ChatMessage(
      id: id,
      senderId: senderId,
      receiverId: receiverId,
      text: text ?? this.text,
      timestamp: timestamp,
      wasEdited: wasEdited ?? this.wasEdited,
    );
  }

  @override
  List<Object?> get props => [id, senderId, receiverId, text, timestamp, wasEdited];
}
