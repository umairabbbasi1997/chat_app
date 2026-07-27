part of 'chat_bloc.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class SubscribeToMessages extends ChatEvent {
  const SubscribeToMessages();
}

class _MessagesUpdated extends ChatEvent {
  final List<ChatMessage> messages;

  const _MessagesUpdated(this.messages);

  @override
  List<Object?> get props => [messages];
}

class _MessagesFailed extends ChatEvent {
  final String message;

  const _MessagesFailed(this.message);

  @override
  List<Object?> get props => [message];
}

class SendMessageRequested extends ChatEvent {
  final String text;

  const SendMessageRequested(this.text);

  @override
  List<Object?> get props => [text];
}

class EditMessageRequested extends ChatEvent {
  final String messageId;
  final String newText;

  const EditMessageRequested({required this.messageId, required this.newText});

  @override
  List<Object?> get props => [messageId, newText];
}

class DeleteMessageRequested extends ChatEvent {
  final String messageId;

  const DeleteMessageRequested(this.messageId);

  @override
  List<Object?> get props => [messageId];
}
