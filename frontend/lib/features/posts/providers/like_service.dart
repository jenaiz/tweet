import 'dart:developer' as developer;
import '../../../core/services/api_service.dart';
import '../../../core/constants/api_constants.dart';

class LikeService {
  final ApiService _apiService;

  LikeService(this._apiService);

  Future<void> likePost(String postId) async {
    try {
      developer.log('LikeService: Liking post $postId');

      final response = await _apiService.post(ApiConstants.likePost(postId));

      developer.log('LikeService: Post liked successfully: ${response.data}');
    } catch (e) {
      developer.log('LikeService: Error liking post: $e');
      rethrow;
    }
  }

  Future<void> unlikePost(String postId) async {
    try {
      developer.log('LikeService: Unliking post $postId');

      final response = await _apiService.delete(
        ApiConstants.unlikePost(postId),
      );

      developer.log('LikeService: Post unliked successfully: ${response.data}');
    } catch (e) {
      developer.log('LikeService: Error unliking post: $e');
      rethrow;
    }
  }
}
