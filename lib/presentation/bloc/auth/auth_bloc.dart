import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/error/failures.dart';
import '../../../domain/entities/app_user.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../../domain/usecases/get_current_user.dart';
import '../../../domain/usecases/sign_in_with_email.dart';
import '../../../domain/usecases/sign_out.dart';
import '../../../domain/usecases/sign_up_with_email.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;
  final SignInWithEmail signInWithEmail;
  final SignUpWithEmail signUpWithEmail;
  final SignOut signOut;
  final GetCurrentUser getCurrentUser;

  StreamSubscription<AppUser?>? _authSubscription;
  
  /// Flag to prevent [AuthStatusChanged] from triggering UI transitions 
  /// during active sign-in/up processes (e.g., preventing home screen 
  /// flash before sign-out during registration).
  bool _isProcessInProgress = false;

  AuthBloc({
    required this.authRepository,
    required this.signInWithEmail,
    required this.signUpWithEmail,
    required this.signOut,
    required this.getCurrentUser,
  }) : super(const AuthState()) {
    on<AppStarted>(_onAppStarted);
    on<AuthStatusChanged>(_onAuthStatusChanged);
    on<SignInRequested>(_onSignInRequested);
    on<SignUpRequested>(_onSignUpRequested);
    on<SignOutRequested>(_onSignOutRequested);
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    await _authSubscription?.cancel();
    // Listen to the repository's auth stream to react to global login/logout events
    _authSubscription = authRepository.authStateChanges.listen((user) {
      // Only emit status changes if we aren't in the middle of a manual auth process
      if (!_isProcessInProgress) {
        add(AuthStatusChanged(user));
      }
    });
  }

  void _onAuthStatusChanged(AuthStatusChanged event, Emitter<AuthState> emit) {
    if (event.user != null) {
      emit(state.copyWith(status: AuthStatus.authenticated, user: event.user));
    } else {
      emit(state.copyWith(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> _onSignInRequested(SignInRequested event, Emitter<AuthState> emit) async {
    _isProcessInProgress = true;
    emit(state.copyWith(status: AuthStatus.authenticating, successMessage: null));
    try {
      final user = await signInWithEmail(email: event.email, password: event.password);
      _isProcessInProgress = false;
      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    } on Failure catch (failure) {
      _isProcessInProgress = false;
      emit(state.copyWith(status: AuthStatus.failure, errorMessage: failure.message));
    } catch (_) {
      _isProcessInProgress = false;
      emit(state.copyWith(status: AuthStatus.failure, errorMessage: 'Something went wrong. Please try again.'));
    }
  }

  Future<void> _onSignUpRequested(SignUpRequested event, Emitter<AuthState> emit) async {
    _isProcessInProgress = true;
    emit(state.copyWith(status: AuthStatus.authenticating, successMessage: null));
    try {
      await signUpWithEmail(name: event.name, email: event.email, password: event.password);
      
      // Firebase automatically signs in the user after creation. 
      // To enforce a "Login to Continue" flow, we immediately sign out.
      await signOut();

      _isProcessInProgress = false;
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
        successMessage: 'Account created successfully! Please sign in with your password.',
      ));
    } on Failure catch (failure) {
      _isProcessInProgress = false;
      emit(state.copyWith(status: AuthStatus.failure, errorMessage: failure.message));
    } catch (_) {
      _isProcessInProgress = false;
      emit(state.copyWith(status: AuthStatus.failure, errorMessage: 'Something went wrong. Please try again.'));
    }
  }

  Future<void> _onSignOutRequested(SignOutRequested event, Emitter<AuthState> emit) async {
    await signOut();
    emit(state.copyWith(status: AuthStatus.unauthenticated));
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
