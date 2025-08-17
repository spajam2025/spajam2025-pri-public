import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

const _undefined = Object();

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);

class AuthNotifier extends StateNotifier<AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  AuthNotifier() : super(const AuthState()) {
    _auth.authStateChanges().listen((User? user) {
      state = state.copyWith(user: user);
    });
  }

  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    state = state.copyWith(isLoading: true);
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false);
      debugPrint('Sign in error: $e');
      return false;
    }
  }

  Future<bool> createUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    state = state.copyWith(isLoading: true);
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false);
      debugPrint('Sign up error: $e');
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true);
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        state = state.copyWith(isLoading: false);
        return false;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      await _auth.signInWithCredential(
        GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        ),
      );
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false);
      debugPrint('Google sign in error: $e');
      return false;
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      state = state.copyWith(user: null, isLoading: false);
    } catch (e) {
      debugPrint('Sign out error: $e');
    }
  }
}

class AuthState {
  const AuthState({this.user, this.isLoading = false});

  final User? user;
  final bool isLoading;

  AuthState copyWith({Object? user = _undefined, bool? isLoading}) {
    return AuthState(
      user: user == _undefined ? this.user : user as User?,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  bool get isLoggedIn => user != null;
}
