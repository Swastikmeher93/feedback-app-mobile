sealed class AuthEvent {
  const AuthEvent();
}

final class GoogleSignInRequested extends AuthEvent {
  const GoogleSignInRequested();
}
