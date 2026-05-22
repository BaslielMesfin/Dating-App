import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/loading_overlay.dart';
import '../../../shared/widgets/progress_bar.dart';
import '../providers/onboarding_provider.dart';
import '../../auth/providers/auth_provider.dart';

/// Screen 8: Partner Preferences — age range, faith, children, goals, dealbreakers.
/// Matches Figma partner_preferences design.
class PartnerPreferencesScreen extends ConsumerStatefulWidget {
  const PartnerPreferencesScreen({super.key});
  @override
  ConsumerState<PartnerPreferencesScreen> createState() => _State();
}

class _State extends ConsumerState<PartnerPreferencesScreen> {
  RangeValues _ageRange = const RangeValues(25, 35);
  String _faithImportance = 'somewhat';
  String _wantsChildren = 'yes';
  final Set<String> _prefGoals = {};
  bool _smokingDealbreaker = false;
  bool _drinkingDealbreaker = false;
  bool _loading = false;

  Future<void> _save() async {
    setState(() => _loading = true);
    try {
      final uid = ref.read(currentUserProvider)?.id;
      if (uid == null) throw Exception('Not authenticated');
      final repo = ref.read(profileRepositoryProvider);
      await repo.savePartnerPreferences(uid, {
        'min_age': _ageRange.start.round(),
        'max_age': _ageRange.end.round(),
        'faith_importance': _faithImportance,
        'wants_children': _wantsChildren,
        'preferred_relationship_goals': _prefGoals.toList(),
        'dealbreaker_smoking': _smokingDealbreaker,
        'dealbreaker_drinking': _drinkingDealbreaker,
      });
      if (mounted) context.go('/onboarding/photos');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: LoadingOverlay(
        isLoading: _loading,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Row(children: [
                  GestureDetector(onTap: () => context.go('/onboarding/hobbies'), child: const Icon(Icons.arrow_back)),
                  const SizedBox(width: 16),
                  const Expanded(child: ProgressBar(currentStep: 6, totalSteps: 8)),
                ]),
                const SizedBox(height: 32),
                Text('What are you looking for?', style: AppTypography.headlineLg),
                const SizedBox(height: 8),
                Text('We use this to find the best matches for you.', style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant)),
                const SizedBox(height: 24),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      // Age Range
                      _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('AGE RANGE', style: AppTypography.labelBold.copyWith(color: AppColors.onSurfaceVariant)),
                          Text('${_ageRange.start.round()} - ${_ageRange.end.round()}', style: AppTypography.labelMd.copyWith(color: AppColors.primary)),
                        ]),
                        const SizedBox(height: 8),
                        SliderTheme(
                          data: SliderThemeData(activeTrackColor: AppColors.primary, inactiveTrackColor: AppColors.surfaceContainerHigh, thumbColor: AppColors.primary, overlayColor: AppColors.primary.withValues(alpha: 0.1), trackHeight: 3),
                          child: RangeSlider(values: _ageRange, min: 18, max: 60, divisions: 42, onChanged: (v) => setState(() => _ageRange = v)),
                        ),
                      ])),
                      const SizedBox(height: 16),

                      // Faith Importance
                      _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [const Icon(Icons.church_outlined, size: 18, color: AppColors.onSurfaceVariant), const SizedBox(width: 8), Text('IMPORTANCE OF FAITH', style: AppTypography.labelBold.copyWith(color: AppColors.onSurfaceVariant))]),
                        const SizedBox(height: 12),
                        Row(children: ['not_important', 'somewhat', 'very'].map((v) {
                          final labels = {'not_important': 'Not\nImportant', 'somewhat': 'Somewhat', 'very': 'Very'};
                          return Expanded(child: GestureDetector(
                            onTap: () => setState(() => _faithImportance = v),
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(color: _faithImportance == v ? AppColors.primaryContainer : AppColors.surfaceContainerLow, borderRadius: BorderRadius.circular(12)),
                              child: Center(child: Text(labels[v]!, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _faithImportance == v ? AppColors.onPrimary : AppColors.onSurface))),
                            ),
                          ));
                        }).toList()),
                      ])),
                      const SizedBox(height: 16),

                      // Wants Children
                      _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [const Icon(Icons.child_care_outlined, size: 18, color: AppColors.onSurfaceVariant), const SizedBox(width: 8), Text('WANTS CHILDREN', style: AppTypography.labelBold.copyWith(color: AppColors.onSurfaceVariant))]),
                        const SizedBox(height: 12),
                        ...['yes', 'no', 'open_to_it'].map((v) {
                          final labels = {'yes': 'Yes', 'no': 'No', 'open_to_it': 'Open to it'};
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: GestureDetector(
                              onTap: () => setState(() => _wantsChildren = v),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: _wantsChildren == v ? AppColors.primary : AppColors.outlineVariant.withValues(alpha: 0.3), width: _wantsChildren == v ? 2 : 1)),
                                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                  Text(labels[v]!, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                                  if (_wantsChildren == v) const Icon(Icons.radio_button_checked, color: AppColors.primary, size: 22) else Icon(Icons.radio_button_off, color: AppColors.outlineVariant, size: 22),
                                ]),
                              ),
                            ),
                          );
                        }),
                      ])),
                      const SizedBox(height: 16),

                      // Relationship Goals
                      _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [const Icon(Icons.favorite_outline, size: 18, color: AppColors.onSurfaceVariant), const SizedBox(width: 8), Text('RELATIONSHIP GOALS', style: AppTypography.labelBold.copyWith(color: AppColors.onSurfaceVariant))]),
                        const SizedBox(height: 4),
                        Text('Select all that apply', style: AppTypography.bodySm.copyWith(color: AppColors.outline)),
                        const SizedBox(height: 12),
                        Wrap(spacing: 8, runSpacing: 8, children: {'marriage': 'Marriage', 'long_term': 'Long-term relationship', 'short_term': 'Short-term relationship', 'figuring_it_out': 'Figuring it out'}.entries.map((e) {
                          final sel = _prefGoals.contains(e.key);
                          return GestureDetector(
                            onTap: () => setState(() { if (sel) { _prefGoals.remove(e.key); } else { _prefGoals.add(e.key); } }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(color: sel ? AppColors.primaryFixed : AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(50), border: Border.all(color: sel ? AppColors.primary : AppColors.outlineVariant.withValues(alpha: 0.5))),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                if (sel) ...[const Icon(Icons.check_circle, size: 16, color: AppColors.primary), const SizedBox(width: 6)],
                                Text(e.value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: sel ? AppColors.primary : AppColors.onSurface)),
                              ]),
                            ),
                          );
                        }).toList()),
                      ])),
                      const SizedBox(height: 16),

                      // Dealbreakers
                      _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [const Icon(Icons.block_outlined, size: 18, color: AppColors.onSurfaceVariant), const SizedBox(width: 8), Text('DEALBREAKERS', style: AppTypography.labelBold.copyWith(color: AppColors.onSurfaceVariant))]),
                        const SizedBox(height: 16),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Smoking', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)), Text('Hide profiles that smoke', style: AppTypography.bodySm.copyWith(color: AppColors.outline))]),
                          Switch(value: _smokingDealbreaker, onChanged: (v) => setState(() => _smokingDealbreaker = v)),
                        ]),
                        const Divider(),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Drinking', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)), Text('Hide profiles that drink often', style: AppTypography.bodySm.copyWith(color: AppColors.outline))]),
                          Switch(value: _drinkingDealbreaker, onChanged: (v) => setState(() => _drinkingDealbreaker = v)),
                        ]),
                      ])),
                      const SizedBox(height: 24),
                    ]),
                  ),
                ),
                AppButton(label: 'Save Preferences', onPressed: _save),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(16), boxShadow: AppColors.softGlow),
    child: child,
  );
}
