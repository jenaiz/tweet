class MuteModel {
  final String id;
  final String mutedUserId;
  final String mutedUsername;
  final String? mutedDisplayName;
  final String? mutedAvatarUrl;
  final DateTime createdAt;

  MuteModel({
    required this.id,
    required this.mutedUserId,
    required this.mutedUsername,
    this.mutedDisplayName,
    this.mutedAvatarUrl,
    required this.createdAt,
  });

  factory MuteModel.fromJson(Map<String, dynamic> json) {
    return MuteModel(
      id: json['id'],
      mutedUserId: json['muted_user_id'],
      mutedUsername: json['muted_username'],
      mutedDisplayName: json['muted_display_name'],
      mutedAvatarUrl: json['muted_avatar_url'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'muted_user_id': mutedUserId,
      'muted_username': mutedUsername,
      'muted_display_name': mutedDisplayName,
      'muted_avatar_url': mutedAvatarUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class MutedUserListResponse {
  final List<MuteModel> mutedUsers;
  final int total;

  MutedUserListResponse({required this.mutedUsers, required this.total});

  factory MutedUserListResponse.fromJson(Map<String, dynamic> json) {
    return MutedUserListResponse(
      mutedUsers: (json['muted_users'] as List)
          .map((m) => MuteModel.fromJson(m))
          .toList(),
      total: json['total'],
    );
  }
}
