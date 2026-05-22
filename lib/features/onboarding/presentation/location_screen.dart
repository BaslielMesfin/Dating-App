import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/loading_overlay.dart';
import '../../../shared/widgets/option_card.dart';
import '../../../shared/widgets/progress_bar.dart';
import '../providers/onboarding_provider.dart';
import '../../auth/providers/auth_provider.dart';

/// Screen 4: Location — city, country, lifestyle status.
/// Matches Figma location_setup design.
class LocationScreen extends ConsumerStatefulWidget {
  const LocationScreen({super.key});

  @override
  ConsumerState<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends ConsumerState<LocationScreen> {
  final _cityController = TextEditingController();
  String? _country;
  String? _locationStatus;
  bool _isLoading = false;

  static const _countries = [
    'Ethiopia', 'United States', 'United Kingdom', 'Canada', 'Germany',
    'Sweden', 'Norway', 'Netherlands', 'Australia', 'UAE', 'Saudi Arabia',
    'Kenya', 'South Africa', 'Israel', 'Italy', 'France', 'Other',
  ];

  bool get _isValid =>
      _cityController.text.trim().isNotEmpty &&
      _country != null &&
      _locationStatus != null;

  Future<void> _save() async {
    if (!_isValid) return;
    setState(() => _isLoading = true);

    try {
      final userId = ref.read(currentUserProvider)?.id;
      if (userId == null) throw Exception('Not authenticated');

      final repo = ref.read(profileRepositoryProvider);
      await repo.updateProfile(userId, {
        'city': _cityController.text.trim(),
        'country': _country,
        'location_status': _locationStatus,
      });

      if (mounted) context.go('/onboarding/relationship-goal');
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
  void dispose() {
    _cityController.dispose();
    super.dispose();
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
                      onTap: () => context.go('/onboarding/basic-info'),
                      child: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: ProgressBar(currentStep: 2, totalSteps: 8),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                Text('Where are you located?', style: AppTypography.headlineLg),
                const SizedBox(height: 8),
                Text(
                  'We use this to find compatible matches and suggest local experiences.',
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // City
                        AppTextField(
                          controller: _cityController,
                          labelText: 'City',
                          hintText: 'e.g. Addis Ababa',
                          prefixIcon: Icons.location_city_outlined,
                          textCapitalization: TextCapitalization.words,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 20),

                        // Country dropdown
                        Text(
                          'COUNTRY',
                          style: AppTypography.labelBold
                              .copyWith(color: AppColors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _country,
                              hint: Row(
                                children: [
                                  const Icon(Icons.public, size: 22,
                                      color: AppColors.outline),
                                  const SizedBox(width: 12),
                                  Text('Select a country',
                                      style: TextStyle(
                                          color: AppColors.outline,
                                          fontSize: 16)),
                                ],
                              ),
                              isExpanded: true,
                              icon: const Icon(Icons.expand_more,
                                  color: AppColors.outline),
                              items: _countries
                                  .map((c) => DropdownMenuItem(
                                      value: c, child: Text(c)))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _country = v),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Location Status
                        Text(
                          'MY LIFESTYLE',
                          style: AppTypography.labelBold
                              .copyWith(color: AppColors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 12),
                        OptionCard(
                          title: "I'm based here",
                          description:
                              'This is my primary, settled residence.',
                          icon: Icons.location_on_outlined,
                          isSelected: _locationStatus == 'based_here',
                          onTap: () =>
                              setState(() => _locationStatus = 'based_here'),
                        ),
                        const SizedBox(height: 12),
                        OptionCard(
                          title: 'I move around',
                          description:
                              'I frequently travel or split my time.',
                          icon: Icons.flight_takeoff_outlined,
                          isSelected: _locationStatus == 'moving_around',
                          onTap: () => setState(
                              () => _locationStatus = 'moving_around'),
                        ),
                        const SizedBox(height: 12),
                        OptionCard(
                          title: 'Open to relocate',
                          description:
                              'Willing to move for the right connection.',
                          icon: Icons.explore_outlined,
                          isSelected:
                              _locationStatus == 'open_to_relocate',
                          onTap: () => setState(
                              () => _locationStatus = 'open_to_relocate'),
                        ),
                      ],
                    ),
                  ),
                ),

                AppButton(
                  label: 'Continue',
                  trailingIcon: Icons.arrow_forward,
                  onPressed: _isValid ? _save : null,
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
