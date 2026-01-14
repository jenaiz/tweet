class UserModel {
  final String id;
  final String email;
  final String username;
  final ProfileModel? profile;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.username,
    this.profile,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Handle both nested profile object and flat response from /auth/me or UserProfileResponse
    ProfileModel? profile;
    if (json.containsKey('profile') && json['profile'] != null) {
      // Full profile object from /users/{id} endpoint
      profile = ProfileModel.fromJson(json['profile']);
    } else if (json.containsKey('display_name')) {
      // Flat response from /auth/me or UserProfileResponse (search results)
      profile = ProfileModel(
        displayName: json['display_name'],
        bio: json['bio'],
        location: json['location'],
        website: json['website'],
        avatarUrl: json['avatar_url'],
        bannerUrl: json['banner_url'],
        followersCount: json['followers_count'] ?? 0,
        followingCount: json['following_count'] ?? 0,
        postsCount: json['posts_count'] ?? 0,
      );
    }

    return UserModel(
      id: json['id'],
      email: json['email'] ?? '', // Email may not be present in search results
      username: json['username'],
      profile: profile,
      createdAt: json.containsKey('created_at')
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'profile': profile?.toJson(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class ProfileModel {
  final String? displayName;
  final String? bio;
  final String? location;
  final String? website;
  final String? avatarUrl;
  final String? bannerUrl;
  final int followersCount;
  final int followingCount;
  final int postsCount;
  final bool isFollowedByUser;
  final bool isFollowingUser;

  ProfileModel({
    this.displayName,
    this.bio,
    this.location,
    this.website,
    this.avatarUrl,
    this.bannerUrl,
    this.followersCount = 0,
    this.followingCount = 0,
    this.postsCount = 0,
    this.isFollowedByUser = false,
    this.isFollowingUser = false,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      displayName: json['display_name'],
      bio: json['bio'],
      location: json['location'],
      website: json['website'],
      avatarUrl: json['avatar_url'],
      bannerUrl: json['banner_url'],
      followersCount: json['followers_count'] ?? 0,
      followingCount: json['following_count'] ?? 0,
      postsCount: json['posts_count'] ?? 0,
      isFollowedByUser: json['is_followed_by_user'] ?? false,
      isFollowingUser: json['is_following_user'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'display_name': displayName,
      'bio': bio,
      'location': location,
      'website': website,
      'avatar_url': avatarUrl,
      'banner_url': bannerUrl,
      'followers_count': followersCount,
      'following_count': followingCount,
      'posts_count': postsCount,
      'is_followed_by_user': isFollowedByUser,
      'is_following_user': isFollowingUser,
    };
  }

  ProfileModel copyWith({
    String? displayName,
    String? bio,
    String? location,
    String? website,
    String? avatarUrl,
    String? bannerUrl,
    int? followersCount,
    int? followingCount,
    int? postsCount,
    bool? isFollowedByUser,
    bool? isFollowingUser,
  }) {
    return ProfileModel(
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      website: website ?? this.website,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      postsCount: postsCount ?? this.postsCount,
      isFollowedByUser: isFollowedByUser ?? this.isFollowedByUser,
      isFollowingUser: isFollowingUser ?? this.isFollowingUser,
    );
  }
}
