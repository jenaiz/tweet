import 'dart:developer' as developer;
import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/services/api_service.dart';
import '../../../core/models/post_model.dart';

class RepostService {
  final ApiService _apiService = ApiService();

  /// Create a repost (retweet) of a post
  Future<PostModel> createRepost(String postId) async {
    try {
      developer.log(
        'Creating repost for post: $postId',
        name: 'RepostService.createRepost',
      );

      final response = await _apiService.post(
        '${ApiConstants.posts}/$postId/repost',
      );

      developer.log(
        'Repost created successfully',
        name: 'RepostService.createRepost',
      );

      return PostModel.fromJson(response.data);
    } on DioException catch (e) {
      developer.log(
        'Failed to create repost',
        name: 'RepostService.createRepost',
        error: e.message,
      );
      throw _handleError(e);
    }
  }

  /// Delete a repost (undo retweet)
  Future<void> deleteRepost(String postId) async {
    try {
      developer.log(
        'Deleting repost for post: $postId',
        name: 'RepostService.deleteRepost',
      );

      await _apiService.delete('${ApiConstants.posts}/$postId/repost');

      developer.log(
        'Repost deleted successfully',
        name: 'RepostService.deleteRepost',
      );
    } on DioException catch (e) {
      developer.log(
        'Failed to delete repost',
        name: 'RepostService.deleteRepost',
        error: e.message,
      );
      throw _handleError(e);
    }
  }

  String _handleError(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final message = error.response!.data['detail'] ?? 'Unknown error';

      developer.log(
        'API Error: $statusCode - $message',
        name: 'RepostService._handleError',
      );

      return message;
    } else {
      return 'Network error: ${error.message}';
    }
  }
}
