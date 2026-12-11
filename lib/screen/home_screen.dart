import 'package:flutter/material.dart';

import '../model/feedback_model.dart';
import 'feedback_detail_screen.dart';
import '../widgets/feedback_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.feedbacks, this.onFeedbackTap});

  /// Pass submitted feedback here. If omitted, the screen displays a preview.
  final List<FeedbackModel>? feedbacks;
  final ValueChanged<FeedbackModel>? onFeedbackTap;

  @override
  Widget build(BuildContext context) {
    final items = feedbacks ?? _previewFeedbacks;
    final hasFeedback = items.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Feedback',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        itemCount: hasFeedback ? items.length + 1 : 2,
        itemBuilder: (context, index) {
          if (index == 0) return _ListHeading(isPreview: feedbacks == null);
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
                    builder: (_) => FeedbackDetailScreen(feedback: item),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ListHeading extends StatelessWidget {
  const _ListHeading({required this.isPreview});

  final bool isPreview;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isPreview ? 'Feedback card preview' : 'Recent submissions',
            style: const TextStyle(
              color: Color(0xFF17211D),
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 5),
          Text(
            isPreview
                ? 'Example submission. Pass real feedback to replace it.'
                : 'Feedback shared by your community',
            style: const TextStyle(color: Color(0xFF77817B), fontSize: 14),
          ),
        ],
      ),
    );
  }
}

const _previewFeedbacks = <FeedbackModel>[
  FeedbackModel(
    name: 'Sample User',
    email: 'sample@example.com',
    contactNumber: '+1 555 0100',
    feedback: 'Make ideas easier to follow',
    description: 'It would be helpful to see updates after submitting feedback and attach a quick photo or video.',
    attachments: [
      FeedbackAttachmentModel(
        fileName: 'idea-photo.jpg',
        type: AttachmentType.image,
      ),
      FeedbackAttachmentModel(
        fileName: 'walkthrough.mp4',
        type: AttachmentType.video,
      ),
    ],
  ),
];

class _EmptyFeedbackState extends StatelessWidget {
  const _EmptyFeedbackState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE7EBE6)),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            color: Color(0xFF236B52),
            size: 32,
          ),
          SizedBox(height: 12),
          Text(
            'No feedback yet',
            style: TextStyle(
              color: Color(0xFF17211D),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'New submissions will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF77817B), fontSize: 13),
          ),
        ],
      ),
    );
  }
}
