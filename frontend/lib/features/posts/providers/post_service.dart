import 'package:dio/dio.dart';
import 'dart:developer' as developer;
import '../../../core/constants/api_constants.dart';
import '../../../core/models/post_model.dart';
import '../../../core/services/api_service.dart';

class PostService {
  final ApiService _apiService = ApiService();

  // Create a new post
  Future<PostModel> createPost({
    required String content,
    List<String>? mediaUrls,
    String? replyToId,
  }) async {
    try {
      developer.log(
        'Creating post - content length: ${content.length}, media count: ${mediaUrls?.length ?? 0}',
        name: 'PostService.createPost',
      );
      
      final postData = {
        'content': content,
        if (mediaUrls != null && mediaUrls.isNotEmpty)
          'media_urls': mediaUrls,
        if (replyToId != null) 'reply_to_id': replyToId,
      };
      
      developer.log(
        'Post data: $postData',
        name: 'PostService.createPost',
      );

      final response = await _apiService.post(
        ApiConstants.posts,
        data: postData,
      );

      developer.log(
        'Post created successfully - status: ${response.statusCode}',
        name: 'PostService.createPost',
      );

      return PostModel.fromJson(response.data);
    } on DioException catch (e) {
      developer.log(
        'Failed to create post - status: ${e.response?.statusCode}',
        name: 'PostService.createPost',
        error: e,
        stackTrace: e.stackTrace,
      );
      developer.log(
        'Error response data: ${e.response?.data}',
        name: 'PostService.createPost',
      );
      throw _handleError(e);
    } catch (e, stackTrace) {
      developer.log(
        'Unexpected error creating post',
        name: 'PostService.createPost',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  // Delete a post
  Future<void> deletePost(String postId) async {
    try {
      developer.log('Deleting post: $postId', name: 'PostService.deletePost');

      await _apiService.delete(ApiConstants.postById(postId));

      developer.log(
        'Post deleted successfully',
        name: 'PostService.deletePost',
      );
    } on DioException catch (e) {
      developer.log(
        'Failed to delete post',
        name: 'PostService.deletePost',
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleError(e);
    } catch (e, stackTrace) {
      developer.log(
        'Unexpected error deleting post',
        name: 'PostService.deletePost',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  // Handle errors
  String _handleError(DioException error) {
    developer.log(
      'Handling DioException',
      name: 'PostService._handleError',
      error: error,
    );

    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      developer.log(
        'Response error - Status: $statusCode, Data: $data',
        name: 'PostService._handleError',
      );

      if (data is Map && data.containsKey('detail')) {
        final detail = data['detail'];
        if (detail is List) {
          // Validation errors from FastAPI
          final errors = detail.map((e) => e['msg'] ?? e.toString()).join(', ');
          return 'Validation error: $errors';
        }
        return detail.toString();
      }
      return 'Error: ${error.response!.statusCode}';
    }

    developer.log(
      'Network error',
      name: 'PostService._handleError',
      error: error,
    );
    return 'Network error. Please check your connection.';
  }
}
