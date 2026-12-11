import 'package:flutter/material.dart';

import '../model/feedback_model.dart';
import '../widgets/feedback_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.feedbacks = const [], this.onFeedbackTap});

  final List<FeedbackModel> feedbacks;
  final ValueChanged<FeedbackModel>? onFeedbackTap;

  @override
  Widget build(BuildContext context) {
    final hasFeedback = feedbacks.isNotEmpty;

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
        itemCount: hasFeedback ? feedbacks.length + 1 : 2,
        itemBuilder: (context, index) {
          if (index == 0) return const _ListHeading();
          if (!hasFeedback) return const _EmptyFeedbackState();

          final item = feedbacks[index - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: FeedbackCard(
              feedback: item,
              onTap: onFeedbackTap == null ? null : () => onFeedbackTap!(item),
            ),
          );
        },
      ),
    );
  }
}

class _ListHeading extends StatelessWidget {
  const _ListHeading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent submissions',
            style: TextStyle(
              color: Color(0xFF17211D),
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Feedback shared by your community',
            style: TextStyle(color: Color(0xFF77817B), fontSize: 14),
          ),
        ],
      ),
    );
  }
}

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
