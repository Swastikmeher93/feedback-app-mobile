import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class FeedbackStepAppBarTitle extends StatelessWidget {
  const FeedbackStepAppBarTitle({
    super.key,
    required this.title,
    required this.currentStep,
  });

  final String title;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(width: 10),
        Text(
          'Step $currentStep of 3',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class FeedbackStepIndicator extends StatelessWidget {
  const FeedbackStepIndicator({super.key, required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final step = currentStep.clamp(1, 3).toInt();

    return SizedBox(
      height: 20,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 10),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: step / 3),
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeOutCubic,
          builder: (context, progress, _) => ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              color: AppColors.primary,
              backgroundColor: AppColors.primaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}
