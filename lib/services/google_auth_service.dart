import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Exchanges a Google account ID token for a Firebase Authentication session.
class GoogleAuthService {
  GoogleAuthService({required FirebaseAuth firebaseAuth})
    : _firebaseAuth = firebaseAuth;

  final FirebaseAuth _firebaseAuth;

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _isInitialized = false;

  Future<UserCredential> signIn() async {
    if (!_isInitialized) {
      if (kDebugMode) debugPrint('[Auth] Initializing Google Sign-In.');
      await _googleSignIn.initialize();
      _isInitialized = true;
    }

    if (!_googleSignIn.supportsAuthenticate()) {
      throw UnsupportedError('Google sign-in is unavailable on this platform.');
    }

    final account = await _googleSignIn.authenticate();
    if (kDebugMode) {
      debugPrint('[Auth] Google account authentication succeeded.');
    }
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      if (kDebugMode) debugPrint('[Auth] Google ID token was missing.');
      throw FirebaseAuthException(
        code: 'missing-google-id-token',
        message: 'Google did not return an ID token.',
      );
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    if (kDebugMode) debugPrint('[Auth] Firebase Authentication succeeded.');
    return userCredential;
  }
}
