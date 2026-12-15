import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../di/service_locator.dart';
import '../model/user_profile.dart';
import 'home_screen.dart';
import 'signin_screen.dart';

/// Routes users based on Firebase's restored authentication session.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: getIt<FirebaseAuth>().authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        final user = snapshot.data;
        if (user == null) return const SignInScreen();

        return HomeScreen(
          userProfile: UserProfile(
            fullName: user.displayName ?? '',
            email: user.email ?? '',
            contactNumber: '',
            location: '',
          ),
        );
      },
    );
  }
}
