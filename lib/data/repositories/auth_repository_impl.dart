import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../core/error/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({required this.remoteDataSource, required this.networkInfo});

  @override
  Stream<AppUser?> get authStateChanges => remoteDataSource.authStateChanges;

  @override
  Future<AppUser> signIn({required String email, required String password}) async {
    if (!await networkInfo.isConnected) {
      throw const NetworkFailure('No internet connection. Please check your network and try again.');
    }
    try {
      return await remoteDataSource.signIn(email: email, password: password);
    } on firebase_auth.FirebaseAuthException catch (error) {
      throw AuthFailure(_mapAuthError(error));
    } catch (_) {
      throw const UnknownFailure('Something went wrong while signing in.');
    }
  }

  @override
  Future<AppUser> signUp({required String name, required String email, required String password}) async {
    if (!await networkInfo.isConnected) {
      throw const NetworkFailure('No internet connection. Please check your network and try again.');
    }
    try {
      return await remoteDataSource.signUp(name: name, email: email, password: password);
    } on firebase_auth.FirebaseAuthException catch (error) {
      throw AuthFailure(_mapAuthError(error));
    } catch (_) {
      throw const UnknownFailure('Something went wrong while creating your account.');
    }
  }

  @override
  Future<void> signOut() {
    return remoteDataSource.signOut();
  }

  @override
  Future<AppUser?> getCurrentUser() {
    return remoteDataSource.getCurrentUser();
  }

  String _mapAuthError(firebase_auth.FirebaseAuthException error) {
    switch (error.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'profile-missing':
        return 'We could not find your profile. Please contact support.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }
}
