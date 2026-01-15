import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer' as developer;
import '../../../core/models/post_model.dart';
import '../../../core/services/storage_service.dart';
import 'timeline_service.dart';

// Discover Timeline State
class DiscoverTimelineState {
  final List<PostModel> posts;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final bool hasMore;
  final int currentPage;

  DiscoverTimelineState({
    this.posts = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.hasMore = true,
    this.currentPage = 1,
  });

  DiscoverTimelineState copyWith({
    List<PostModel>? posts,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool? hasMore,
    int? currentPage,
  }) {
    return DiscoverTimelineState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

// Discover Timeline Notifier
class DiscoverTimelineNotifier extends Notifier<DiscoverTimelineState> {
  final TimelineService _timelineService = TimelineService();
  final StorageService _storageService = StorageService();
  static const String _cacheKey = 'timeline_for_you';

  @override
  DiscoverTimelineState build() {
    // Load initial timeline
    Future.microtask(() => loadTimeline());
    return DiscoverTimelineState();
  }

  // Load timeline (refresh) with cache-first approach
  Future<void> loadTimeline() async {
    developer.log(
      'Loading discover timeline',
      name: 'DiscoverTimelineNotifier.loadTimeline',
    );

    // 1. Load from cache immediately
    final cachedPosts = await _storageService.getTimelinePosts(_cacheKey);
    if (cachedPosts != null && cachedPosts.isNotEmpty) {
      developer.log(
        'Loaded ${cachedPosts.length} posts from cache',
        name: 'DiscoverTimelineNotifier.loadTimeline',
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
      final response = await _timelineService.getDiscoverTimeline(page: 1);

      developer.log(
        'Discover timeline loaded: ${response.posts.length} posts',
        name: 'DiscoverTimelineNotifier.loadTimeline',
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
        'Failed to load discover timeline from backend',
        name: 'DiscoverTimelineNotifier.loadTimeline',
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

  // Load more posts
  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;

    developer.log(
      'Loading more discover posts - page: ${state.currentPage + 1}',
      name: 'DiscoverTimelineNotifier.loadMore',
    );

    state = state.copyWith(isLoadingMore: true);

    try {
      final response = await _timelineService.getDiscoverTimeline(
        page: state.currentPage + 1,
      );

      developer.log(
        'Loaded ${response.posts.length} more discover posts',
        name: 'DiscoverTimelineNotifier.loadMore',
      );

      state = state.copyWith(
        posts: [...state.posts, ...response.posts],
        isLoadingMore: false,
        hasMore: response.hasMore,
        currentPage: state.currentPage + 1,
      );
    } catch (e, stackTrace) {
      developer.log(
        'Failed to load more discover posts',
        name: 'DiscoverTimelineNotifier.loadMore',
        error: e,
        stackTrace: stackTrace,
      );
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  // Refresh timeline
  Future<void> refresh() async {
    developer.log(
      'Refreshing discover timeline',
      name: 'DiscoverTimelineNotifier.refresh',
    );
    await loadTimeline();
  }

  // Add a new post to the timeline
  void addPost(PostModel post) {
    developer.log(
      'Adding post to discover timeline: ${post.id}',
      name: 'DiscoverTimelineNotifier.addPost',
    );
    state = state.copyWith(posts: [post, ...state.posts]);
  }

  // Update a post in the timeline
  void updatePost(PostModel updatedPost) {
    developer.log(
      'Updating post in discover timeline: ${updatedPost.id}',
      name: 'DiscoverTimelineNotifier.updatePost',
    );
    final updatedPosts = state.posts.map((post) {
      return post.id == updatedPost.id ? updatedPost : post;
    }).toList();

    state = state.copyWith(posts: updatedPosts);
  }

  // Remove a post from the timeline
  void removePost(String postId) {
    developer.log(
      'Removing post from discover timeline: $postId',
      name: 'DiscoverTimelineNotifier.removePost',
    );
    final updatedPosts = state.posts
        .where((post) => post.id != postId)
        .toList();
    state = state.copyWith(posts: updatedPosts);
  }
}

// Provider
final discoverTimelineProvider =
    NotifierProvider<DiscoverTimelineNotifier, DiscoverTimelineState>(
      DiscoverTimelineNotifier.new,
    );
