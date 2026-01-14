import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/auth/presentation/pages/splash_page.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/register_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/posts/presentation/pages/create_post_page.dart';
import 'features/posts/presentation/pages/post_detail_wrapper_page.dart';
import 'features/user/presentation/pages/user_profile_page.dart';
import 'features/search/presentation/pages/hashtag_page.dart';
import 'features/notifications/pages/notifications_page.dart';
import 'pages/search_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomePage()),
      GoRoute(
        path: '/create-post',
        builder: (context, state) => const CreatePostPage(),
      ),
      GoRoute(path: '/search', builder: (context, state) => const SearchPage()),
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
    ],
  );
});
