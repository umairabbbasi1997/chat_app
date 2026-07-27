part of 'user_list_bloc.dart';

enum UserListStatus { initial, loading, loaded, empty, failure }

class UserListState extends Equatable {
  final UserListStatus status;
  final List<AppUser> users;
  final String? errorMessage;

  const UserListState({
    this.status = UserListStatus.initial,
    this.users = const [],
    this.errorMessage,
  });

  UserListState copyWith({UserListStatus? status, List<AppUser>? users, String? errorMessage}) {
    return UserListState(
      status: status ?? this.status,
      users: users ?? this.users,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, users, errorMessage];
}
