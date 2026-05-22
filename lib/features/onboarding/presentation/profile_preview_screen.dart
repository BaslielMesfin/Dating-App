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

/// Screen 10: Profile Preview — shows profile as others will see it.
/// Activates the profile on "Looks Good!" press.
class ProfilePreviewScreen extends ConsumerStatefulWidget {
  const ProfilePreviewScreen({super.key});
  @override
  ConsumerState<ProfilePreviewScreen> createState() => _State();
}

class _State extends ConsumerState<ProfilePreviewScreen> {
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _photos = [];
  bool _loading = true;
  bool _activating = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final uid = ref.read(currentUserProvider)?.id;
      if (uid == null) return;
      final repo = ref.read(profileRepositoryProvider);
      final photoRepo = ref.read(photoRepositoryProvider);
      final profile = await repo.getProfile(uid);
      final photos = await photoRepo.getPhotos(uid);
      if (mounted) setState(() { _profile = profile; _photos = photos; _loading = false; });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  int _calcAge(String? dob) {
    if (dob == null) return 0;
    final bd = DateTime.tryParse(dob);
    if (bd == null) return 0;
    final now = DateTime.now();
    int age = now.year - bd.year;
    if (now.month < bd.month || (now.month == bd.month && now.day < bd.day)) age--;
    return age;
  }

  Future<void> _activate() async {
    setState(() => _activating = true);
    try {
      final uid = ref.read(currentUserProvider)?.id;
      if (uid == null) throw Exception('Not authenticated');
      final repo = ref.read(profileRepositoryProvider);
      await repo.updateProfile(uid, {'is_active': true});
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _activating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: LoadingOverlay(
        isLoading: _activating,
        message: 'Activating your profile...',
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(children: [
                        GestureDetector(onTap: () => context.go('/onboarding/photos'), child: const Icon(Icons.arrow_back)),
                        const SizedBox(width: 16),
                        const Expanded(child: ProgressBar(currentStep: 8, totalSteps: 8)),
                      ]),
                    ),
                    const SizedBox(height: 20),
                    Text('Preview your profile', style: AppTypography.headlineLg),
                    const SizedBox(height: 4),
                    Text("Here's how others will see you.", style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant)),
                    const SizedBox(height: 20),

                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          // Hero photo
                          if (_photos.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Stack(children: [
                                AspectRatio(
                                  aspectRatio: 0.75,
                                  child: Container(
                                    color: AppColors.surfaceContainerHigh,
                                    child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                                      const Icon(Icons.photo_outlined, size: 48, color: AppColors.outline),
                                      const SizedBox(height: 8),
                                      Text('Photo uploaded ✓', style: TextStyle(color: AppColors.outline)),
                                    ])),
                                  ),
                                ),
                                Positioned(bottom: 0, left: 0, right: 0, child: Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black.withValues(alpha: 0.7), Colors.transparent])),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text('${_profile?['name'] ?? 'You'}, ${_calcAge(_profile?['date_of_birth'])}', style: AppTypography.headlineLg.copyWith(color: Colors.white)),
                                    const SizedBox(height: 4),
                                    Row(children: [
                                      const Icon(Icons.location_on_outlined, size: 16, color: Colors.white70),
                                      const SizedBox(width: 4),
                                      Text('${_profile?['city'] ?? ''}, ${_profile?['country'] ?? ''}', style: AppTypography.bodySm.copyWith(color: Colors.white70)),
                                    ]),
                                  ]),
                                )),
                              ]),
                            ),
                          const SizedBox(height: 20),

                          // Personality type card
                          if (_profile?['personality_type'] != null)
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(color: AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(16), boxShadow: AppColors.softGlow),
                              child: Row(children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(50)),
                                  child: Text(_profile!['personality_type'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16, letterSpacing: 2)),
                                ),
                                const SizedBox(width: 16),
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('Your Personality', style: AppTypography.labelMd),
                                  const SizedBox(height: 2),
                                  Text('Dating DNA type', style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant)),
                                ])),
                              ]),
                            ),
                          const SizedBox(height: 20),

                          // Relationship goal
                          if (_profile?['relationship_goal'] != null)
                            _infoRow(Icons.favorite_outline, 'Looking for', _formatGoal(_profile!['relationship_goal'])),
                          const SizedBox(height: 12),

                          // Location status
                          if (_profile?['location_status'] != null)
                            _infoRow(Icons.explore_outlined, 'Lifestyle', _formatStatus(_profile!['location_status'])),
                          const SizedBox(height: 32),
                        ]),
                      ),
                    ),

                    // Bottom buttons
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: Column(children: [
                        AppButton(label: "Looks Good! Let's Go", trailingIcon: Icons.rocket_launch_outlined, onPressed: _activate),
                        const SizedBox(height: 12),
                        AppButton.secondary(label: 'Edit My Profile', onPressed: () => context.go('/onboarding/basic-info')),
                      ]),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surfaceContainerLowest, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: AppTypography.labelSm.copyWith(color: AppColors.outline)),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        ]),
      ]),
    );
  }

  String _formatGoal(String g) => switch (g) { 'serious' => 'Serious relationship', 'open_to_marriage' => 'Open to marriage', 'friendship_first' => 'Friendship first', 'figuring_it_out' => 'Still figuring it out', _ => g };
  String _formatStatus(String s) => switch (s) { 'based_here' => 'Based here', 'moving_around' => 'Moving around', 'open_to_relocate' => 'Open to relocate', _ => s };
}
