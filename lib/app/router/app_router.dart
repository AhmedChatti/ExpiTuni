import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/profile_setup_local_provider.dart';
import '../../core/providers/user_profile_provider.dart';
import '../../features/admin_dashboard/presentation/screens/admin_dashboard_screen.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/profile_setup_screen.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/moderation/presentation/screens/moderation_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/place_details/presentation/screens/place_detail_screen.dart';
import '../../features/search/presentation/screens/category_browse_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/submissions/presentation/screens/submit_place_screen.dart';
import 'main_shell.dart';

/// Route path constants.
abstract final class AppRoutes {
  static const onboarding = '/onboarding';
  static const signIn = '/sign-in';
  static const profileSetup = '/profile-setup';
  static const home = '/';
  static const search = '/search';
  static const category = '/category/:id';
  static const place = '/place/:id';
  static const submitPlace = '/submit-place';
  static const notifications = '/notifications';
  static const admin = '/admin';
  static const adminModeration = '/admin/moderation';
}

/// Provides the configured [GoRouter].
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final onboardingCompleted = ref.watch(onboardingCompletedProvider);
  final userProfile = ref.watch(userProfileProvider);
  final profileSetupLocal = ref.watch(profileSetupLocalProvider);

  // Keep local flag in sync when Firestore already has a completed profile.
  ref.listen(userProfileProvider, (previous, next) {
    final complete = next.valueOrNull?.profileSetupComplete ?? false;
    if (complete) {
      ref.read(profileSetupLocalProvider.notifier).syncFromRemote(true);
    }
  });

  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final isOnboarding = loc == AppRoutes.onboarding;
      final isSignIn = loc == AppRoutes.signIn;
      final isProfileSetup = loc == AppRoutes.profileSetup;
      final onboardingDone = onboardingCompleted.valueOrNull ?? false;

      if (!onboardingDone && !isOnboarding) return AppRoutes.onboarding;
      if (onboardingDone && isOnboarding) return AppRoutes.home;

      final isLoggedIn = authState.valueOrNull != null;
      final isAdmin = authState.valueOrNull?.isAdmin ?? false;
      final setupComplete =
          profileSetupLocal || (userProfile.valueOrNull?.profileSetupComplete ?? false);

      if (isLoggedIn && (loc == AppRoutes.admin || loc == AppRoutes.adminModeration) && !isAdmin) {
        return AppRoutes.home;
      }

      if (isLoggedIn && isSignIn) {
        return setupComplete ? AppRoutes.home : AppRoutes.profileSetup;
      }

      if (isLoggedIn) {
        if (!setupComplete && !isProfileSetup) return AppRoutes.profileSetup;
        if (setupComplete && isProfileSetup) return AppRoutes.home;
      } else if (isProfileSetup) {
        return AppRoutes.signIn;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => OnboardingScreen(
          onComplete: () async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool('onboarding_completed', true);
            ref.invalidate(onboardingCompletedProvider);
            if (context.mounted) context.go(AppRoutes.home);
          },
        ),
      ),
      GoRoute(path: AppRoutes.signIn, builder: (_, __) => const SignInScreen()),
      GoRoute(path: AppRoutes.profileSetup, builder: (_, __) => const ProfileSetupScreen()),
      GoRoute(path: AppRoutes.home, builder: (_, __) => const MainShell()),
      GoRoute(path: AppRoutes.search, builder: (_, __) => const SearchScreen()),
      GoRoute(
        path: AppRoutes.category,
        builder: (_, state) => CategoryBrowseScreen(
          categoryId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.place,
        builder: (_, state) => PlaceDetailScreen(placeId: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.submitPlace, builder: (_, __) => const SubmitPlaceScreen()),
      GoRoute(path: AppRoutes.notifications, builder: (_, __) => const NotificationsScreen()),
      GoRoute(path: AppRoutes.admin, builder: (_, __) => const AdminDashboardScreen()),
      GoRoute(path: AppRoutes.adminModeration, builder: (_, __) => const ModerationScreen()),
    ],
  );
});

final onboardingCompletedProvider = FutureProvider<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('onboarding_completed') ?? false;
});
