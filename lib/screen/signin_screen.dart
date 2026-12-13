import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_bloc.dart';
import '../constants/app_colors.dart';
import 'user_details_screen.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  static const _ink = AppColors.textPrimary;
  static const _green = AppColors.primary;
  static const _paper = AppColors.background;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == AuthStatus.signedIn) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => UserDetailsScreen(
                initialFullName: state.fullName,
                initialEmail: state.email,
              ),
            ),
          );
        } else if (state.status == AuthStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  kDebugMode && state.debugMessage != null
                      ? '${state.errorMessage ?? 'Could not sign in with Google.'} (${state.debugMessage})'
                      : state.errorMessage ?? 'Could not sign in with Google.',
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );
        }
      },
      builder: (context, state) {
        final isSigningIn = state.status == AuthStatus.signingIn;
        return Scaffold(
          backgroundColor: _paper,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _BrandMark(),
                        SizedBox(height: constraints.maxHeight < 700 ? 42 : 72),
                        const _FeedbackIllustration(),
                        const SizedBox(height: 38),
                        const Text(
                          'Make your\nvoice count.',
                          style: TextStyle(
                            color: _ink,
                            fontSize: 42,
                            height: 1.08,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1.5,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Sign in to share feedback, track your ideas, and help us make things better.',
                          style: TextStyle(
                            color: AppColors.textSoft,
                            fontSize: 16,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: OutlinedButton(
                            onPressed: isSigningIn
                                ? null
                                : () => context.read<AuthBloc>().add(
                                    const GoogleSignInRequested(),
                                  ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.surface,
                              foregroundColor: _ink,
                              side: const BorderSide(color: AppColors.outline),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (isSigningIn)
                                  const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primary,
                                    ),
                                  )
                                else
                                  Image.network(
                                    'https://developers.google.cn/static/identity/images/g-logo.png',
                                    width: 20,
                                    height: 20,
                                    semanticLabel: 'Google',
                                  ),
                                const SizedBox(width: 12),
                                Text(
                                  isSigningIn
                                      ? 'Signing in…'
                                      : 'Continue with Google',
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Center(
                          child: Text(
                            'By continuing, you agree to our Terms of Service and Privacy Policy.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSubtle,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BrandMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: SignInScreen._green,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.forum_rounded,
            color: AppColors.surface,
            size: 22,
          ),
        ),
        const SizedBox(width: 11),
        const Text(
          'Feedback',
          style: TextStyle(
            color: SignInScreen._ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

class _FeedbackIllustration extends StatelessWidget {
  const _FeedbackIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 35,
            top: 32,
            child: _bubble(
              const Icon(
                Icons.lightbulb_outline_rounded,
                color: AppColors.secondary,
              ),
              AppColors.accentYellowLight,
            ),
          ),
          Positioned(
            right: 34,
            top: 40,
            child: _bubble(
              const Icon(Icons.favorite_rounded, color: AppColors.accentRed),
              AppColors.accentRedLight,
            ),
          ),
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              color: SignInScreen._green,
              borderRadius: BorderRadius.circular(36),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.primaryShadow,
                  blurRadius: 24,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.chat_bubble_rounded,
              color: AppColors.surface,
              size: 49,
            ),
          ),
          Positioned(
            left: 55,
            bottom: 25,
            child: _bubble(
              const Icon(Icons.check_rounded, color: SignInScreen._green),
              AppColors.primarySurface,
            ),
          ),
          Positioned(
            right: 57,
            bottom: 24,
            child: _bubble(
              const Icon(Icons.star_rounded, color: AppColors.accentYellow),
              AppColors.accentYellowLight,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _bubble(Widget icon, Color color) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(15),
    ),
    child: icon,
  );
}
