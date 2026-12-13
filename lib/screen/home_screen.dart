import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/feedback/feedback_bloc.dart';
import '../constants/app_colors.dart';
import '../model/feedback_model.dart';
import '../model/user_profile.dart';
import 'feedback_detail_screen.dart';
import '../widgets/feedback_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    this.feedbacks,
    this.onFeedbackTap,
    this.userProfile,
  });

  /// Optional list override; when omitted, feedback is loaded from SQLite via BLoC.
  final List<FeedbackModel>? feedbacks;
  final ValueChanged<FeedbackModel>? onFeedbackTap;
  final UserProfile? userProfile;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedbackBloc, FeedbackState>(
      builder: (context, state) {
        final items = feedbacks ?? state.feedbacks;
        final hasFeedback = items.isNotEmpty;
        final isLoading =
            feedbacks == null &&
            state.status == FeedbackStatus.loading &&
            items.isEmpty;
        final hasLoadError =
            feedbacks == null &&
            state.status == FeedbackStatus.loadFailure &&
            items.isEmpty;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Feedback',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            centerTitle: false,
          ),
          body: isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : hasLoadError
              ? _LoadErrorState(
                  message: state.errorMessage ?? 'Could not load feedback.',
                  onRetry: () => context.read<FeedbackBloc>().add(
                    const FeedbackLoadRequested(),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  itemCount: hasFeedback ? items.length + 1 : 2,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _ListHeading(userName: userProfile?.fullName);
                    }
                    if (!hasFeedback) return const _EmptyFeedbackState();

                    final item = items[index - 1];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: FeedbackCard(
                        feedback: item,
                        onTap: () {
                          if (onFeedbackTap != null) {
                            onFeedbackTap!(item);
                            return;
                          }

                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  FeedbackDetailScreen(feedback: item),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _ListHeading extends StatelessWidget {
  const _ListHeading({this.userName});

  final String? userName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            userName != null
                ? 'Welcome, ${userName!.split(' ').first}'
                : 'Recent submissions',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Your saved feedback and reports',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadErrorState extends StatelessWidget {
  const _LoadErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 40,
            color: AppColors.primary,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

class _EmptyFeedbackState extends StatelessWidget {
  const _EmptyFeedbackState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            color: AppColors.primary,
            size: 32,
          ),
          SizedBox(height: 12),
          Text(
            'No feedback yet',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'New submissions will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
