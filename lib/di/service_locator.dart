import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/feedback/feedback_bloc.dart';
import '../services/cloudinary_upload_service.dart';
import '../services/device_info_service.dart';
import '../services/feedback_csv_export_service.dart';
import '../services/feedback_database_service.dart';
import '../services/google_auth_service.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);

  getIt.registerLazySingleton<GoogleAuthService>(
    () => GoogleAuthService(firebaseAuth: getIt<FirebaseAuth>()),
  );
  getIt.registerLazySingleton<FeedbackDatabaseService>(
    FeedbackDatabaseService.new,
  );
  getIt.registerLazySingleton<CloudinaryUploadService>(
    CloudinaryUploadService.new,
  );
  getIt.registerLazySingleton<DeviceInfoService>(DeviceInfoService.new);
  getIt.registerLazySingleton<FeedbackCsvExportService>(
    FeedbackCsvExportService.new,
  );

  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(authService: getIt<GoogleAuthService>()),
  );
  getIt.registerFactory<FeedbackBloc>(
    () => FeedbackBloc(
      database: getIt<FeedbackDatabaseService>(),
      cloudinary: getIt<CloudinaryUploadService>(),
      deviceInfo: getIt<DeviceInfoService>(),
    ),
  );
}
