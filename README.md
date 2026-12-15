# Feedback App

A Flutter app for collecting bug reports and user feedback on Android and iOS. Users can describe an issue, attach images or a video, save the report locally, and export saved reports as a spreadsheet friendly CSV.

## Features

- Google sign-in through Firebase Authentication.
- A multi-step feedback form for contact details, issue title and description, and optional media.
- Local persistence with SQLite, including durable copies of selected attachments.
- Optional image and video uploads to Cloudinary. Reports remain saved locally if an upload fails.
- A home screen that lists saved reports, opens report details, and exports all saved reports to CSV.
- Local device authentication before CSV export.
- An animated first-use guide for submitting reports, adding media, and exporting CSV.

## Requirements

- Flutter SDK compatible with the Dart constraint in `pubspec.yaml`.
- Android Studio or Xcode for building and running on a device or emulator.
- Firebase project configured for the platforms you run, with Google sign-in enabled.
- Cloudinary account and unsigned upload preset if you want attachment uploads.

## Run locally

```sh
flutter pub get
flutter run
```

The app initializes Firebase using `firebase_options.dart`. Configure Firebase for each target platform before running. Google sign-in also needs the matching OAuth client configuration in Firebase and the native Android/iOS app setup.

Cloudinary settings are in `lib/constants/cloudinary_config.dart`. Set the Cloudinary cloud name and unsigned upload preset for your project. Without valid Cloudinary settings, feedback can still be stored locally, though attachment uploads will fail.

## Using the app

1. Sign in with Google.
2. The home screen shows saved feedback. Select a report to view its details.
3. Select **Submit feedback** to start a new report. Complete the details and issue steps, then optionally attach up to five images and/or videos in total.
4. On the home screen, select the download icon to save a CSV. The export asks for local device authentication and uses the system file save dialog.

The CSV contains one feedback report per row. Submitted time, name, email, contact number, location, issue, device, description, and media links are separate columns. Spreadsheet apps such as Excel and Google Sheets can open the file as a table.

## Architecture

The app uses a small feature-oriented structure with screens for presentation, BLoCs for application state, services for I/O, and models for data:

```text
lib/
  bloc/           Authentication and feedback BLoCs, events, and states
  constants/      Theme, colors, and Cloudinary configuration
  model/          Feedback, attachment, and user profile data models
  screen/         Sign-in, home, feedback flow, and detail screens
  services/       Firebase auth, SQLite, device info, Cloudinary, and CSV export
  widgets/        Shared cards, step indicators, and press animation
```

`main.dart` initializes Firebase, calls `configureDependencies()`, creates the app-wide `AuthBloc` and `FeedbackBloc` using `MultiBlocProvider`, and applies the app theme. `lib/di/service_locator.dart` registers long-lived services as lazy singletons and BLoCs as factories in `get_it`. BLoCs receive their service dependencies through constructors; screens resolve app services through the same locator. Screens obtain BLoCs from the widget tree with `context.read` and render state with `BlocBuilder` or `BlocConsumer`.

### BLoC state management

The app uses `flutter_bloc` and separates user actions from state:

- `AuthBloc` handles `GoogleSignInRequested`. Its `AuthStatus` reports sign-in progress or failure. `AuthGate` listens to Firebase's auth state stream to choose the sign-in screen or home screen, including when Firebase restores an existing session.
- `FeedbackBloc` handles `FeedbackLoadRequested` and `FeedbackSubmitRequested`. `FeedbackState` contains the feedback list, current status, submitted report, and any error or upload warning.
- The home screen uses `BlocBuilder` to render loading, error, empty, and populated feedback states. It can retry a failed load.
- The media collection screen uses `BlocConsumer`: it displays submission failures and moves to the thank-you screen after a successful save.

### Feedback submission and storage

The form passes a `FeedbackModel` to `FeedbackBloc`. The BLoC adds device information, then asks `FeedbackDatabaseService` to save the report and copy selected attachments into app storage. SQLite stores reports and attachment metadata in separate related tables. New reports are marked `pending`; the current app does not implement a background feedback sync worker.

After the local save, the BLoC attempts to upload attachments through `CloudinaryUploadService` and stores returned URLs in SQLite. Upload failures produce a warning while retaining the locally saved report and media. The home screen reloads reports from SQLite when the app starts.

### CSV export

`FeedbackCsvExportService` converts the loaded reports into RFC-style escaped CSV rows, adds a UTF-8 byte order mark for spreadsheet compatibility, and invokes the platform file save dialog. `HomeScreen` starts the export and shows the result to the user. Local authentication is required before saving.

## Main dependencies

- `flutter_bloc` for BLoC state management.
- `get_it` for dependency injection; SQLite stores feedback and the first-use guide preference.
- `firebase_core`, `firebase_auth`, and `google_sign_in` for Firebase and Google sign-in.
- `sqflite` and `path` for local database storage.
- `image_picker` for selecting images and videos.
- `http` and `flutter_compress` for Cloudinary uploads and media compression.
- `device_info_plus` for device details included in reports.
- `file_picker` and `local_auth` for CSV file saving and export authentication.

## Project notes

- Feedback data is stored in the app's local SQLite database. Reinstalling or clearing app data may remove locally stored reports.
- Cloudinary upload credentials should be configured as an unsigned preset suitable for client-side uploads. Do not put private API secrets in the app.
- The CSV exports data currently loaded from the local database; it does not fetch reports from a remote feedback service.
