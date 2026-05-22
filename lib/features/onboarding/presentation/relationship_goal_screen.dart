import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/loading_overlay.dart';
import '../../../shared/widgets/option_card.dart';
import '../../../shared/widgets/progress_bar.dart';
import '../providers/onboarding_provider.dart';
import '../../auth/providers/auth_provider.dart';

/// Screen 5: Relationship Goal — 2x2 grid + long distance toggle.
/// Matches Figma relationship_goals design.
class RelationshipGoalScreen extends ConsumerStatefulWidget {
  const RelationshipGoalScreen({super.key});

  @override
  ConsumerState<RelationshipGoalScreen> createState() =>
      _RelationshipGoalScreenState();
}

class _RelationshipGoalScreenState
    extends ConsumerState<RelationshipGoalScreen> {
  String? _selectedGoal;
  bool _openToLongDistance = false;
  bool _isLoading = false;

  static const _goals = [
    {'value': 'serious', 'label': 'Serious relationship', 'icon': Icons.favorite_outline_rounded},
    {'value': 'open_to_marriage', 'label': 'Open to marriage', 'icon': Icons.people_outline_rounded},
    {'value': 'friendship_first', 'label': 'Friendship that could become more', 'icon': Icons.chat_bubble_outline_rounded},
    {'value': 'figuring_it_out', 'label': 'Still figuring it out', 'icon': Icons.explore_outlined},
  ];

  Future<void> _save() async {
    if (_selectedGoal == null) return;
    setState(() => _isLoading = true);

    try {
      final userId = ref.read(currentUserProvider)?.id;
      if (userId == null) throw Exception('Not authenticated');

      final repo = ref.read(profileRepositoryProvider);
      await repo.updateProfile(userId, {
        'realtionship_goal': _selectedGoal,
        'open_to_long_distance': _openToLongDistance,
      });

      if (mounted) context.go('/onboarding/personality-quiz');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: LoadingOverlay(
        isLoading: _isLoading,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.go('/onboarding/location'),
                      child: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: ProgressBar(currentStep: 3, totalSteps: 8),
                    ),
                    const SizedBox(width: 16),
                    GestureDetector(
                      onTap: () =>
                          context.go('/onboarding/personality-quiz'),
                      child: Text(
                        'Skip',
                        style: AppTypography.labelMd
                            .copyWith(color: AppColors.outline),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                Center(
                  child: Text(
                    'What are you looking for?',
                    style: AppTypography.headlineLg,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Being clear helps us find better matches.',
                    style: AppTypography.bodyMd
                        .copyWith(color: AppColors.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 32),

                // 2x2 grid
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.95,
                          children: _goals.map((goal) {
                            return OptionCardGrid(
                              title: goal['label'] as String,
                              icon: goal['icon'] as IconData,
                              isSelected: _selectedGoal == goal['value'],
                              onTap: () => setState(
                                  () => _selectedGoal = goal['value'] as String),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 32),

                        // Long distance toggle
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.outlineVariant
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "I'm open to long distance",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Show me people outside my area',
                                      style: AppTypography.bodySm.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: _openToLongDistance,
                                onChanged: (v) =>
                                    setState(() => _openToLongDistance = v),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                AppButton(
                  label: 'CONTINUE',
                  onPressed: _selectedGoal != null ? _save : null,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
