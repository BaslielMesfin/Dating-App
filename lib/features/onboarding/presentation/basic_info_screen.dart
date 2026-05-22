import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/loading_overlay.dart';
import '../../../shared/widgets/progress_bar.dart';
import '../providers/onboarding_provider.dart';
import '../../auth/providers/auth_provider.dart';

/// Screen 3: Basic Info — name, date of birth, gender.
/// Self-designed to match the Ethereal Essence design system.
class BasicInfoScreen extends ConsumerStatefulWidget {
  const BasicInfoScreen({super.key});

  @override
  ConsumerState<BasicInfoScreen> createState() => _BasicInfoScreenState();
}

class _BasicInfoScreenState extends ConsumerState<BasicInfoScreen> {
  final _nameController = TextEditingController();
  DateTime? _dateOfBirth;
  String? _gender;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _nameController.text.trim().length >= 2 &&
      _dateOfBirth != null &&
      Validators.dateOfBirth(_dateOfBirth) == null &&
      _gender != null;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25),
      firstDate: DateTime(now.year - 100),
      lastDate: DateTime(now.year - 18),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.onPrimary,
              surface: AppColors.surface,
              onSurface: AppColors.onSurface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _dateOfBirth = picked);
    }
  }

  Future<void> _save() async {
    if (!_isValid) return;
    setState(() => _isLoading = true);

    try {
      final userId = ref.read(currentUserProvider)?.id;
      if (userId == null) throw Exception('Not authenticated');

      final repo = ref.read(profileRepositoryProvider);
      await repo.updateProfile(userId, {
        'full_name': _nameController.text.trim(),
        'date_of_birth': _dateOfBirth!.toIso8601String().split('T').first,
        'gender': _gender,
      });

      if (mounted) context.go('/onboarding/location');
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
                // Back + Progress
                Row(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        await Supabase.instance.client.auth.signOut();
                        if (context.mounted) context.go('/welcome');
                      },
                      child: const Icon(Icons.arrow_back, color: AppColors.onSurface),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: ProgressBar(currentStep: 1, totalSteps: 8),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 16),
                            // Title
                            Text(
                              'Tell us about you',
                              style: AppTypography.headlineLg,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'This helps us personalize your experience.',
                              style: AppTypography.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Name
                            AppTextField(
                              controller: _nameController,
                              labelText: 'Your Name',
                              hintText: 'e.g. Sara',
                              prefixIcon: Icons.person_outline_rounded,
                              textCapitalization: TextCapitalization.words,
                              validator: Validators.name,
                              onChanged: (_) => setState(() {}),
                            ),
                            const SizedBox(height: 24),

                            // Date of Birth
                            AppTextField(
                              labelText: 'Date of Birth',
                              hintText: 'Select your birthday',
                              prefixIcon: Icons.cake_outlined,
                              readOnly: true,
                              onTap: _pickDate,
                              controller: TextEditingController(
                                text: _dateOfBirth != null
                                    ? DateFormat('MMMM d, yyyy').format(_dateOfBirth!)
                                    : '',
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Gender
                            Text(
                              'GENDER',
                              style: AppTypography.labelBold.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _GenderCard(
                                    label: 'Male',
                                    icon: Icons.male_rounded,
                                    isSelected: _gender == 'male',
                                    onTap: () => setState(() => _gender = 'male'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _GenderCard(
                                    label: 'Female',
                                    icon: Icons.female_rounded,
                                    isSelected: _gender == 'female',
                                    onTap: () => setState(() => _gender = 'female'),
                                  ),
                                ),
                              ],
                            ),

                            const Spacer(),
                            const SizedBox(height: 24),

                            // Continue Button
                            AppButton(
                              label: 'Continue',
                              trailingIcon: Icons.arrow_forward,
                              onPressed: _isValid ? _save : null,
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenderCard({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.outlineVariant.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.primary : AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
