import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_button.dart';

/// Screen 1: Welcome / Splash screen.
/// Matches Figma: ethereal pink gradient background, centered logo,
/// "Create Account" gradient button, "Sign In" outline button.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color(0xFFFCF9F8),
              Color(0xFFFFF0F2),
              Color(0xFFFCF9F8),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // ── Top spacer ──
                const Spacer(flex: 2),

                // ── Logo + Brand ──
                _buildBrandIdentity(),

                const Spacer(flex: 3),

                // ── Action Buttons ──
                _buildActions(context),

                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandIdentity() {
    return Column(
      children: [
        // Logo icon
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryContainer.withValues(alpha: 0.15),
                blurRadius: 40,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Glass overlay
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  color: Colors.white.withValues(alpha: 0.2),
                ),
              ),
              const Icon(
                Icons.favorite_outline_rounded,
                size: 48,
                color: AppColors.onPrimary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // App name
        Text(
          'Nectar',
          style: AppTypography.headlineXl.copyWith(
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 12),

        // Tagline
        Text(
          'Connections with heart and soul',
          style: AppTypography.bodyLg.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    return Column(
      children: [
        AppButton(
          label: 'Create Account',
          trailingIcon: Icons.arrow_forward,
          onPressed: () => context.go('/sign-up'),
        ),
        const SizedBox(height: 12),
        AppButton.secondary(
          label: 'Sign In',
          onPressed: () => context.go('/sign-up'),
        ),
        const SizedBox(height: 20),
        Text(
          'By continuing, you agree to our Terms of Service and Privacy Policy.',
          style: AppTypography.labelSm.copyWith(
            color: AppColors.outline,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
