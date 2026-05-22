import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/interest_chip.dart';
import '../../../shared/widgets/loading_overlay.dart';
import '../../../shared/widgets/progress_bar.dart';
import '../providers/onboarding_provider.dart';
import '../../auth/providers/auth_provider.dart';

/// Screen 7: Hobbies & Interests — emoji pill grid grouped by category.
/// Fetches interests from the database (UUID-based IDs) and displays
/// them as selectable emoji pill chips. Matches Figma hobbies_interests design.
class HobbiesInterestsScreen extends ConsumerStatefulWidget {
  const HobbiesInterestsScreen({super.key});
  @override
  ConsumerState<HobbiesInterestsScreen> createState() => _State();
}

class _State extends ConsumerState<HobbiesInterestsScreen> {
  final Set<String> _selected = {}; // Stores UUID interest IDs
  bool _saving = false;

  bool get _isValid => _selected.length >= 3;

  Future<void> _save() async {
    if (!_isValid) return;
    setState(() => _saving = true);
    try {
      final uid = ref.read(currentUserProvider)?.id;
      if (uid == null) throw Exception('Not authenticated');
      final repo = ref.read(interestsRepositoryProvider);
      final selections = _selected.map((id) => {'interest_id': id}).toList();
      await repo.saveProfileInterests(uid, selections);
      if (mounted) context.go('/onboarding/partner-preferences');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final interestsAsync = ref.watch(allInterestsProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: LoadingOverlay(
        isLoading: _saving,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Row(children: [
                  GestureDetector(
                      onTap: () =>
                          context.go('/onboarding/personality-quiz'),
                      child: const Icon(Icons.arrow_back)),
                  const SizedBox(width: 16),
                  const Expanded(
                      child:
                          ProgressBar(currentStep: 5, totalSteps: 8)),
                ]),
                const SizedBox(height: 32),
                Text('Your Vibe', style: AppTypography.headlineLg),
                const SizedBox(height: 8),
                Text(
                  'Select interests to help us find matches that share your energy.',
                  style: AppTypography.bodyMd
                      .copyWith(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_selected.length} selected (min. 3)',
                  style: AppTypography.labelSm.copyWith(
                      color: _isValid
                          ? AppColors.primary
                          : AppColors.outline),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: interestsAsync.when(
                    loading: () => const Center(
                        child: CircularProgressIndicator(
                            color: AppColors.primary)),
                    error: (e, _) => Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Failed to load interests',
                              style: AppTypography.bodyMd),
                          const SizedBox(height: 12),
                          AppButton(
                            label: 'Retry',
                            width: 120,
                            onPressed: () => ref.invalidate(allInterestsProvider),
                          ),
                        ],
                      ),
                    ),
                    data: (interests) {
                      // Group by category
                      final grouped = <String, List<Map<String, dynamic>>>{};
                      for (final interest in interests) {
                        final cat =
                            (interest['category'] as String?) ?? 'Other';
                        grouped.putIfAbsent(cat, () => []).add(interest);
                      }

                      return SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: grouped.entries.map((entry) {
                            return Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.key,
                                  style: AppTypography.headlineLgMobile
                                      .copyWith(
                                    color: AppColors.onSurfaceVariant,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children:
                                      entry.value.map((interest) {
                                    final id =
                                        interest['id'] as String;
                                    final name =
                                        (interest['name'] as String?) ??
                                            '';
                                    final emoji =
                                        (interest['emoji'] as String?) ??
                                            '✨';
                                    return InterestChip(
                                      label: name,
                                      emoji: emoji,
                                      isSelected:
                                          _selected.contains(id),
                                      onTap: () => setState(() {
                                        if (_selected.contains(id)) {
                                          _selected.remove(id);
                                        } else {
                                          _selected.add(id);
                                        }
                                      }),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 24),
                              ],
                            );
                          }).toList(),
                        ),
                      );
                    },
                  ),
                ),
                AppButton(
                    label: 'Continue',
                    onPressed: _isValid ? _save : null),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
