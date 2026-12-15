import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/feedback/feedback_bloc.dart';
import '../constants/app_colors.dart';
import '../model/feedback_model.dart';
import '../model/user_profile.dart';
import '../widgets/animated_press_scale.dart';
import '../services/feedback_csv_export_service.dart';
import '../services/feedback_database_service.dart';
import 'feedback_detail_screen.dart';
import 'user_details_screen.dart';
import '../widgets/feedback_card.dart';
import '../di/service_locator.dart';
import '../widgets/first_run_tour.dart';

class HomeScreen extends StatefulWidget {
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
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String get _tourCompletedKey =>
      'home_tour_completed_${widget.userProfile?.email.toLowerCase() ?? 'anonymous'}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showTourIfNeeded());
  }

  Future<void> _showTourIfNeeded() async {
    final database = getIt<FeedbackDatabaseService>();
    if (await database.getBooleanSetting(_tourCompletedKey)) return;
    if (!mounted) return;
    await _showTour();
  }

  Future<void> _showTour() async {
    final didClose = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const FirstRunTour(),
    );
    if (didClose == true) {
      await getIt<FeedbackDatabaseService>().setBooleanSetting(
        _tourCompletedKey,
        true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedbackBloc, FeedbackState>(
      builder: (context, state) {
        final items = widget.feedbacks ?? state.feedbacks;
        final hasFeedback = items.isNotEmpty;
        final isLoading =
            widget.feedbacks == null &&
            state.status == FeedbackStatus.loading &&
            items.isEmpty;
        final hasLoadError =
            widget.feedbacks == null &&
            state.status == FeedbackStatus.loadFailure &&
            items.isEmpty;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Feedback',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            centerTitle: false,
            actions: [
              AnimatedPressScale(
                child: IconButton(
                  tooltip: 'Show app guide',
                  onPressed: () => _showTour(),
                  icon: const Icon(Icons.help_outline_rounded),
                ),
              ),
              if (hasFeedback)
                AnimatedPressScale(
                  child: IconButton(
                    tooltip: 'Export feedback as CSV',
                    onPressed: () => _exportFeedbackCsv(context, items),
                    icon: const Icon(Icons.download_rounded),
                  ),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => UserDetailsScreen(
                  initialFullName: widget.userProfile?.fullName,
                  initialEmail: widget.userProfile?.email,
                ),
              ),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Submit feedback'),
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
                      return _ListHeading(
                        userName: widget.userProfile?.fullName,
                      );
                    }
                    if (!hasFeedback) return const _EmptyFeedbackState();

                    final item = items[index - 1];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: FeedbackCard(
                        feedback: item,
                        onTap: () {
                          if (widget.onFeedbackTap != null) {
                            widget.onFeedbackTap!(item);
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

  Future<void> _exportFeedbackCsv(
    BuildContext context,
    List<FeedbackModel> items,
  ) async {
    try {
      final savedFile = await getIt<FeedbackCsvExportService>().saveFeedback(
        items,
      );
      if (!context.mounted || savedFile == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Feedback CSV saved.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } on CsvExportAuthenticationException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Authentication was canceled or unavailable. CSV was not saved.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not save the feedback CSV.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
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
          AnimatedPressScale(
            child: OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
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
