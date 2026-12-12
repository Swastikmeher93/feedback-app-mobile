import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../model/feedback_model.dart';

class FeedbackDetailScreen extends StatelessWidget {
  const FeedbackDetailScreen({super.key, required this.feedback});

  final FeedbackModel feedback;

  static const _ink = AppColors.textPrimary;
  static const _green = AppColors.primary;
  static const _muted = AppColors.textSecondary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feedback details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          _contactCard(),
          const SizedBox(height: 16),
          _contentCard(),
          if (feedback.attachments.isNotEmpty) ...[
            const SizedBox(height: 22),
            const Text(
              'Attachments',
              style: TextStyle(
                color: _ink,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: feedback.attachments.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
              ),
              itemBuilder: (context, index) =>
                  _AttachmentTile(attachment: feedback.attachments[index]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _contactCard() {
    return _DetailCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.primaryContainer,
            child: Text(
              _initials(feedback.name),
              style: const TextStyle(
                color: _green,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feedback.name,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                _ContactLine(icon: Icons.email_outlined, value: feedback.email),
                const SizedBox(height: 4),
                _ContactLine(
                  icon: Icons.call_outlined,
                  value: feedback.contactNumber,
                ),
                if (feedback.location.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  _ContactLine(
                    icon: Icons.location_on_outlined,
                    value: feedback.location,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contentCard() {
    return _DetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (feedback.createdAt != null) ...[
            Text(
              _formatDate(feedback.createdAt!),
              style: const TextStyle(color: _muted, fontSize: 12),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            feedback.feedback,
            style: const TextStyle(
              color: _ink,
              fontSize: 21,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          if (feedback.description.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Description',
              style: TextStyle(
                color: _muted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              feedback.description,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 15,
                height: 1.55,
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2);
    if (parts.isEmpty) return '?';
    return parts.map((part) => part[0].toUpperCase()).join();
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
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _ContactLine extends StatelessWidget {
  const _ContactLine({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: FeedbackDetailScreen._muted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: FeedbackDetailScreen._muted,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _AttachmentTile extends StatelessWidget {
  const _AttachmentTile({required this.attachment});

  final FeedbackAttachmentModel attachment;

  @override
  Widget build(BuildContext context) {
    final isImage = attachment.type == AttachmentType.image;
    final url = attachment.downloadUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        color: AppColors.primaryContainer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (isImage && url != null)
                    Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _placeholder(isImage),
                    )
                  else
                    _placeholder(isImage),
                  if (!isImage)
                    const Center(
                      child: Icon(
                        Icons.play_circle_fill_rounded,
                        color: AppColors.surface,
                        size: 48,
                      ),
                    ),
                ],
              ),
            ),
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Text(
                attachment.fileName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(bool isImage) => Center(
    child: Icon(
      isImage ? Icons.image_outlined : Icons.videocam_outlined,
      color: AppColors.primary,
      size: 38,
    ),
  );
}
