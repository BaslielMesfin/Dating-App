import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Emoji pill chip for the hobbies/interests screen.
/// Unselected: white with light border.
/// Selected: pink gradient background with camera icon for adding personal photo.
class InterestChip extends StatelessWidget {
  final String label;
  final String emoji;
  final bool isSelected;
  final bool hasPhoto;
  final VoidCallback onTap;
  final VoidCallback? onCameraTap;

  const InterestChip({
    super.key,
    required this.label,
    required this.emoji,
    required this.isSelected,
    this.hasPhoto = false,
    required this.onTap,
    this.onCameraTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.primaryGradient : null,
          color: isSelected ? null : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(50),
          border: isSelected
              ? null
              : Border.all(
                  color: AppColors.outlineVariant.withValues(alpha: 0.5),
                ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? AppColors.onPrimary
                    : AppColors.onSurface,
              ),
            ),
            if (isSelected && onCameraTap != null) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onCameraTap,
                child: Icon(
                  hasPhoto ? Icons.photo_camera : Icons.photo_camera_outlined,
                  size: 18,
                  color: AppColors.onPrimary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
