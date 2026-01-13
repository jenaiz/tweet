import 'dart:developer' as developer;
import '../../../core/services/api_service.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/models/user_model.dart';

class UserService {
  final ApiService _apiService = ApiService();

  /// Get user profile by username
  Future<UserModel> getUserByUsername(String username) async {
    try {
      developer.log(
        'Getting user profile for @$username',
        name: 'UserService.getUserByUsername',
      );

      final response = await _apiService.get(
        ApiConstants.userByUsername(username),
      );

      developer.log(
        'User profile retrieved successfully: ${response.data}',
        name: 'UserService.getUserByUsername',
      );

      // The backend returns a flat response, so we need to restructure it
      // to match what UserModel.fromJson expects
      final data = response.data as Map<String, dynamic>;

      // Create the nested structure expected by UserModel.fromJson
      final userJson = {
        'id': data['id'],
        'email': '', // Not provided by this endpoint
        'username': data['username'],
        'created_at': data['created_at'],
        'profile': {
          'display_name': data['display_name'],
          'bio': data['bio'],
          'location': data['location'],
          'website': data['website'],
          'avatar_url': data['avatar_url'],
          'banner_url': data['banner_url'],
          'followers_count': data['followers_count'] ?? 0,
          'following_count': data['following_count'] ?? 0,
          'posts_count': data['posts_count'] ?? 0,
          'is_followed_by_user': data['is_followed_by_user'] ?? false,
          'is_following_user': data['is_following_user'] ?? false,
        },
      };

      return UserModel.fromJson(userJson);
    } catch (e) {
      developer.log(
        'Error getting user profile',
        name: 'UserService.getUserByUsername',
        error: e,
      );
      rethrow;
    }
  }

  /// Get user's followers
  Future<List<UserModel>> getUserFollowers(
    String username, {
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      developer.log(
        'Getting followers for @$username',
        name: 'UserService.getUserFollowers',
      );

      final response = await _apiService.get(
        ApiConstants.userFollowers(username),
        queryParameters: {'page': page, 'page_size': pageSize},
      );

      final List<dynamic> usersData = response.data['users'];
      return usersData.map((json) => UserModel.fromJson(json)).toList();
    } catch (e) {
      developer.log(
        'Error getting followers',
        name: 'UserService.getUserFollowers',
        error: e,
      );
      rethrow;
    }
  }

  /// Get users that this user is following
  Future<List<UserModel>> getUserFollowing(
    String username, {
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      developer.log(
        'Getting following for @$username',
        name: 'UserService.getUserFollowing',
      );

      final response = await _apiService.get(
        ApiConstants.userFollowing(username),
        queryParameters: {'page': page, 'page_size': pageSize},
      );

      final List<dynamic> usersData = response.data['users'];
      return usersData.map((json) => UserModel.fromJson(json)).toList();
    } catch (e) {
      developer.log(
        'Error getting following',
        name: 'UserService.getUserFollowing',
        error: e,
      );
      rethrow;
    }
  }
}
