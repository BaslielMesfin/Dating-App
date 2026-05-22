import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/auth/presentation/sign_up_screen.dart';
import '../../features/onboarding/presentation/basic_info_screen.dart';
import '../../features/onboarding/presentation/location_screen.dart';
import '../../features/onboarding/presentation/relationship_goal_screen.dart';
import '../../features/onboarding/presentation/personality_quiz_screen.dart';
import '../../features/onboarding/presentation/hobbies_interests_screen.dart';
import '../../features/onboarding/presentation/partner_preferences_screen.dart';
import '../../features/onboarding/presentation/photo_upload_screen.dart';
import '../../features/onboarding/presentation/profile_preview_screen.dart';
import '../../features/auth/presentation/startup_screen.dart';

/// Notifier that bridges Supabase auth state changes to GoRouter's
/// refreshListenable mechanism.
class AuthChangeNotifier extends ChangeNotifier {
  late final StreamSubscription<AuthState> _subscription;

  AuthChangeNotifier() {
    _subscription =
        Supabase.instance.client.auth.onAuthStateChange.listen((event) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Provider for the GoRouter instance.
final routerProvider = Provider<GoRouter>((ref) {
  final authNotifier = AuthChangeNotifier();
  ref.onDispose(() => authNotifier.dispose());

  return GoRouter(
    initialLocation: '/',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final session = Supabase.instance.client.auth.currentSession;
      final isAuthenticated = session != null;
      final currentPath = state.uri.path;

      // Public routes that don't require auth
      final publicRoutes = ['/welcome', '/sign-up'];
      final isOnPublicRoute = publicRoutes.contains(currentPath);

      // If not authenticated and trying to access a protected route (anything other than / or publicRoutes)
      if (!isAuthenticated && !isOnPublicRoute && currentPath != '/') {
        return '/welcome';
      }

      // We do NOT blindly redirect authenticated users here anymore.
      // The StartupScreen at '/' handles profile completion checking.

      return null; // No redirect
    },
    routes: [
      // ── Entry Point ──
      GoRoute(
        path: '/',
        name: 'startup',
        builder: (context, state) => const StartupScreen(),
      ),

      // ── Public Routes ──
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/sign-up',
        name: 'sign-up',
        builder: (context, state) => const SignUpScreen(),
      ),

      // ── Onboarding Routes ──
      GoRoute(
        path: '/onboarding/basic-info',
        name: 'basic-info',
        builder: (context, state) => const BasicInfoScreen(),
      ),
      GoRoute(
        path: '/onboarding/location',
        name: 'location',
        builder: (context, state) => const LocationScreen(),
      ),
      GoRoute(
        path: '/onboarding/relationship-goal',
        name: 'relationship-goal',
        builder: (context, state) => const RelationshipGoalScreen(),
      ),
      GoRoute(
        path: '/onboarding/personality-quiz',
        name: 'personality-quiz',
        builder: (context, state) => const PersonalityQuizScreen(),
      ),
      GoRoute(
        path: '/onboarding/hobbies',
        name: 'hobbies',
        builder: (context, state) => const HobbiesInterestsScreen(),
      ),
      GoRoute(
        path: '/onboarding/partner-preferences',
        name: 'partner-preferences',
        builder: (context, state) => const PartnerPreferencesScreen(),
      ),
      GoRoute(
        path: '/onboarding/photos',
        name: 'photos',
        builder: (context, state) => const PhotoUploadScreen(),
      ),
      GoRoute(
        path: '/onboarding/preview',
        name: 'preview',
        builder: (context, state) => const ProfilePreviewScreen(),
      ),

      // ── Main App (placeholder for now) ──
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const Scaffold(
          body: Center(
            child: Text('Daily Matches — Coming Soon'),
          ),
        ),
      ),
    ],
  );
});
