import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/chat_message.dart';
import '../../../domain/usecases/edit_chat_message.dart';
import '../../../domain/usecases/remove_chat_message.dart';
import '../../../domain/usecases/send_chat_message.dart';
import '../../../domain/usecases/watch_messages.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final String currentUserId;
  final String otherUserId;
  final WatchMessages watchMessages;
  final SendChatMessage sendChatMessage;
  final EditChatMessage editChatMessage;
  final RemoveChatMessage removeChatMessage;

  StreamSubscription<List<ChatMessage>>? _messagesSubscription;

  ChatBloc({
    required this.currentUserId,
    required this.otherUserId,
    required this.watchMessages,
    required this.sendChatMessage,
    required this.editChatMessage,
    required this.removeChatMessage,
  }) : super(const ChatState()) {
    on<SubscribeToMessages>(_onSubscribeToMessages);
    on<_MessagesUpdated>(_onMessagesUpdated);
    on<_MessagesFailed>(_onMessagesFailed);
    on<SendMessageRequested>(_onSendMessageRequested);
    on<EditMessageRequested>(_onEditMessageRequested);
    on<DeleteMessageRequested>(_onDeleteMessageRequested);
  }

  Future<void> _onSubscribeToMessages(SubscribeToMessages event, Emitter<ChatState> emit) async {
    emit(state.copyWith(status: ChatStatus.loading));
    
    await _messagesSubscription?.cancel();
    _messagesSubscription = watchMessages(currentUserId, otherUserId).listen(
      (messages) => add(_MessagesUpdated(messages)),
      onError: (error) => add(_MessagesFailed('Could not load messages: ${error.toString()}')),
    );
  }

  void _onMessagesUpdated(_MessagesUpdated event, Emitter<ChatState> emit) {
    if (event.messages.isEmpty) {
      emit(state.copyWith(status: ChatStatus.empty, messages: const []));
    } else {
      emit(state.copyWith(status: ChatStatus.loaded, messages: event.messages));
    }
  }

  void _onMessagesFailed(_MessagesFailed event, Emitter<ChatState> emit) {
    emit(state.copyWith(status: ChatStatus.failure, errorMessage: event.message));
  }

  Future<void> _onSendMessageRequested(SendMessageRequested event, Emitter<ChatState> emit) async {
    final trimmedText = event.text.trim();
    if (trimmedText.isEmpty) return;
    final message = ChatMessage(
      id: '',
      senderId: currentUserId,
      receiverId: otherUserId,
      text: trimmedText,
      timestamp: DateTime.now(),
    );
    try {
      await sendChatMessage(message);
    } catch (_) {
      emit(state.copyWith(status: ChatStatus.failure, errorMessage: 'Message could not be sent. Please try again.'));
    }
  }

  Future<void> _onEditMessageRequested(EditMessageRequested event, Emitter<ChatState> emit) async {
    try {
      await editChatMessage(
        currentUserId: currentUserId,
        otherUserId: otherUserId,
        messageId: event.messageId,
        newText: event.newText.trim(),
      );
    } catch (_) {
      emit(state.copyWith(status: ChatStatus.failure, errorMessage: 'Message could not be updated.'));
    }
  }

  Future<void> _onDeleteMessageRequested(DeleteMessageRequested event, Emitter<ChatState> emit) async {
    try {
      await removeChatMessage(
        currentUserId: currentUserId,
        otherUserId: otherUserId,
        messageId: event.messageId,
      );
    } catch (_) {
      emit(state.copyWith(status: ChatStatus.failure, errorMessage: 'Message could not be deleted.'));
    }
  }

  @override
  Future<void> close() {
    _messagesSubscription?.cancel();
    return super.close();
  }
}
