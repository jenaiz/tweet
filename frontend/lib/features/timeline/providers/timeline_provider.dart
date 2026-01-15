import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer' as developer;
import '../../../core/models/post_model.dart';
import '../../../core/services/storage_service.dart';
import 'timeline_service.dart';

// Timeline State
class TimelineState {
  final List<PostModel> posts;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final bool hasMore;
  final int currentPage;

  TimelineState({
    this.posts = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.hasMore = true,
    this.currentPage = 1,
  });

  TimelineState copyWith({
    List<PostModel>? posts,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool? hasMore,
    int? currentPage,
  }) {
    return TimelineState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

// Timeline Notifier
class TimelineNotifier extends Notifier<TimelineState> {
  final TimelineService _timelineService = TimelineService();
  final StorageService _storageService = StorageService();
  static const String _cacheKey = 'timeline_following';

  @override
  TimelineState build() {
    // Load initial timeline
    Future.microtask(() => loadTimeline());
    return TimelineState();
  }

  // Load timeline (refresh) with cache-first approach
  Future<void> loadTimeline() async {
    developer.log('Loading timeline', name: 'TimelineNotifier.loadTimeline');

    // 1. Load from cache immediately
    final cachedPosts = await _storageService.getTimelinePosts(_cacheKey);
    if (cachedPosts != null && cachedPosts.isNotEmpty) {
      developer.log(
        'Loaded ${cachedPosts.length} posts from cache',
        name: 'TimelineNotifier.loadTimeline',
      );
      final posts = cachedPosts
          .map((json) => PostModel.fromJson(json))
          .toList();
      state = state.copyWith(posts: posts, isLoading: false);
    } else {
      state = state.copyWith(isLoading: true, error: null);
    }

    // 2. Fetch fresh data from backend
    try {
      final response = await _timelineService.getHomeTimeline(page: 1);

      developer.log(
        'Timeline loaded: ${response.posts.length} posts',
        name: 'TimelineNotifier.loadTimeline',
      );

      // 3. Save to cache
      final postsJson = response.posts.map((post) => post.toJson()).toList();
      await _storageService.saveTimelinePosts(_cacheKey, postsJson);

      state = state.copyWith(
        posts: response.posts,
        isLoading: false,
        hasMore: response.hasMore,
        currentPage: 1,
      );
    } catch (e, stackTrace) {
      developer.log(
        'Failed to load timeline from backend',
        name: 'TimelineNotifier.loadTimeline',
        error: e,
        stackTrace: stackTrace,
      );

      // If we have cached data, keep it; otherwise show error
      if (cachedPosts == null || cachedPosts.isEmpty) {
        state = state.copyWith(isLoading: false, error: e.toString());
      } else {
        state = state.copyWith(isLoading: false);
      }
    }
  }

  // Load more posts (pagination)
  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) {
      developer.log(
        'Skipping loadMore - isLoadingMore: ${state.isLoadingMore}, hasMore: ${state.hasMore}',
        name: 'TimelineNotifier.loadMore',
      );
      return;
    }

    developer.log(
      'Loading more posts - page: ${state.currentPage + 1}',
      name: 'TimelineNotifier.loadMore',
    );

    state = state.copyWith(isLoadingMore: true, error: null);

    try {
      final nextPage = state.currentPage + 1;
      final response = await _timelineService.getHomeTimeline(page: nextPage);

      developer.log(
        'More posts loaded: ${response.posts.length} posts',
        name: 'TimelineNotifier.loadMore',
      );

      state = state.copyWith(
        posts: [...state.posts, ...response.posts],
        isLoadingMore: false,
        hasMore: response.hasMore,
        currentPage: nextPage,
      );
    } catch (e, stackTrace) {
      developer.log(
        'Failed to load more posts',
        name: 'TimelineNotifier.loadMore',
        error: e,
        stackTrace: stackTrace,
      );

      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  // Refresh timeline
  Future<void> refresh() async {
    developer.log('Refreshing timeline', name: 'TimelineNotifier.refresh');
    await loadTimeline();
  }

  // Update post like status (optimistic update)
  void updatePostLike(String postId, bool isLiked) {
    developer.log(
      'Updating post $postId like status to: $isLiked',
      name: 'TimelineNotifier.updatePostLike',
    );

    final updatedPosts = state.posts.map((post) {
      if (post.id == postId) {
        return post.copyWith(
          isLikedByUser: isLiked,
          likesCount: isLiked ? post.likesCount + 1 : post.likesCount - 1,
        );
      }
      return post;
    }).toList();

    state = state.copyWith(posts: updatedPosts);
  }

  // Update entire post (e.g., after reply)
  void updatePost(PostModel updatedPost) {
    developer.log(
      'Updating post ${updatedPost.id}',
      name: 'TimelineNotifier.updatePost',
    );

    final updatedPosts = state.posts.map((post) {
      if (post.id == updatedPost.id) {
        return updatedPost;
      }
      return post;
    }).toList();

    state = state.copyWith(posts: updatedPosts);
  }
}

// Provider
final timelineProvider = NotifierProvider<TimelineNotifier, TimelineState>(
  TimelineNotifier.new,
);
