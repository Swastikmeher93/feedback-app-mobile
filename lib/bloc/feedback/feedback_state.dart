import '../../model/feedback_model.dart';

enum FeedbackStatus {
  initial,
  loading,
  loaded,
  submitting,
  submitted,
  loadFailure,
  submissionFailure,
}

class FeedbackState {
  const FeedbackState({
    this.status = FeedbackStatus.initial,
    this.feedbacks = const [],
    this.submittedFeedback,
    this.errorMessage,
  });

  final FeedbackStatus status;
  final List<FeedbackModel> feedbacks;
  final FeedbackModel? submittedFeedback;
  final String? errorMessage;

  FeedbackState copyWith({
    FeedbackStatus? status,
    List<FeedbackModel>? feedbacks,
    FeedbackModel? submittedFeedback,
    String? errorMessage,
    bool clearSubmittedFeedback = false,
    bool clearError = false,
  }) {
    return FeedbackState(
      status: status ?? this.status,
      feedbacks: feedbacks ?? this.feedbacks,
      submittedFeedback: clearSubmittedFeedback
          ? null
          : submittedFeedback ?? this.submittedFeedback,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
