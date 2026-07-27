part of 'user_list_bloc.dart';

abstract class UserListEvent extends Equatable {
  const UserListEvent();

  @override
  List<Object?> get props => [];
}

class LoadUserList extends UserListEvent {
  final String currentUserId;

  const LoadUserList(this.currentUserId);

  @override
  List<Object?> get props => [currentUserId];
}

class _UserListUpdated extends UserListEvent {
  final List<AppUser> users;

  const _UserListUpdated(this.users);

  @override
  List<Object?> get props => [users];
}

class _UserListFailed extends UserListEvent {
  final String message;

  const _UserListFailed(this.message);

  @override
  List<Object?> get props => [message];
}

class RefreshUserList extends UserListEvent {
  final String currentUserId;

  const RefreshUserList(this.currentUserId);

  @override
  List<Object?> get props => [currentUserId];
}

class DeleteChatRequested extends UserListEvent {
  final String currentUserId;
  final String otherUserId;

  const DeleteChatRequested({required this.currentUserId, required this.otherUserId});

  @override
  List<Object?> get props => [currentUserId, otherUserId];
}
