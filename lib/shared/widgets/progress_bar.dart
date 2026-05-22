import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Segmented progress bar for the onboarding flow.
/// Shows filled (primary) segments for completed steps and
/// grey segments for remaining steps, matching the Figma design.
class ProgressBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const ProgressBar({
    super.key,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (index) {
        final isActive = index < currentStep;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            height: 4,
            margin: EdgeInsets.only(
              right: index < totalSteps - 1 ? 4 : 0,
            ),
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.primary
                  : AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}
