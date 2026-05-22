import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../providers/auth_provider.dart';

/// Screen 2: Sign Up / Sign In screen.
/// Matches Figma: white card on pink background, email + password fields,
/// "CONTINUE" button, sign in toggle.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isSignIn = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authRepo = ref.read(authRepositoryProvider);

      if (_isSignIn) {
        await authRepo.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        await authRepo.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }

      // GoRouter redirect will handle navigation
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceAll('Exception: ', ''),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF0F2),
              Color(0xFFFCF9F8),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── App Bar ──
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.go('/'),
                      child: const Icon(Icons.arrow_back,
                          color: AppColors.onSurface),
                    ),
                    const Spacer(),
                    Text(
                      'Nectar',
                      style: AppTypography.headlineLgMobile.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 24), // Balance
                  ],
                ),
              ),

              // ── Form Card ──
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: AppColors.softGlow,
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Center(
                                child: Text(
                                  _isSignIn
                                      ? 'Welcome back'
                                      : 'Create your account',
                                  style: AppTypography.headlineLg.copyWith(
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Center(
                                child: Text(
                                  _isSignIn
                                      ? 'Sign in to continue.'
                                      : 'Step into a space for intentional connection.',
                                  style: AppTypography.bodyMd.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 32),

                              // Email
                              AppTextField(
                                controller: _emailController,
                                labelText: 'Email Address',
                                hintText: 'hello@example.com',
                                prefixIcon: Icons.mail_outline_rounded,
                                keyboardType: TextInputType.emailAddress,
                                validator: Validators.email,
                              ),
                              const SizedBox(height: 20),

                              // Password
                              AppTextField(
                                controller: _passwordController,
                                labelText: 'Password',
                                hintText: 'Min. 8 characters',
                                prefixIcon: Icons.lock_outline_rounded,
                                obscureText: _obscurePassword,
                                validator: Validators.password,
                                suffixIcon: GestureDetector(
                                  onTap: () => setState(
                                      () => _obscurePassword = !_obscurePassword),
                                  child: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    size: 22,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 32),

                              // Submit Button
                              AppButton(
                                label: 'CONTINUE',
                                trailingIcon: Icons.arrow_forward,
                                isLoading: _isLoading,
                                onPressed: _isLoading ? null : _submit,
                              ),
                              const SizedBox(height: 24),

                              // Toggle Sign In / Sign Up
                              Center(
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _isSignIn = !_isSignIn),
                                  child: RichText(
                                    text: TextSpan(
                                      style: AppTypography.bodySm.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: _isSignIn
                                              ? "Don't have an account?  "
                                              : 'Already have an account?  ',
                                        ),
                                        TextSpan(
                                          text: _isSignIn
                                              ? 'SIGN UP'
                                              : 'SIGN IN',
                                          style: AppTypography.labelMd.copyWith(
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
