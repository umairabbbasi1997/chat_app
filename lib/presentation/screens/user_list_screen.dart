import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/di/service_locator.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/theme/theme_cubit.dart';
import '../bloc/user_list/user_list_bloc.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/user_tile.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';

class UserListScreen extends StatelessWidget {
  const UserListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = context.select((AuthBloc bloc) => bloc.state.user);

    return BlocProvider(
      create: (_) => getIt<UserListBloc>()..add(LoadUserList(currentUser!.uid)),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Chats'),
          actions: [
            IconButton(
              icon: BlocBuilder<ThemeCubit, ThemeMode>(
                builder: (context, mode) {
                  final isDark = mode == ThemeMode.dark;
                  return Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined);
                },
              ),
              onPressed: () => context.read<ThemeCubit>().toggleTheme(),
            ),
            IconButton(
              icon: const Icon(Icons.person_outline),
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
              },
            ),
          ],
        ),
        body: BlocBuilder<UserListBloc, UserListState>(
          builder: (context, state) {
            switch (state.status) {
              case UserListStatus.initial:
              case UserListStatus.loading:
                return const LoadingView(message: 'Loading contacts');
              case UserListStatus.failure:
                return ErrorView(
                  message: state.errorMessage ?? 'Something went wrong',
                  onRetry: () => context.read<UserListBloc>().add(RefreshUserList(currentUser!.uid)),
                );
              case UserListStatus.empty:
                return const EmptyView(
                  icon: Icons.people_outline,
                  title: 'No one else has joined yet',
                  subtitle: 'Once other people sign up, they will show up here',
                );
              case UserListStatus.loaded:
                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<UserListBloc>().add(RefreshUserList(currentUser!.uid));
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: state.users.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      indent: 78,
                      color: Theme.of(context).dividerColor.withOpacity(0.4),
                    ),
                    itemBuilder: (context, index) {
                      final user = state.users[index];
                      // Wrap in Dismissible to enable 'Swipe to Delete'
                      return Dismissible(
                        key: Key(user.uid),
                        direction: DismissDirection.endToStart, // Swipe Right to Left
                        confirmDismiss: (direction) async {
                          // Show a confirmation dialog before proceeding with deletion
                          return await showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Chat'),
                              content: Text('Are you sure you want to delete your conversation with ${user.name}?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(true),
                                  child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          );
                        },
                        onDismissed: (direction) {
                          // Dispatch the delete event after user confirms and swipes
                          context.read<UserListBloc>().add(DeleteChatRequested(
                                currentUserId: currentUser!.uid,
                                otherUserId: user.uid,
                              ));
                        },
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: UserTile(
                          user: user,
                          currentUserId: currentUser!.uid,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ChatScreen(currentUser: currentUser, otherUser: user),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                );
            }
          },
        ),
      ),
    );
  }
}
