import 'dart:developer' as developer;
import '../../../core/services/api_service.dart';
import '../../../core/constants/api_constants.dart';

class FollowService {
  final ApiService _apiService = ApiService();

  /// Follow a user
  Future<void> followUser(String username) async {
    try {
      developer.log(
        'Following user @$username',
        name: 'FollowService.followUser',
      );

      await _apiService.post(ApiConstants.followUser(username));

      developer.log(
        'User followed successfully',
        name: 'FollowService.followUser',
      );
    } catch (e) {
      developer.log(
        'Error following user',
        name: 'FollowService.followUser',
        error: e,
      );
      rethrow;
    }
  }

  /// Unfollow a user
  Future<void> unfollowUser(String username) async {
    try {
      developer.log(
        'Unfollowing user @$username',
        name: 'FollowService.unfollowUser',
      );

      await _apiService.delete(ApiConstants.unfollowUser(username));

      developer.log(
        'User unfollowed successfully',
        name: 'FollowService.unfollowUser',
      );
    } catch (e) {
      developer.log(
        'Error unfollowing user',
        name: 'FollowService.unfollowUser',
        error: e,
      );
      rethrow;
    }
  }
}
