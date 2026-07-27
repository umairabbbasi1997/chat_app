import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/di/service_locator.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';

class UserTile extends StatelessWidget {
  final AppUser user;
  final String currentUserId;
  final VoidCallback onTap;

  const UserTile({
    super.key,
    required this.user,
    required this.currentUserId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: isDark ? AppColors.darkBubbleReceived : AppColors.lightBubbleReceived,
              child: Text(
                _initialsOf(user.name),
                style: TextStyle(
                  color: isDark ? AppColors.primaryDark : AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 3),
                  StreamBuilder<ChatMessage?>(
                    stream: getIt<ChatRepository>().watchLastMessage(currentUserId, user.uid),
                    builder: (context, snapshot) {
                      final lastMessage = snapshot.data;
                      if (lastMessage == null) {
                        return Text(
                          'Say hello',
                          style: theme.textTheme.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        );
                      }
                      return Text(
                        lastMessage.text,
                        style: theme.textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      );
                    },
                  ),
                ],
              ),
            ),
            StreamBuilder<ChatMessage?>(
              stream: getIt<ChatRepository>().watchLastMessage(currentUserId, user.uid),
              builder: (context, snapshot) {
                final lastMessage = snapshot.data;
                if (lastMessage == null) return const SizedBox.shrink();
                return Text(
                  DateFormat('h:mm a').format(lastMessage.timestamp),
                  style: theme.textTheme.bodySmall,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _initialsOf(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }
}
