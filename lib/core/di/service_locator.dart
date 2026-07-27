import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/datasources/chat_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/usecases/edit_chat_message.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/remove_chat_message.dart';
import '../../domain/usecases/send_chat_message.dart';
import '../../domain/usecases/sign_in_with_email.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/sign_up_with_email.dart';
import '../../domain/usecases/watch_all_users.dart';
import '../../domain/usecases/watch_messages.dart';
import '../../presentation/bloc/auth/auth_bloc.dart';
import '../../presentation/bloc/chat/chat_bloc.dart';
import '../../presentation/bloc/theme/theme_cubit.dart';
import '../../presentation/bloc/user_list/user_list_bloc.dart';
import '../network/network_info.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  getIt.registerLazySingleton<Connectivity>(() => Connectivity());

  getIt.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(getIt()));

  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(firebaseAuth: getIt(), firestore: getIt()),
  );
  getIt.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(firestore: getIt()),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: getIt(), networkInfo: getIt()),
  );
  getIt.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(remoteDataSource: getIt(), networkInfo: getIt()),
  );

  getIt.registerLazySingleton(() => SignInWithEmail(getIt()));
  getIt.registerLazySingleton(() => SignUpWithEmail(getIt()));
  getIt.registerLazySingleton(() => SignOut(getIt()));
  getIt.registerLazySingleton(() => GetCurrentUser(getIt()));
  getIt.registerLazySingleton(() => WatchAllUsers(getIt()));
  getIt.registerLazySingleton(() => WatchMessages(getIt()));
  getIt.registerLazySingleton(() => SendChatMessage(getIt()));
  getIt.registerLazySingleton(() => EditChatMessage(getIt()));
  getIt.registerLazySingleton(() => RemoveChatMessage(getIt()));

  getIt.registerFactory(
    () => AuthBloc(
      authRepository: getIt(),
      signInWithEmail: getIt(),
      signUpWithEmail: getIt(),
      signOut: getIt(),
      getCurrentUser: getIt(),
    ),
  );
  getIt.registerFactory(
    () => UserListBloc(watchAllUsers: getIt(), chatRepository: getIt()),
  );
  getIt.registerFactoryParam<ChatBloc, String, String>(
    (currentUserId, otherUserId) => ChatBloc(
      currentUserId: currentUserId,
      otherUserId: otherUserId,
      watchMessages: getIt(),
      sendChatMessage: getIt(),
      editChatMessage: getIt(),
      removeChatMessage: getIt(),
    ),
  );
  getIt.registerLazySingleton(() => ThemeCubit(getIt()));
}
