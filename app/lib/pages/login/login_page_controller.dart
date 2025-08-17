import 'package:app/notifiers/auth_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final loginPageControllerProvider =
    StateNotifierProvider<LoginPageNotifier, LoginPageState>((ref) {
      final authNotifier = ref.read(authNotifierProvider.notifier);
      return LoginPageNotifier(authNotifier);
    });

class LoginPageNotifier extends StateNotifier<LoginPageState> {
  LoginPageNotifier(this.authNotifier) : super(const LoginPageState());

  final AuthNotifier authNotifier;

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    if (!value.contains('@')) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  void toggleSignUpMode() {
    final isSignUp = !state.isSignUp;
    state = state.copyWith(isSignUp: isSignUp);
  }

  Future<bool> handleAuth(String email, String password) async {
    state = state.copyWith(isLoading: true);
    bool success = false;
    if (state.isSignUp) {
      success = await authNotifier.createUserWithEmailAndPassword(
        email,
        password,
      );
    } else {
      success = await authNotifier.signInWithEmailAndPassword(email, password);
    }
    state = state.copyWith(isLoading: false);
    return success;
  }

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true);
    final success = await authNotifier.signInWithGoogle();
    state = state.copyWith(isLoading: false);
    return success;
  }
}

class LoginPageState {
  const LoginPageState({this.isSignUp = false, this.isLoading = false});

  final bool isSignUp;
  final bool isLoading;

  LoginPageState copyWith({bool? isSignUp, bool? isLoading}) {
    return LoginPageState(
      isSignUp: isSignUp ?? this.isSignUp,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
