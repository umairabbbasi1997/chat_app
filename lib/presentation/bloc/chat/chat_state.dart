part of 'chat_bloc.dart';

enum ChatStatus { loading, loaded, empty, failure }

class ChatState extends Equatable {
  final ChatStatus status;
  final List<ChatMessage> messages;
  final String? errorMessage;

  const ChatState({
    this.status = ChatStatus.loading,
    this.messages = const [],
    this.errorMessage,
  });

  ChatState copyWith({ChatStatus? status, List<ChatMessage>? messages, String? errorMessage}) {
    return ChatState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, messages, errorMessage];
}
