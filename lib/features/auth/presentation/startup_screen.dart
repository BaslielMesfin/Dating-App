import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/loading_overlay.dart';

class StartupScreen extends ConsumerStatefulWidget {
  const StartupScreen({super.key});

  @override
  ConsumerState<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends ConsumerState<StartupScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkStatus();
    });
  }

  Future<void> _checkStatus() async {
    try {
      final session = Supabase.instance.client.auth.currentSession;
      if (session == null) {
        if (mounted) context.go('/welcome');
        return;
      }

      // Check profile status
      final response = await Supabase.instance.client
          .from('profiles')
          .select('is_active')
          .eq('id', session.user.id)
          .maybeSingle();

      if (mounted) {
        if (response != null && response['is_active'] == true) {
          context.go('/home');
        } else {
          context.go('/onboarding/basic-info');
        }
      }
    } catch (e) {
      // On error (e.g., no internet, or row doesn't exist yet),
      // default to onboarding so they can try saving again.
      if (mounted) {
        context.go('/onboarding/basic-info');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.surface,
      body: LoadingOverlay(
        isLoading: true,
        child: SizedBox.expand(),
      ),
    );
  }
}
