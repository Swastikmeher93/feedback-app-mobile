import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/auth/auth_bloc.dart';
import 'bloc/feedback/feedback_bloc.dart';
import 'constants/app_theme.dart';
import 'firebase_options.dart';
import 'services/cloudinary_upload_service.dart';
import 'services/feedback_database_service.dart';
import 'services/google_auth_service.dart';
import 'screen/signin_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthBloc(authService: GoogleAuthService.instance),
        ),
        BlocProvider(
          create: (_) => FeedbackBloc(
            database: FeedbackDatabaseService.instance,
            cloudinary: CloudinaryUploadService.instance,
          )..add(const FeedbackLoadRequested()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Feedback',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SignInScreen(),
    );
  }
}
