import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../model/feedback_model.dart';
import '../model/user_profile.dart';
import 'home_screen.dart';

class ThankYouScreen extends StatefulWidget {
  const ThankYouScreen({
    super.key,
    required this.feedback,
    required this.userProfile,
    this.uploadWarningMessage,
  });

  final FeedbackModel feedback;
  final UserProfile userProfile;
  final String? uploadWarningMessage;

  @override
  State<ThankYouScreen> createState() => _ThankYouScreenState();
}

class _ThankYouScreenState extends State<ThankYouScreen> {
  Timer? _redirectTimer;

  @override
  void initState() {
    super.initState();
    _redirectTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => HomeScreen(userProfile: widget.userProfile),
        ),
        (route) => false,
      );
    });
  }

  @override
  void dispose() {
    _redirectTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firstName = widget.userProfile.fullName.trim().split(' ').first;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const _SuccessIllustration(),
                    const SizedBox(height: 30),
                    Text(
                      firstName.isEmpty
                          ? 'Thank you!'
                          : 'Thank you, $firstName!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 30,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.uploadWarningMessage ?? 'Your report has been saved. Thanks for helping us make things better.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: widget.uploadWarningMessage == null
                            ? AppColors.textSecondary
                            : AppColors.accentRed,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _SubmittedReportCard(feedback: widget.feedback),
                    const SizedBox(height: 22),
                    const _RedirectMessage(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RedirectMessage extends StatelessWidget {
  const _RedirectMessage();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.primary,
        ),
      ),
      const SizedBox(width: 10),
      Text(
        'Starting a new feedback entry…',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
      ),
    ],
  );
}

class _SuccessIllustration extends StatelessWidget {
  const _SuccessIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 170,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 150,
            height: 150,
            decoration: const BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
          ),
          Positioned(
            left: 14,
            top: 27,
            child: _sparkle(Icons.auto_awesome_rounded, AppColors.secondary),
          ),
          Positioned(
            right: 12,
            top: 43,
            child: _sparkle(Icons.star_rounded, AppColors.accentYellow),
          ),
          Container(
            width: 94,
            height: 94,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(32),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.primaryShadow,
                  blurRadius: 24,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.surface,
              size: 54,
            ),
          ),
          Positioned(
            bottom: 2,
            right: 34,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: AppColors.accentRed,
                size: 19,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _sparkle(IconData icon, Color color) =>
      Icon(icon, color: color, size: 25);
}

class _SubmittedReportCard extends StatelessWidget {
  const _SubmittedReportCard({required this.feedback});

  final FeedbackModel feedback;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.bug_report_outlined,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feedback.feedback,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  feedback.attachments.isEmpty
                      ? 'Bug report'
                      : '${feedback.attachments.length} attachment${feedback.attachments.length == 1 ? '' : 's'} included',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.primary,
            size: 21,
          ),
        ],
      ),
    );
  }
}
