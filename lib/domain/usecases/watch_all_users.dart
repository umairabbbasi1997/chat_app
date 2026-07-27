import '../entities/app_user.dart';
import '../repositories/chat_repository.dart';

class WatchAllUsers {
  final ChatRepository repository;

  WatchAllUsers(this.repository);

  Stream<List<AppUser>> call(String currentUserId) {
    return repository.watchAllUsers(currentUserId);
  }
}
