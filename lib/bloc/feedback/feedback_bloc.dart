import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../model/feedback_model.dart';
import '../../services/cloudinary_upload_service.dart';
import '../../services/feedback_database_service.dart';
import 'feedback_event.dart';
import 'feedback_state.dart';

export 'feedback_event.dart';
export 'feedback_state.dart';

class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  FeedbackBloc({required this.database, required this.cloudinary})
    : super(const FeedbackState()) {
    on<FeedbackLoadRequested>(_onLoadRequested);
    on<FeedbackSubmitRequested>(_onSubmitRequested);
  }

  final FeedbackDatabaseService database;
  final CloudinaryUploadService cloudinary;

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
        clearUploadWarning: true,
      ),
    );
    try {
      final savedFeedback = await database.saveFeedback(event.feedback);
      var feedbackForUi = savedFeedback;
      String? uploadWarning;

      if (savedFeedback.attachments.isNotEmpty) {
        var failedUploads = 0;
        final uploadedAttachments = await Future.wait(
          savedFeedback.attachments.map((attachment) async {
            try {
              return await cloudinary.uploadAttachment(attachment);
            } catch (error) {
              failedUploads++;
              if (kDebugMode) {
                debugPrint('[Cloudinary] Attachment upload failed: $error');
              }
              return attachment;
            }
          }),
        );

        final updatedFeedback = _withAttachments(
          savedFeedback,
          uploadedAttachments,
        );
        try {
          await database.updateFeedbackAttachments(
            savedFeedback.id!,
            uploadedAttachments,
          );
          feedbackForUi = updatedFeedback;
        } catch (error) {
          if (kDebugMode) {
            debugPrint('[Cloudinary] Could not save upload metadata: $error');
          }
          uploadWarning = 'Feedback was saved on this device, but media upload details could not be saved locally.';
        }

        if (failedUploads > 0) {
          uploadWarning =
              '$failedUploads media file${failedUploads == 1 ? '' : 's'} could not upload. Your feedback and media are saved on this device.';
        }
      }

      final feedbacks = await database.getAllFeedback().catchError(
        (_) => [feedbackForUi, ...state.feedbacks],
      );
      emit(
        state.copyWith(
          status: FeedbackStatus.submitted,
          feedbacks: feedbacks,
          submittedFeedback: feedbackForUi,
          uploadWarningMessage: uploadWarning,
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

  FeedbackModel _withAttachments(
    FeedbackModel feedback,
    List<FeedbackAttachmentModel> attachments,
  ) => FeedbackModel(
    id: feedback.id,
    name: feedback.name,
    email: feedback.email,
    contactNumber: feedback.contactNumber,
    location: feedback.location,
    feedback: feedback.feedback,
    description: feedback.description,
    attachments: attachments,
    createdAt: feedback.createdAt,
  );
}
