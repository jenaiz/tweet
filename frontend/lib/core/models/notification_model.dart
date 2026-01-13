enum NotificationType {
  like('like'),
  reply('reply'),
  repost('repost'),
  follow('follow'),
  mention('mention');

  final String value;
  const NotificationType(this.value);

  static NotificationType fromString(String value) {
    return NotificationType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => NotificationType.like,
    );
  }
}

class NotificationModel {
  final int id;
  final String userId;
  final NotificationType type;
  final String content;
  final String? relatedPostId;
  final String? relatedUserId;
  final bool isRead;
  final DateTime createdAt;
  final String? relatedUserUsername;
  final String? relatedUserDisplayName;
  final String? relatedUserAvatarUrl;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.content,
    this.relatedPostId,
    this.relatedUserId,
    required this.isRead,
    required this.createdAt,
    this.relatedUserUsername,
    this.relatedUserDisplayName,
    this.relatedUserAvatarUrl,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as int,
      userId: json['user_id'] as String,
      type: NotificationType.fromString(json['type'] as String),
      content: json['content'] as String,
      relatedPostId: json['related_post_id'] as String?,
      relatedUserId: json['related_user_id'] as String?,
      isRead: json['is_read'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      relatedUserUsername: json['related_user_username'] as String?,
      relatedUserDisplayName: json['related_user_display_name'] as String?,
      relatedUserAvatarUrl: json['related_user_avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type.value,
      'content': content,
      'related_post_id': relatedPostId,
      'related_user_id': relatedUserId,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
      'related_user_username': relatedUserUsername,
      'related_user_display_name': relatedUserDisplayName,
      'related_user_avatar_url': relatedUserAvatarUrl,
    };
  }

  NotificationModel copyWith({
    int? id,
    String? userId,
    NotificationType? type,
    String? content,
    String? relatedPostId,
    String? relatedUserId,
    bool? isRead,
    DateTime? createdAt,
    String? relatedUserUsername,
    String? relatedUserDisplayName,
    String? relatedUserAvatarUrl,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      content: content ?? this.content,
      relatedPostId: relatedPostId ?? this.relatedPostId,
      relatedUserId: relatedUserId ?? this.relatedUserId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      relatedUserUsername: relatedUserUsername ?? this.relatedUserUsername,
      relatedUserDisplayName:
          relatedUserDisplayName ?? this.relatedUserDisplayName,
      relatedUserAvatarUrl: relatedUserAvatarUrl ?? this.relatedUserAvatarUrl,
    );
  }
}

extension NotificationTypeExtension on NotificationType {
  String get displayText {
    switch (this) {
      case NotificationType.like:
        return 'liked your post';
      case NotificationType.reply:
        return 'replied to your post';
      case NotificationType.repost:
        return 'reposted your post';
      case NotificationType.follow:
        return 'started following you';
      case NotificationType.mention:
        return 'mentioned you in a post';
    }
  }

  String get icon {
    switch (this) {
      case NotificationType.like:
        return '❤️';
      case NotificationType.reply:
        return '💬';
      case NotificationType.repost:
        return '🔁';
      case NotificationType.follow:
        return '👤';
      case NotificationType.mention:
        return '@';
    }
  }
}
