import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../bloc/feedback/feedback_bloc.dart';
import '../constants/app_colors.dart';
import '../model/feedback_model.dart';
import '../model/user_profile.dart';
import 'thank_you_screen.dart';

class MediaCollectionScreen extends StatefulWidget {
  const MediaCollectionScreen({
    super.key,
    required this.userProfile,
    required this.title,
    required this.description,
  });

  final UserProfile userProfile;
  final String title;
  final String description;

  @override
  State<MediaCollectionScreen> createState() => _MediaCollectionScreenState();
}

class _MediaCollectionScreenState extends State<MediaCollectionScreen> {
  static const _maxAttachments = 5;

  final _picker = ImagePicker();
  final List<_PickedMedia> _media = [];
  bool _isPicking = false;

  bool get _atAttachmentLimit => _media.length >= _maxAttachments;

  Future<void> _pickImages() async {
    await _runPicker(() async {
      final images = await _picker.pickMultiImage();
      _addMedia(images.map((file) => _PickedMedia(file, AttachmentType.image)));
    });
  }

  Future<void> _pickVideo() async {
    await _runPicker(() async {
      final video = await _picker.pickVideo(source: ImageSource.gallery);
      if (video != null) _addMedia([_PickedMedia(video, AttachmentType.video)]);
    });
  }

