
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_vibe_hub/features/auth/data/auth_service.dart';

class AuthState extends Equatable {
  final bool isLoading;
  final String? errorMessage;

  const AuthState({this.isLoading = false, this.errorMessage});

  @override
  List<Object?> get props => [isLoading, errorMessage];
}

class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;

  AuthCubit(this._authService) : super(const AuthState());

  Future<void> signInEmail(String email, String password) async {
    await _runAuth(() => _authService.signInWithEmail(email, password));
  }

  Future<void> signUpEmail(String email, String password) async {
    await _runAuth(() => _authService.signUpWithEmail(email, password));
  }

  Future<void> signInGoogle() async {
    await _runAuth(_authService.signInWithGoogle);
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  Future<void> resendVerification() async {
    emit(const AuthState(isLoading: true));
    try {
      await _authService.resendVerificationEmail();
      emit(const AuthState(errorMessage: 'Verification email sent. Check inbox/spam.'));
    } catch (_) {
      emit(const AuthState(errorMessage: 'Could not send verification email.'));
    }
  }

  Future<bool> checkEmailVerified() async {
    emit(const AuthState(isLoading: true));
    try {
      final verified = await _authService.reloadAndCheckEmailVerified();
      emit(
        AuthState(
          errorMessage: verified ? null : 'Email still not verified.',
        ),
      );
      return verified;
    } catch (_) {
      emit(const AuthState(errorMessage: 'Could not refresh verification status.'));
      return false;
    }
  }



  Future<void> _runAuth(Future<UserCredential> Function() action) async {
    emit(const AuthState(isLoading: true));
    try {
      await action();
      emit(const AuthState());
    } on FirebaseAuthException catch (e) {
      emit(AuthState(errorMessage: e.message ?? 'Authentication failed.'));
    } catch (e, st) {
      debugPrint('Google/Auth error: $e');
      debugPrint('$st');
      emit(AuthState(errorMessage: e.toString()));
    }
  }
}