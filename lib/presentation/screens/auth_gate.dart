import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth/auth_bloc.dart';
import 'login_screen.dart';
import 'splash_screen.dart';
import 'user_list_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated || state.status == AuthStatus.unauthenticated) {
          // Clear navigation stack when auth status changes
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          switch (state.status) {
            case AuthStatus.unknown:
            case AuthStatus.authenticating:
              return const SplashScreen();
            case AuthStatus.authenticated:
              return const UserListScreen();
            case AuthStatus.unauthenticated:
            case AuthStatus.failure:
              return const LoginScreen();
          }
        },
      ),
    );
  }
}
