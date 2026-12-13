import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../services/google_auth_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

export 'auth_event.dart';
export 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this.authService}) : super(const AuthState()) {
    on<GoogleSignInRequested>(_onGoogleSignInRequested);
  }

  final GoogleAuthService authService;

  Future<void> _onGoogleSignInRequested(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state.status == AuthStatus.signingIn) return;
    if (kDebugMode) debugPrint('[Auth] Google sign-in requested.');
    emit(const AuthState(status: AuthStatus.signingIn));

    try {
      final credential = await authService.signIn();
      final user = credential.user;
      if (user == null) {
        if (kDebugMode) debugPrint('[Auth] Firebase returned no user.');
        emit(
          const AuthState(
            status: AuthStatus.failure,
            errorMessage: 'Google sign-in could not verify your account.',
          ),
        );
        return;
      }

      if (kDebugMode) debugPrint('[Auth] Sign-in flow completed.');
      emit(
        AuthState(
          status: AuthStatus.signedIn,
          fullName: user.displayName,
          email: user.email,
        ),
      );
    } on UnimplementedError catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint(
          '[Auth] Google Sign-In native plugin is not registered: $error',
        );
        debugPrintStack(stackTrace: stackTrace);
      }
      emit(
        const AuthState(
          status: AuthStatus.failure,
          errorMessage: 'Google Sign-In is not loaded in this app build. Stop the app completely, then rebuild and reinstall it.',
          debugMessage: 'UnimplementedError: native plugin not registered',
        ),
      );
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        if (kDebugMode) debugPrint('[Auth] Sign-in canceled by user.');
        emit(const AuthState(status: AuthStatus.cancelled));
      } else {
        if (kDebugMode) {
          debugPrint(
            '[Auth] Google Sign-In failed: ${error.code.name}; '
            '${error.description ?? 'No further details.'}',
          );
        }
        emit(
          AuthState(
            status: AuthStatus.failure,
            errorMessage: 'Google sign-in could not start. Check your app configuration and try again.',
            debugMessage: 'GoogleSignInException: ${error.code.name}',
          ),
        );
      }
    } on FirebaseAuthException catch (error) {
      if (kDebugMode) {
        debugPrint(
          '[Auth] Firebase Authentication failed: ${error.code}; '
          '${error.message ?? 'No further details.'}',
        );
      }
      emit(
        AuthState(
          status: AuthStatus.failure,
          errorMessage: _firebaseErrorMessage(error.code),
          debugMessage: 'FirebaseAuthException: ${error.code}',
        ),
      );
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('[Auth] Unexpected sign-in error: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
      emit(
        const AuthState(
          status: AuthStatus.failure,
          errorMessage: 'Could not sign in with Google. Please try again.',
          debugMessage: 'Unexpected sign-in error; check the debug terminal.',
        ),
      );
    }
  }

  String _firebaseErrorMessage(String code) => switch (code) {
    'network-request-failed' => 'Check your internet connection and try again.',
    'operation-not-allowed' =>
      'Google sign-in is not enabled for this Firebase project.',
    'account-exists-with-different-credential' =>
      'An account with this email already uses another sign-in method.',
    'invalid-credential' => 'Google could not verify this sign-in. Check that Google sign-in is enabled and your Firebase app configuration is current.',
    'missing-google-id-token' => 'Google did not return a sign-in token. Check the OAuth client configuration.',
    'user-disabled' =>
      'This account is disabled. Contact the app administrator.',
    _ => 'Could not sign in with Google. Please try again.',
  };
}
