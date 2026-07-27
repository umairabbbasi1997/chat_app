import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/app_user.dart';
import '../../../domain/repositories/chat_repository.dart';
import '../../../domain/usecases/watch_all_users.dart';

part 'user_list_event.dart';
part 'user_list_state.dart';

class UserListBloc extends Bloc<UserListEvent, UserListState> {
  final WatchAllUsers watchAllUsers;
  final ChatRepository chatRepository;

  StreamSubscription<List<AppUser>>? _usersSubscription;

  UserListBloc({required this.watchAllUsers, required this.chatRepository}) : super(const UserListState()) {
    on<LoadUserList>(_onLoadUserList);
    on<RefreshUserList>(_onLoadUserList);
    on<_UserListUpdated>(_onUserListUpdated);
    on<_UserListFailed>(_onUserListFailed);
    on<DeleteChatRequested>(_onDeleteChatRequested);
  }

  Future<void> _onLoadUserList(UserListEvent event, Emitter<UserListState> emit) async {
    emit(state.copyWith(status: UserListStatus.loading));
    final currentUserId = event is LoadUserList ? event.currentUserId : (event as RefreshUserList).currentUserId;
    await _usersSubscription?.cancel();
    _usersSubscription = watchAllUsers(currentUserId).listen(
      (users) => add(_UserListUpdated(users)),
      onError: (error) => add(_UserListFailed('Could not load users: ${error.toString()}')),
    );
  }

  void _onUserListUpdated(_UserListUpdated event, Emitter<UserListState> emit) {
    if (event.users.isEmpty) {
      emit(state.copyWith(status: UserListStatus.empty, users: const []));
    } else {
      emit(state.copyWith(status: UserListStatus.loaded, users: event.users));
    }
  }

  void _onUserListFailed(_UserListFailed event, Emitter<UserListState> emit) {
    emit(state.copyWith(status: UserListStatus.failure, errorMessage: event.message));
  }

  Future<void> _onDeleteChatRequested(DeleteChatRequested event, Emitter<UserListState> emit) async {
    try {
      await chatRepository.deleteChat(event.currentUserId, event.otherUserId);
    } catch (e) {
      emit(state.copyWith(status: UserListStatus.failure, errorMessage: 'Failed to delete chat: ${e.toString()}'));
    }
  }

  @override
  Future<void> close() {
    _usersSubscription?.cancel();
    return super.close();
  }
}
