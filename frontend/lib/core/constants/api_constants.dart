class ApiConstants {
  // Base URL
  static const String baseUrl = 'http://localhost:8000/api/v1';

  // Auth Endpoints
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refreshToken = '/auth/refresh';
  static const String me = '/auth/me';

  // OAuth Endpoints
  static const String oauthProviders = '/auth/social/providers';
  static const String oauthLogin = '/auth/social/login';
  static const String oauthCallback = '/auth/social/callback';

  // Timeline endpoints
  static const String homeTimeline = '/timeline/home';
  static const String discoverTimeline = '/timeline/discover';
  static String userTimeline(String username) => '/timeline/user/$username';

  // Posts Endpoints
  static const String posts = '/posts/';
  static String postById(String id) => '/posts/$id';
  static String postReplies(String id) => '/posts/$id/replies';
  static String likePost(String id) => '/posts/$id/like';
  static String unlikePost(String id) => '/posts/$id/unlike';

  // User Endpoints
  static const String users = '/users';
  static String userByUsername(String username) => '/users/$username';
  static String userFollowers(String username) => '/social/followers/$username';
  static String userFollowing(String username) => '/social/following/$username';

  // Social Endpoints
  static String followUser(String username) => '/social/follow/$username';
  static String unfollowUser(String username) =>
      '/social/follow/$username'; // DELETE method

  // Search Endpoints
  static const String search = '/search';
  static const String searchPosts = '/search/posts';
  static const String searchUsers = '/search/users';
  static const String searchHashtags = '/search/hashtags';
  static const String trendingHashtags = '/search/trending';
  static const String trendingPosts = '/search/trending/posts';

  // Notifications Endpoints
  static const String notifications = '/notifications';
  static String markNotificationRead(String id) => '/notifications/$id/read';
  static const String markAllNotificationsRead = '/notifications/read-all';
  static const String notificationStats = '/notifications/stats';
}
