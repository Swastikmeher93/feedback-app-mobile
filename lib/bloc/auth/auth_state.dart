enum AuthStatus { initial, signingIn, signedIn, cancelled, failure }

class AuthState {
  const AuthState({
    this.status = AuthStatus.initial,
    this.fullName,
    this.email,
    this.errorMessage,
    this.debugMessage,
  });

  final AuthStatus status;
  final String? fullName;
  final String? email;
  final String? errorMessage;
  final String? debugMessage;
}
