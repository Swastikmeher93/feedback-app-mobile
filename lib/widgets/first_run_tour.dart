import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class FirstRunTour extends StatefulWidget {
  const FirstRunTour({super.key});

  @override
  State<FirstRunTour> createState() => _FirstRunTourState();
}

class _FirstRunTourState extends State<FirstRunTour> {
  static const _steps = [
    _TourStep(
      icon: Icons.edit_note_rounded,
      title: 'Share a report',
      description: 'Tap Submit feedback on the home screen. Add your contact details, name the issue, and describe what happened.',
      color: AppColors.primary,
    ),
    _TourStep(
      icon: Icons.add_photo_alternate_rounded,
      title: 'Add images or video',
      description: 'Attach up to five photos or videos to show the issue. You can remove an attachment before submitting, or continue without media.',
      color: AppColors.secondary,
    ),
    _TourStep(
      icon: Icons.table_view_rounded,
      title: 'Download your reports',
      description: 'After saving at least one report, tap the download icon on the home screen to save all reports as a CSV table. Verify with your device when asked, then choose where to save it.',
      color: AppColors.accentYellow,
    ),
  ];

  int _currentStep = 0;

  void _close() => Navigator.of(context).pop(true);

  @override
  Widget build(BuildContext context) {
    final step = _steps[_currentStep];
    final isLastStep = _currentStep == _steps.length - 1;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'A quick tour',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close tour',
                    onPressed: _close,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 360),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.08, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: _TourContent(
                  key: ValueKey(_currentStep),
                  step: step,
                  stepNumber: _currentStep + 1,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _steps.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: index == _currentStep ? 22 : 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: index == _currentStep
                          ? AppColors.primary
                          : AppColors.border,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  if (_currentStep == 0)
                    TextButton(onPressed: _close, child: const Text('Skip'))
                  else
                    TextButton.icon(
                      onPressed: () => setState(() => _currentStep--),
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('Back'),
                    ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: isLastStep
                        ? _close
                        : () => setState(() => _currentStep++),
                    icon: Icon(
                      isLastStep
                          ? Icons.check_rounded
                          : Icons.arrow_forward_rounded,
                      size: 18,
                    ),
                    label: Text(isLastStep ? 'Start using the app' : 'Next'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TourContent extends StatelessWidget {
  const _TourContent({super.key, required this.step, required this.stepNumber});

  final _TourStep step;
  final int stepNumber;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: ValueKey(stepNumber),
      children: [
        const SizedBox(height: 10),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.75, end: 1),
          duration: const Duration(milliseconds: 420),
          curve: Curves.elasticOut,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: Container(
            width: 124,
            height: 124,
            decoration: BoxDecoration(
              color: step.color.withAlpha(31),
              shape: BoxShape.circle,
            ),
            child: Icon(step.icon, size: 62, color: step.color),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'STEP $stepNumber OF 3',
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          step.title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 23,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          step.description,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _TourStep {
  const _TourStep({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color color;
}
