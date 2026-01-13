import 'dart:developer' as developer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/user_model.dart';
import '../../../core/models/post_model.dart';
import '../../timeline/providers/timeline_service.dart';
import 'user_service.dart';

// Services
final userServiceProvider = Provider<UserService>((ref) => UserService());

// User Profile State
class UserProfileState {
  final UserModel? user;
  final List<PostModel> posts;
  final bool isLoading;
  final bool isLoadingPosts;
  final String? error;
  final int currentPage;
  final bool hasMore;

  UserProfileState({
    this.user,
    this.posts = const [],
    this.isLoading = false,
    this.isLoadingPosts = false,
    this.error,
    this.currentPage = 1,
    this.hasMore = true,
  });

  UserProfileState copyWith({
    UserModel? user,
    List<PostModel>? posts,
    bool? isLoading,
    bool? isLoadingPosts,
    String? error,
    int? currentPage,
    bool? hasMore,
  }) {
    return UserProfileState(
      user: user ?? this.user,
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      isLoadingPosts: isLoadingPosts ?? this.isLoadingPosts,
      error: error,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

// User Profile Provider - takes username as parameter
class UserProfileNotifier extends Notifier<UserProfileState> {
  String? _currentUsername;
  final TimelineService _timelineService = TimelineService();

  @override
  UserProfileState build() {
    return UserProfileState();
  }

  Future<void> loadUserProfile(String username) async {
    if (_currentUsername == username && state.user != null) {
      // Already loaded this user
      return;
    }

    _currentUsername = username;
    state = state.copyWith(isLoading: true, error: null);

    try {
      final userService = ref.read(userServiceProvider);

      developer.log(
        'Loading profile for @$username',
        name: 'UserProfileNotifier.loadUserProfile',
      );

      final user = await userService.getUserByUsername(username);

      state = state.copyWith(
        user: user,
        isLoading: false,
        posts: [], // Reset posts
        currentPage: 1,
        hasMore: true,
      );

      // Load user's posts
      await loadUserPosts(username);
    } catch (e, stackTrace) {
      developer.log(
        'Error loading user profile',
        name: 'UserProfileNotifier.loadUserProfile',
        error: e,
        stackTrace: stackTrace,
      );

      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadUserPosts(String username, {bool loadMore = false}) async {
    if (state.isLoadingPosts || (!loadMore && state.posts.isNotEmpty)) {
      return;
    }

    if (loadMore && !state.hasMore) {
      return;
    }

    state = state.copyWith(isLoadingPosts: true, error: null);

    try {
      final page = loadMore ? state.currentPage + 1 : 1;

      developer.log(
        'Loading posts for @$username, page: $page',
        name: 'UserProfileNotifier.loadUserPosts',
      );

      final response = await _timelineService.getUserTimeline(
        username: username,
        page: page,
      );

      final updatedPosts = loadMore
          ? [...state.posts, ...response.posts]
          : response.posts;

      state = state.copyWith(
        posts: updatedPosts,
        isLoadingPosts: false,
        currentPage: page,
        hasMore: response.hasMore,
      );
    } catch (e, stackTrace) {
      developer.log(
        'Error loading user posts',
        name: 'UserProfileNotifier.loadUserPosts',
        error: e,
        stackTrace: stackTrace,
      );

      state = state.copyWith(isLoadingPosts: false, error: e.toString());
    }
  }

  Future<void> refreshUserProfile() async {
    if (_currentUsername == null) return;

    state = state.copyWith(posts: [], currentPage: 1, hasMore: true);
    await loadUserProfile(_currentUsername!);
  }

  void updateFollowStatus(bool isFollowing) {
    if (state.user?.profile == null) return;

    final updatedProfile = state.user!.profile!.copyWith(
      isFollowingUser: isFollowing,
      followersCount: isFollowing
          ? state.user!.profile!.followersCount + 1
          : state.user!.profile!.followersCount - 1,
    );

    final updatedUser = UserModel(
      id: state.user!.id,
      email: state.user!.email,
      username: state.user!.username,
      profile: updatedProfile,
      createdAt: state.user!.createdAt,
    );

    state = state.copyWith(user: updatedUser);
  }
}

final userProfileProvider =
    NotifierProvider<UserProfileNotifier, UserProfileState>(
      UserProfileNotifier.new,
    );
