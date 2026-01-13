import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/post_model.dart';
import '../../../core/services/api_service.dart';
import '../services/hashtag_service.dart';

// Service provider
final hashtagServiceProvider = Provider<HashtagService>((ref) {
  final apiService = ApiService();
  return HashtagService(apiService.dio);
});

// State for hashtag posts
class HashtagPostsState {
  final List<PostModel> posts;
  final bool isLoading;
  final bool hasMore;
  final int currentPage;
  final String? error;
  final String? currentHashtag;

  HashtagPostsState({
    this.posts = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.currentPage = 1,
    this.error,
    this.currentHashtag,
  });

  HashtagPostsState copyWith({
    List<PostModel>? posts,
    bool? isLoading,
    bool? hasMore,
    int? currentPage,
    String? error,
    String? currentHashtag,
  }) {
    return HashtagPostsState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      error: error,
      currentHashtag: currentHashtag ?? this.currentHashtag,
    );
  }
}

// Notifier for hashtag posts
class HashtagPostsNotifier extends Notifier<HashtagPostsState> {
  @override
  HashtagPostsState build() {
    return HashtagPostsState();
  }

  Future<void> loadHashtagPosts(String hashtag, {bool refresh = false}) async {
    // If already loading or switching hashtags, return
    if (state.isLoading && !refresh) return;
    
    // If switching to a different hashtag or refreshing, reset
    if (hashtag != state.currentHashtag || refresh) {
      state = HashtagPostsState(
        isLoading: true,
        currentHashtag: hashtag,
      );
    } else {
      // Loading more of same hashtag
      if (!state.hasMore) return;
      state = state.copyWith(isLoading: true);
    }

    try {
      final service = ref.read(hashtagServiceProvider);
      final page = refresh || hashtag != state.currentHashtag 
          ? 1 
          : state.currentPage;
      
      final response = await service.getPostsByHashtag(hashtag, page: page);

      final List<PostModel> newPosts = (response['posts'] as List)
          .map((json) => PostModel.fromJson(json))
          .toList();

      final total = response['total'] as int;
      final isNewOrRefresh = refresh || hashtag != state.currentHashtag;
      final currentTotal = isNewOrRefresh
          ? newPosts.length
          : state.posts.length + newPosts.length;
      final hasMore = currentTotal < total;

      state = state.copyWith(
        posts: isNewOrRefresh ? newPosts : [...state.posts, ...newPosts],
        isLoading: false,
        hasMore: hasMore,
        currentPage: page + 1,
        currentHashtag: hashtag,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> refresh(String hashtag) => loadHashtagPosts(hashtag, refresh: true);
}

// Single provider instance
final hashtagPostsProvider = NotifierProvider<HashtagPostsNotifier, HashtagPostsState>(
  HashtagPostsNotifier.new,
);
