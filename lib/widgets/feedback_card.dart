import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../model/feedback_model.dart';
import 'animated_press_scale.dart';

class FeedbackCard extends StatelessWidget {
  const FeedbackCard({super.key, required this.feedback, this.onTap});

  final FeedbackModel feedback;
  final VoidCallback? onTap;

  static const _green = AppColors.primary;
  static const _ink = AppColors.textPrimary;
  static const _muted = AppColors.textSecondary;

  @override
  Widget build(BuildContext context) {
    return AnimatedPressScale(
      enabled: onTap != null,
      child: Card(
        margin: EdgeInsets.zero,
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 21,
                      backgroundColor: AppColors.primaryContainer,
                      child: Text(
                        _initials(feedback.name),
                        style: const TextStyle(
                          color: _green,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            feedback.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            feedback.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: _muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    if (feedback.createdAt != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        _formatDate(feedback.createdAt!),
                        style: const TextStyle(color: _muted, fontSize: 11),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  feedback.feedback,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                if (feedback.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 7),
                  Text(
                    feedback.description,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(Icons.call_outlined, size: 15, color: _muted),
                    const SizedBox(width: 6),
                    Text(
                      feedback.contactNumber,
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
                if (feedback.location.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: _muted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        feedback.location,
                        style: const TextStyle(color: _muted, fontSize: 12),
                      ),
                    ],
                  ),
                ],
                if (feedback.attachments.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 76,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: feedback.attachments.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 10),
                      itemBuilder: (context, index) => _AttachmentPreview(
                        attachment: feedback.attachments[index],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}

class _AttachmentPreview extends StatelessWidget {
  const _AttachmentPreview({required this.attachment});

  final FeedbackAttachmentModel attachment;

  @override
  Widget build(BuildContext context) {
    final isImage = attachment.type == AttachmentType.image;
    final url = attachment.downloadUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 76,
        height: 76,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (isImage && url != null)
              Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _fallback(isImage),
              )
            else
              _fallback(isImage),
            if (!isImage)
              const Center(
                child: Icon(
                  Icons.play_circle_fill_rounded,
                  color: AppColors.surface,
                  size: 30,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _fallback(bool isImage) => Container(
    color: AppColors.primaryContainer,
    child: Icon(
      isImage ? Icons.image_outlined : Icons.videocam_outlined,
      color: AppColors.primary,
      size: 27,
    ),
  );
}
