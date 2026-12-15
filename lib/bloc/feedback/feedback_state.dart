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
    this.uploadWarningMessage,
  });

  final FeedbackStatus status;
  final List<FeedbackModel> feedbacks;
  final FeedbackModel? submittedFeedback;
  final String? errorMessage;
  final String? uploadWarningMessage;

  FeedbackState copyWith({
    FeedbackStatus? status,
    List<FeedbackModel>? feedbacks,
    FeedbackModel? submittedFeedback,
    String? errorMessage,
    String? uploadWarningMessage,
    bool clearSubmittedFeedback = false,
    bool clearError = false,
    bool clearUploadWarning = false,
  }) {
    return FeedbackState(
      status: status ?? this.status,
      feedbacks: feedbacks ?? this.feedbacks,
      submittedFeedback: clearSubmittedFeedback
          ? null
          : submittedFeedback ?? this.submittedFeedback,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      uploadWarningMessage: clearUploadWarning
          ? null
          : uploadWarningMessage ?? this.uploadWarningMessage,
    );
  }
}
