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

Keep Firebase configuration and credentials out of Git. The repository ignores
`google-services.json`, `GoogleService-Info.plist`, `lib/firebase_options.dart`,
service-account files, and local `.env` files. Generate or download your local
configuration with the Firebase and FlutterFire CLIs after signing in to your
Firebase account.

See the [Flutter documentation](https://docs.flutter.dev/) and
[Firebase CLI documentation](https://firebase.google.com/docs/cli) for setup
details.
