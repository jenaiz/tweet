class PostModel {
  final String id;
  final String userId;
  final String content;
  final List<String>? mediaUrls;
  final String? replyToId;
  final String? repostOfId;
  final int likesCount;
  final int repostsCount;
  final int repliesCount;
  final int viewsCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Author info
  final String authorUsername;
  final String authorDisplayName;
  final String? authorAvatarUrl;
  final bool authorIsVerified;

  // Interaction info
  final bool isLikedByUser;

  // Reposted post (if this is a repost)
  final PostModel? repostedPost;

  PostModel({
    required this.id,
    required this.userId,
    required this.content,
    this.mediaUrls,
    this.replyToId,
    this.repostOfId,
    required this.likesCount,
    required this.repostsCount,
    required this.repliesCount,
    required this.viewsCount,
    required this.createdAt,
    required this.updatedAt,
    required this.authorUsername,
    required this.authorDisplayName,
    this.authorAvatarUrl,
    required this.authorIsVerified,
    this.isLikedByUser = false,
    this.repostedPost,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'],
      userId: json['user_id'],
      content: json['content'],
      mediaUrls: json['media_urls'] != null
          ? List<String>.from(json['media_urls'])
          : null,
      replyToId: json['reply_to_id'],
      repostOfId: json['repost_of_id'],
      likesCount: json['likes_count'] ?? 0,
      repostsCount: json['reposts_count'] ?? 0,
      repliesCount: json['replies_count'] ?? 0,
      viewsCount: json['views_count'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      authorUsername: json['author_username'],
      authorDisplayName: json['author_display_name'],
      authorAvatarUrl: json['author_avatar_url'],
      authorIsVerified: json['author_is_verified'] ?? false,
      isLikedByUser: json['is_liked_by_user'] ?? false,
      repostedPost: json['reposted_post'] != null
          ? PostModel.fromJson(json['reposted_post'])
          : null,
    );
  }

  PostModel copyWith({
    String? id,
    String? userId,
    String? content,
    List<String>? mediaUrls,
    String? replyToId,
    String? repostOfId,
    int? likesCount,
    int? repostsCount,
    int? repliesCount,
    int? viewsCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? authorUsername,
    String? authorDisplayName,
    String? authorAvatarUrl,
    bool? authorIsVerified,
    bool? isLikedByUser,
    PostModel? repostedPost,
  }) {
    return PostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      content: content ?? this.content,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      replyToId: replyToId ?? this.replyToId,
      repostOfId: repostOfId ?? this.repostOfId,
      likesCount: likesCount ?? this.likesCount,
      repostsCount: repostsCount ?? this.repostsCount,
      repliesCount: repliesCount ?? this.repliesCount,
      viewsCount: viewsCount ?? this.viewsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      authorUsername: authorUsername ?? this.authorUsername,
      authorDisplayName: authorDisplayName ?? this.authorDisplayName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      authorIsVerified: authorIsVerified ?? this.authorIsVerified,
      isLikedByUser: isLikedByUser ?? this.isLikedByUser,
      repostedPost: repostedPost ?? this.repostedPost,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'content': content,
      'media_urls': mediaUrls,
      'reply_to_id': replyToId,
      'repost_of_id': repostOfId,
      'likes_count': likesCount,
      'reposts_count': repostsCount,
      'replies_count': repliesCount,
      'views_count': viewsCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'author_username': authorUsername,
      'author_display_name': authorDisplayName,
      'author_avatar_url': authorAvatarUrl,
      'author_is_verified': authorIsVerified,
      'is_liked_by_user': isLikedByUser,
    };
  }
}

class PostListResponse {
  final List<PostModel> posts;
  final int total;
  final int page;
  final int pageSize;
  final bool hasMore;

  PostListResponse({
    required this.posts,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.hasMore,
  });

  factory PostListResponse.fromJson(Map<String, dynamic> json) {
    return PostListResponse(
      posts: (json['posts'] as List)
          .map((post) => PostModel.fromJson(post))
          .toList(),
      total: json['total'],
      page: json['page'],
      pageSize: json['page_size'],
      hasMore: json['has_more'],
    );
  }
}
