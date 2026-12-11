# Feedback App Mobile

A Flutter app for collecting and tracking user feedback.

## Requirements

- Flutter SDK
- Firebase project for Firebase-backed features

## Run locally

```sh
flutter pub get
flutter run
```

## Firebase setup

Firebase client configuration and generated options are kept local and ignored
by Git. After cloning, sign in to Firebase and generate the Android and iOS
configuration before building:

```sh
firebase login
flutterfire configure --project=feedback-app-589d2 --platforms=android,ios
```

This generates `firebase.json`, `android/app/google-services.json`,
`ios/Runner/GoogleService-Info.plist`, and `lib/firebase_options.dart` locally.
Service-account files, private keys, and local `.env` files are also ignored;
never commit admin credentials.

See the [Flutter documentation](https://docs.flutter.dev/) and
[Firebase CLI documentation](https://firebase.google.com/docs/cli) for setup
details.
