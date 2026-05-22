import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/image_utils.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/loading_overlay.dart';
import '../../../shared/widgets/progress_bar.dart';
import '../providers/onboarding_provider.dart';
import '../../auth/providers/auth_provider.dart';

/// Screen 9: Photo Upload — 1 primary + up to 4 additional.
/// Self-designed matching Ethereal Essence theme.
class PhotoUploadScreen extends ConsumerStatefulWidget {
  const PhotoUploadScreen({super.key});
  @override
  ConsumerState<PhotoUploadScreen> createState() => _State();
}

class _State extends ConsumerState<PhotoUploadScreen> {
  final List<File?> _photos = List.filled(5, null);
  bool _loading = false;
  String? _uploadStatus;

  bool get _isValid => _photos[0] != null;

  Future<void> _pickPhoto(int index) async {
    final source = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.surfaceContainerHigh, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Text('Add Photo', style: AppTypography.headlineLgMobile),
            const SizedBox(height: 24),
            ListTile(leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary), title: const Text('Choose from Gallery'), onTap: () => Navigator.pop(ctx, 'gallery')),
            ListTile(leading: const Icon(Icons.camera_alt_outlined, color: AppColors.primary), title: const Text('Take a Photo'), onTap: () => Navigator.pop(ctx, 'camera')),
          ]),
        ),
      ),
    );
    if (source == null) return;

    final file = source == 'gallery' ? await ImageUtils.pickFromGallery() : await ImageUtils.pickFromCamera();
    if (file != null) setState(() => _photos[index] = file);
  }

  Future<void> _upload() async {
    if (!_isValid) return;
    setState(() { _loading = true; _uploadStatus = 'Uploading photos...'; });
    try {
      final uid = ref.read(currentUserProvider)?.id;
      if (uid == null) throw Exception('Not authenticated');
      final repo = ref.read(photoRepositoryProvider);
      for (int i = 0; i < _photos.length; i++) {
        if (_photos[i] != null) {
          setState(() => _uploadStatus = 'Uploading photo ${i + 1}...');
          await repo.uploadPhoto(userId: uid, file: _photos[i]!, isPrimary: i == 0, displayOrder: i);
        }
      }
      if (mounted) context.go('/onboarding/preview');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload error: $e')));
    } finally {
      if (mounted) setState(() { _loading = false; _uploadStatus = null; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: LoadingOverlay(
        isLoading: _loading,
        message: _uploadStatus,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Row(children: [
                  GestureDetector(onTap: () => context.go('/onboarding/partner-preferences'), child: const Icon(Icons.arrow_back)),
                  const SizedBox(width: 16),
                  const Expanded(child: ProgressBar(currentStep: 7, totalSteps: 8)),
                ]),
                const SizedBox(height: 32),
                Text('Add your photos', style: AppTypography.headlineLg),
                const SizedBox(height: 8),
                Text('Add your best photos. The first one will be your main profile photo.', style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant)),
                const SizedBox(height: 32),

                // Photo grid
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.75),
                    itemCount: 5,
                    itemBuilder: (ctx, i) => _PhotoSlot(index: i, file: _photos[i], isPrimary: i == 0, onTap: () => _pickPhoto(i), onRemove: () => setState(() => _photos[i] = null)),
                  ),
                ),

                AppButton(label: 'Continue', trailingIcon: Icons.arrow_forward, onPressed: _isValid ? _upload : null),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoSlot extends StatelessWidget {
  final int index;
  final File? file;
  final bool isPrimary;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  const _PhotoSlot({required this.index, this.file, required this.isPrimary, required this.onTap, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    if (file != null) {
      return Stack(children: [
        ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(file!, fit: BoxFit.cover, width: double.infinity, height: double.infinity)),
        if (isPrimary) Positioned(top: 8, left: 8, child: Container(width: 24, height: 24, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle), child: const Center(child: Text('1', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))))),
        Positioned(bottom: 8, right: 8, child: GestureDetector(onTap: onRemove, child: Container(width: 28, height: 28, decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.9), shape: BoxShape.circle), child: const Icon(Icons.close, size: 16, color: Colors.white)))),
      ]);
    }
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.outlineVariant, width: 1.5, strokeAlign: BorderSide.strokeAlignCenter), color: AppColors.surfaceContainerLow),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.add_photo_alternate_outlined, size: 32, color: AppColors.outline),
          const SizedBox(height: 8),
          Text(isPrimary ? 'Primary' : 'Add', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.outline)),
        ]),
      ),
    );
  }
}
