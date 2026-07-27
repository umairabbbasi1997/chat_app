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
        // When the user successfully authenticates or logs out, we clear the 
        // navigation stack (e.g., closing Register or Profile screens) to 
        // ensure the AuthGate's child (Login or UserList) is the root.
        if (state.status == AuthStatus.authenticated || state.status == AuthStatus.unauthenticated) {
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
