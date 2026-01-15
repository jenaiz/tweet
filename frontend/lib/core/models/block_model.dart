class BlockModel {
  final String id;
  final String blockedUserId;
  final String blockedUsername;
  final String? blockedDisplayName;
  final String? blockedAvatarUrl;
  final DateTime createdAt;

  BlockModel({
    required this.id,
    required this.blockedUserId,
    required this.blockedUsername,
    this.blockedDisplayName,
    this.blockedAvatarUrl,
    required this.createdAt,
  });

  factory BlockModel.fromJson(Map<String, dynamic> json) {
    return BlockModel(
      id: json['id'],
      blockedUserId: json['blocked_user_id'],
      blockedUsername: json['blocked_username'],
      blockedDisplayName: json['blocked_display_name'],
      blockedAvatarUrl: json['blocked_avatar_url'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'blocked_user_id': blockedUserId,
      'blocked_username': blockedUsername,
      'blocked_display_name': blockedDisplayName,
      'blocked_avatar_url': blockedAvatarUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class BlockedUserListResponse {
  final List<BlockModel> blockedUsers;
  final int total;

  BlockedUserListResponse({required this.blockedUsers, required this.total});

  factory BlockedUserListResponse.fromJson(Map<String, dynamic> json) {
    return BlockedUserListResponse(
      blockedUsers: (json['blocked_users'] as List)
          .map((b) => BlockModel.fromJson(b))
          .toList(),
      total: json['total'],
    );
  }
}
