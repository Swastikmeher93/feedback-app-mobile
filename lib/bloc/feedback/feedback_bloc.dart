import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/feedback_database_service.dart';
import 'feedback_event.dart';
import 'feedback_state.dart';

export 'feedback_event.dart';
export 'feedback_state.dart';

class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  FeedbackBloc({required this.database}) : super(const FeedbackState()) {
    on<FeedbackLoadRequested>(_onLoadRequested);
    on<FeedbackSubmitRequested>(_onSubmitRequested);
  }

  final FeedbackDatabaseService database;

  Future<void> _onLoadRequested(
    FeedbackLoadRequested event,
    Emitter<FeedbackState> emit,
  ) async {
    emit(state.copyWith(status: FeedbackStatus.loading, clearError: true));
    try {
      final feedbacks = await database.getAllFeedback();
      emit(
        state.copyWith(
          status: FeedbackStatus.loaded,
          feedbacks: feedbacks,
          clearError: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: FeedbackStatus.loadFailure,
          errorMessage: 'Could not load saved feedback. Please try again.',
        ),
      );
    }
  }

  Future<void> _onSubmitRequested(
    FeedbackSubmitRequested event,
    Emitter<FeedbackState> emit,
  ) async {
    if (state.status == FeedbackStatus.submitting) return;
    emit(
      state.copyWith(
        status: FeedbackStatus.submitting,
        clearError: true,
        clearSubmittedFeedback: true,
      ),
    );
    try {
      final savedFeedback = await database.saveFeedback(event.feedback);
      final feedbacks = await database.getAllFeedback().catchError(
        (_) => [savedFeedback, ...state.feedbacks],
      );
      emit(
        state.copyWith(
          status: FeedbackStatus.submitted,
          feedbacks: feedbacks,
          submittedFeedback: savedFeedback,
          clearError: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: FeedbackStatus.submissionFailure,
          errorMessage:
              'Could not save feedback on this device. Please try again.',
        ),
      );
    }
  }
}
