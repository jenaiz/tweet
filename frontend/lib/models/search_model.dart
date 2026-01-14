import '../core/models/post_model.dart';
import '../core/models/user_model.dart';

class SearchResults {
  final int totalResults;
  final List<PostModel> posts;
  final List<UserModel> users;
  final List<HashtagModel> hashtags;

  SearchResults({
    required this.totalResults,
    required this.posts,
    required this.users,
    required this.hashtags,
  });

  factory SearchResults.fromJson(Map<String, dynamic> json) {
    return SearchResults(
      totalResults: json['total_results'] ?? 0,
      posts:
          (json['posts'] as List?)
              ?.map((p) => PostModel.fromJson(p))
              .toList() ??
          [],
      users:
          (json['users'] as List?)
              ?.map((u) => UserModel.fromJson(u))
              .toList() ??
          [],
      hashtags:
          (json['hashtags'] as List?)
              ?.map((h) => HashtagModel.fromJson(h))
              .toList() ??
          [],
    );
  }
}

class PostSearchResults {
  final List<PostModel> posts;
  final int total;
  final bool hasMore;

  PostSearchResults({
    required this.posts,
    required this.total,
    required this.hasMore,
  });

  factory PostSearchResults.fromJson(Map<String, dynamic> json) {
    return PostSearchResults(
      posts:
          (json['posts'] as List?)
              ?.map((p) => PostModel.fromJson(p))
              .toList() ??
          [],
      total: json['total'] ?? 0,
      hasMore: json['has_more'] ?? false,
    );
  }
}

class UserSearchResults {
  final List<UserModel> users;
  final int total;
  final bool hasMore;

  UserSearchResults({
    required this.users,
    required this.total,
    required this.hasMore,
  });

  factory UserSearchResults.fromJson(Map<String, dynamic> json) {
    return UserSearchResults(
      users:
          (json['users'] as List?)
              ?.map((u) => UserModel.fromJson(u))
              .toList() ??
          [],
      total: json['total'] ?? 0,
      hasMore: json['has_more'] ?? false,
    );
  }
}

class HashtagSearchResults {
  final List<HashtagModel> hashtags;
  final int total;
  final bool hasMore;

  HashtagSearchResults({
    required this.hashtags,
    required this.total,
    required this.hasMore,
  });

  factory HashtagSearchResults.fromJson(Map<String, dynamic> json) {
    return HashtagSearchResults(
      hashtags:
          (json['hashtags'] as List?)
              ?.map((h) => HashtagModel.fromJson(h))
              .toList() ??
          [],
      total: json['total'] ?? 0,
      hasMore: json['has_more'] ?? false,
    );
  }
}

class HashtagModel {
  final String id;
  final String tag;
  final int usageCount;
  final DateTime createdAt;

  HashtagModel({
    required this.id,
    required this.tag,
    required this.usageCount,
    required this.createdAt,
  });

  factory HashtagModel.fromJson(Map<String, dynamic> json) {
    return HashtagModel(
      id: json['id'].toString(),
      tag: json['tag'],
      usageCount: json['usage_count'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class TrendingHashtags {
  final List<HashtagModel> hashtags;

  TrendingHashtags({required this.hashtags});

  factory TrendingHashtags.fromJson(Map<String, dynamic> json) {
    return TrendingHashtags(
      hashtags:
          (json['hashtags'] as List?)
              ?.map((h) => HashtagModel.fromJson(h))
              .toList() ??
          [],
    );
  }
}

class TrendingPosts {
  final List<PostModel> posts;

  TrendingPosts({required this.posts});

  factory TrendingPosts.fromJson(Map<String, dynamic> json) {
    return TrendingPosts(
      posts:
          (json['posts'] as List?)
              ?.map((p) => PostModel.fromJson(p))
              .toList() ??
          [],
    );
  }
}
