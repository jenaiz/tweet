import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/search_model.dart';
import '../services/search_service.dart';
import '../core/services/api_service.dart';

// Search service provider
final searchServiceProvider = Provider<SearchService>((ref) {
  final apiService = ApiService();
  return SearchService(apiService.dio);
});

// Global search provider
final globalSearchProvider = FutureProvider.family<SearchResults, String>((
  ref,
  query,
) async {
  if (query.isEmpty) {
    return SearchResults(totalResults: 0, posts: [], users: [], hashtags: []);
  }
  final searchService = ref.watch(searchServiceProvider);
  return await searchService.search(query);
});

// Post search provider with pagination
final postSearchProvider =
    FutureProvider.family<PostSearchResults, Map<String, dynamic>>((
      ref,
      params,
    ) async {
      final query = params['query'] as String;
      final page = params['page'] as int? ?? 1;

      if (query.isEmpty) {
        return PostSearchResults(posts: [], total: 0, hasMore: false);
      }

      final searchService = ref.watch(searchServiceProvider);
      return await searchService.searchPosts(query, page: page);
    });

// User search provider with pagination
final userSearchProvider =
    FutureProvider.family<UserSearchResults, Map<String, dynamic>>((
      ref,
      params,
    ) async {
      final query = params['query'] as String;
      final page = params['page'] as int? ?? 1;

      if (query.isEmpty) {
        return UserSearchResults(users: [], total: 0, hasMore: false);
      }

      final searchService = ref.watch(searchServiceProvider);
      return await searchService.searchUsers(query, page: page);
    });

// Hashtag search provider with pagination
final hashtagSearchProvider =
    FutureProvider.family<HashtagSearchResults, Map<String, dynamic>>((
      ref,
      params,
    ) async {
      final query = params['query'] as String;
      final page = params['page'] as int? ?? 1;

      if (query.isEmpty) {
        return HashtagSearchResults(hashtags: [], total: 0, hasMore: false);
      }

      final searchService = ref.watch(searchServiceProvider);
      return await searchService.searchHashtags(query, page: page);
    });

// Trending hashtags provider
final trendingHashtagsProvider = FutureProvider<TrendingHashtags>((ref) async {
  final searchService = ref.watch(searchServiceProvider);
  return await searchService.getTrendingHashtags();
});

// Trending posts provider
final trendingPostsProvider = FutureProvider<TrendingPosts>((ref) async {
  final searchService = ref.watch(searchServiceProvider);
  return await searchService.getTrendingPosts();
});

// Search query notifier
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) {
    state = query;
  }
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

// Search tab index notifier
class SearchTabIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) {
    state = index;
  }
}

final searchTabIndexProvider = NotifierProvider<SearchTabIndexNotifier, int>(
  SearchTabIndexNotifier.new,
);