  Future<void> _runPicker(Future<void> Function() pick) async {
    if (_isPicking) return;
    setState(() => _isPicking = true);
    try {
      await pick();
    } catch (_) {
      if (mounted) {
        _showMessage('Could not open your media library. Try again.');
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  void _addMedia(Iterable<_PickedMedia> files) {
    final selected = files.toList(growable: false);
    if (selected.isEmpty) return;

    final remaining = _maxAttachments - _media.length;
    if (remaining <= 0) {
      _showMessage('You can attach up to $_maxAttachments files.');
      return;
    }

    setState(() => _media.addAll(selected.take(remaining)));
    if (selected.length > remaining) {
      _showMessage('Only $_maxAttachments attachments can be added.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _removeMedia(int index) {
    setState(() => _media.removeAt(index));
  }

  void _submit({bool skipMedia = false}) {
    final profile = widget.userProfile;
    final selectedMedia = skipMedia ? const <_PickedMedia>[] : _media;
    final report = FeedbackModel(
      name: profile.fullName,
      email: profile.email,
      contactNumber: profile.contactNumber,
      location: profile.location,
      feedback: widget.title,
      description: widget.description,
      attachments: selectedMedia
          .map(
            (item) => FeedbackAttachmentModel(
              fileName: item.file.name,
              type: item.type,
              localPath: item.file.path,
            ),
          )
          .toList(growable: false),
      createdAt: DateTime.now(),
    );

    context.read<FeedbackBloc>().add(FeedbackSubmitRequested(report));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FeedbackBloc, FeedbackState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == FeedbackStatus.submitted &&
            state.submittedFeedback != null) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(
              builder: (_) => ThankYouScreen(
                feedback: state.submittedFeedback!,
                userProfile: widget.userProfile,
                uploadWarningMessage: state.uploadWarningMessage,
              ),
            ),
            (route) => false,
          );
        } else if (state.status == FeedbackStatus.submissionFailure) {
          _showMessage(state.errorMessage ?? 'Could not save feedback.');
        }
      },
      builder: (context, state) {
        final isSubmitting = state.status == FeedbackStatus.submitting;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: const Text('Add evidence')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
              children: [
                const _StepProgress(),
                const SizedBox(height: 22),
                const Text(
                  'Show us what happened',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 28,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Screenshots, images, or a short video can help explain your report.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                _ReportSummary(
                  title: widget.title,
                  description: widget.description,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Add media',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _AttachmentCount(
                      count: _media.length,
                      limit: _maxAttachments,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _PickerOption(
                        icon: Icons.image_outlined,
                        title: 'Images',
                        subtitle: 'Choose photos',
                        onTap: _isPicking || _atAttachmentLimit
                            ? null
                            : _pickImages,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PickerOption(
                        icon: Icons.videocam_outlined,
                        title: 'Video',
                        subtitle: 'Choose a clip',
                        onTap: _isPicking || _atAttachmentLimit
                            ? null
                            : _pickVideo,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Text(
                  _atAttachmentLimit
                      ? 'Attachment limit reached.'
                      : 'Up to $_maxAttachments files. You can remove any file before submitting.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                if (_isPicking) ...[
                  const SizedBox(height: 14),
                  const LinearProgressIndicator(
                    color: AppColors.primary,
                    backgroundColor: AppColors.primaryContainer,
                    minHeight: 3,
                  ),
                ],
                const SizedBox(height: 18),
                if (_media.isEmpty)
                  const _EmptyMediaState()
                else ...[
                  const Text(
                    'Selected files',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(
                    _media.length,
                    (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _MediaTile(
                        media: _media[index],
                        onRemove: () => _removeMedia(index),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 14),
              decoration: BoxDecoration(
                color: AppColors.background,
                border: const Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: _isPicking || isSubmitting ? null : _submit,
                      icon: isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.surface,
                              ),
                            )
                          : const Icon(Icons.send_rounded, size: 18),
                      label: Text(
                        isSubmitting
                            ? _media.isEmpty
                                  ? 'Saving feedback…'
                                  : 'Saving & uploading…'
                            : 'Submit report',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  TextButton(
                    onPressed: _isPicking || isSubmitting
                        ? null
                        : () => _submit(skipMedia: true),
                    child: const Text('Continue without media'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PickedMedia {
  _PickedMedia(this.file, this.type)
    : previewBytes = type == AttachmentType.image ? file.readAsBytes() : null;

  final XFile file;
  final AttachmentType type;
  final Future<Uint8List>? previewBytes;
}

class _StepProgress extends StatelessWidget {
  const _StepProgress();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Text(
            'STEP 4 OF 4',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            child: LinearProgressIndicator(
              value: 1,
              minHeight: 5,
              color: AppColors.primary,
              backgroundColor: AppColors.border,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReportSummary extends StatelessWidget {
  const _ReportSummary({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primaryContainer),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.bug_report_outlined,
              color: AppColors.primary,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your bug report',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (description.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.primary,
            size: 18,
          ),
        ],
      ),
    );
  }
}

class _AttachmentCount extends StatelessWidget {
  const _AttachmentCount({required this.count, required this.limit});

  final int count;
  final int limit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        '$count / $limit',
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PickerOption extends StatelessWidget {
  const _PickerOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: enabled ? AppColors.surface : AppColors.primarySurface,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyMediaState extends StatelessWidget {
  const _EmptyMediaState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            color: AppColors.secondary,
            size: 28,
          ),
          SizedBox(height: 9),
          Text(
            'No files added yet',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Your attachments will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.media, required this.onRemove});

  final _PickedMedia media;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isImage = media.type == AttachmentType.image;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: SizedBox(width: 58, height: 58, child: _preview(isImage)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  media.file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      isImage ? Icons.image_outlined : Icons.videocam_outlined,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isImage ? 'Image attached' : 'Video attached',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            onPressed: onRemove,
            tooltip: 'Remove attachment',
            icon: const Icon(Icons.close_rounded, size: 18),
            style: IconButton.styleFrom(
              foregroundColor: AppColors.textMuted,
              backgroundColor: AppColors.background,
              minimumSize: const Size(36, 36),
            ),
          ),
        ],
      ),
    );
  }

  Widget _preview(bool isImage) {
    final previewBytes = media.previewBytes;
    if (isImage && previewBytes != null) {
      return FutureBuilder<Uint8List>(
        future: previewBytes,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return Image.memory(
              snapshot.data!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _mediaIcon(true),
            );
          }
          return _mediaIcon(true);
        },
      );
    }
    return _mediaIcon(isImage);
  }

  Widget _mediaIcon(bool isImage) => Container(
    color: AppColors.primaryContainer,
    child: Icon(
      isImage ? Icons.image_outlined : Icons.play_circle_outline_rounded,
      color: AppColors.primary,
      size: 27,
    ),
  );
}
