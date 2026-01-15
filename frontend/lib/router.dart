import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:twitter_clone/features/notifications/pages/notifications_page.dart';
import 'features/auth/presentation/pages/splash_page.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/register_page.dart';
import 'features/auth/providers/auth_provider.dart';
import 'core/widgets/main_scaffold.dart';
import 'features/posts/presentation/pages/create_post_page.dart';
import 'features/posts/presentation/pages/post_detail_wrapper_page.dart';
import 'features/user/presentation/pages/user_profile_page.dart';
import 'features/search/presentation/pages/hashtag_page.dart';
import 'features/moderation/pages/blocked_users_page.dart';
import 'features/moderation/pages/muted_users_page.dart';
import 'features/moderation/pages/my_reports_page.dart';
import 'features/settings/presentation/pages/settings_page.dart';
import 'features/settings/presentation/pages/moderation_settings_page.dart';
import 'features/settings/presentation/pages/about_page.dart';
import 'features/settings/presentation/pages/linked_accounts_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (BuildContext context, GoRouterState state) {
      final isAuthenticated = authState.isAuthenticated;
      final isLoading = authState.isLoading;
      final currentLocation = state.uri.path;

      // If still loading, stay on splash
      if (isLoading) {
        return currentLocation == '/' ? null : '/';
      }

      // If not loading anymore and on splash, redirect based on auth status
      if (currentLocation == '/' && !isLoading) {
        return isAuthenticated ? '/home' : '/login';
      }

      // Public routes that don't need authentication
      final publicRoutes = ['/login', '/register'];
      final isPublicRoute = publicRoutes.contains(currentLocation);

      // If authenticated and trying to access login/register, redirect to home
      if (isAuthenticated && isPublicRoute) {
        return '/home';
      }

      // If not authenticated and trying to access protected route, redirect to login
      if (!isAuthenticated && !isPublicRoute) {
        return '/login';
      }

      // Allow navigation
      return null;
    },
    refreshListenable: _GoRouterRefreshStream(ref, authProvider),
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      // Main scaffold with bottom navigation
      GoRoute(
        path: '/home',
        builder: (context, state) => const MainScaffold(initialIndex: 0),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const MainScaffold(initialIndex: 1),
      ),
      GoRoute(
        path: '/messages',
        builder: (context, state) => const MainScaffold(initialIndex: 2),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const MainScaffold(initialIndex: 3),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const MainScaffold(initialIndex: 4),
      ),
      // Standalone pages (without bottom nav)
      GoRoute(
        path: '/create-post',
        builder: (context, state) => const CreatePostPage(),
      ),
      GoRoute(
        path: '/profile/:username',
        builder: (context, state) {
          final username = state.pathParameters['username']!;
          return UserProfilePage(username: username);
        },
      ),
      GoRoute(
        path: '/hashtag/:tag',
        builder: (context, state) {
          final tag = state.pathParameters['tag']!;
          return HashtagPage(hashtag: tag);
        },
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/posts/:id',
        builder: (context, state) {
          final postId = state.pathParameters['id']!;
          return PostDetailWrapperPage(postId: postId);
        },
      ),
      // Moderation pages (legacy paths, redirected from Settings now)
      GoRoute(
        path: '/blocked-users',
        builder: (context, state) => const BlockedUsersPage(),
      ),
      GoRoute(
        path: '/muted-users',
        builder: (context, state) => const MutedUsersPage(),
      ),
      GoRoute(
        path: '/moderation/blocked-users',
        builder: (context, state) => const BlockedUsersPage(),
      ),
      GoRoute(
        path: '/moderation/muted-users',
        builder: (context, state) => const MutedUsersPage(),
      ),
      GoRoute(
        path: '/moderation/my-reports',
        builder: (context, state) => const MyReportsPage(),
      ),
      // Settings pages
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/settings/moderation',
        builder: (context, state) => const ModerationSettingsPage(),
      ),
      GoRoute(
        path: '/settings/linked-accounts',
        builder: (context, state) => const LinkedAccountsPage(),
      ),
      GoRoute(
        path: '/settings/about',
        builder: (context, state) => const AboutPage(),
      ),
    ],
  );
});

// Helper class to make GoRouter refresh when authProvider changes
class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(this.ref, this.provider) {
    ref.listen(provider, (_, __) {
      notifyListeners();
    });
  }

  final Ref ref;
  final NotifierProvider<AuthNotifier, AuthState> provider;
}
