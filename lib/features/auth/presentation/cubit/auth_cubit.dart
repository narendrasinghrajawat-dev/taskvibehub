import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_vibe_hub/core/storage/secure_storage_service.dart';
import 'package:task_vibe_hub/core/telemetry/telemetry_service.dart';
import 'package:task_vibe_hub/features/auth/data/auth_service.dart';
import 'package:task_vibe_hub/features/notifications/data/fcm_service.dart';

class AuthState extends Equatable {
  final bool isLoading;
  final String? errorMessage;

  const AuthState({this.isLoading = false, this.errorMessage});

  @override
  List<Object?> get props => [isLoading, errorMessage];
}

class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;
  final SecureStorageService? _secureStorage;
  final TelemetryService? _telemetry;
  final FcmService? _fcmService;

  AuthCubit(
      this._authService, {
        SecureStorageService? secureStorage,
        TelemetryService? telemetry,
        FcmService? fcmService,
      })  : _secureStorage = secureStorage,
        _telemetry = telemetry,
        _fcmService = fcmService,
        super(const AuthState());

  Future<void> signInEmail(String email, String password) async {
    await _runAuth(
          () => _authService.signInWithEmail(email, password),
      method: 'email',
    );
  }

  Future<void> signUpEmail(String email, String password) async {
    await _runAuth(
          () => _authService.signUpWithEmail(email, password),
      method: 'email_signup',
    );
  }

  Future<void> signInGoogle() async {
    await _runAuth(
      _authService.signInWithGoogle,
      method: 'google',
    );
  }

  Future<void> signOut() async {
    emit(const AuthState(isLoading: true));
    try {
      await _fcmService?.removeCurrentDeviceToken();
      await _authService.signOut();
      await _secureStorage?.clearSessionCache();
      await _telemetry?.setUser(null);
      await _telemetry?.logEvent('logout', null);
      emit(const AuthState());
    } catch (e, st) {
      debugPrint('SignOut error: $e');
      debugPrint('$st');
      await _telemetry?.recordError(e, st, reason: 'auth_sign_out');
      emit(const AuthState(errorMessage: 'Could not sign out.'));
    }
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
      if (verified) {
        await _fcmService?.syncTokenToFirestore();
      }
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

  Future<void> _runAuth(
      Future<UserCredential> Function() action, {
        required String method,
      }) async {
    emit(const AuthState(isLoading: true));
    try {
      final credential = await action();
      final uid = credential.user?.uid;
      if (uid != null) {
        await _telemetry?.setUser(uid);
        await _telemetry?.logEvent('login_success', {'method': method});
        await _fcmService?.syncTokenToFirestore();
      }
      emit(const AuthState());
    } on FirebaseAuthException catch (e) {
      emit(AuthState(errorMessage: e.message ?? 'Authentication failed.'));
    } catch (e, st) {
      debugPrint('Google/Auth error: $e');
      debugPrint('$st');
      await _telemetry?.recordError(e, st, reason: 'auth_$method');
      emit(AuthState(errorMessage: e.toString()));
    }
  }
}