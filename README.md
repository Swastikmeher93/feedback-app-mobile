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

The Firebase client configuration for Android and iOS is included so the app
can initialize from a checkout. These client values identify the Firebase app;
they are not admin credentials. Keep service-account files, private keys, and
local `.env` files out of Git. The `.gitignore` covers those credentials.

The app uses `lib/firebase_options.dart`, generated with the FlutterFire CLI.
Regenerate the options after changing Firebase projects with:

```sh
flutterfire configure --project=feedback-app-589d2 --platforms=android,ios
```

See the [Flutter documentation](https://docs.flutter.dev/) and
[Firebase CLI documentation](https://firebase.google.com/docs/cli) for setup
details.
