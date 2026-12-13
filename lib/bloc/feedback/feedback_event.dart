import '../../model/feedback_model.dart';

sealed class FeedbackEvent {
  const FeedbackEvent();
}

final class FeedbackLoadRequested extends FeedbackEvent {
  const FeedbackLoadRequested();
}

final class FeedbackSubmitRequested extends FeedbackEvent {
  const FeedbackSubmitRequested(this.feedback);

  final FeedbackModel feedback;
}
