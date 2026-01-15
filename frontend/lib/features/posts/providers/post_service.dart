import 'dart:developer' as developer;

import 'package:dio/dio.dart';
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
      print('=== POST SERVICE: Creating post ===');
      print('Content length: ${content.length}');
      print('Media count: ${mediaUrls?.length ?? 0}');

      final postData = {
        'content': content,
        if (mediaUrls != null && mediaUrls.isNotEmpty) 'media_urls': mediaUrls,
        if (replyToId != null) 'reply_to_id': replyToId,
      };

      print('Post data being sent: $postData');
      print('Endpoint: ${ApiConstants.posts}');

      final response = await _apiService.post(
        ApiConstants.posts,
        data: postData,
      );

      print('Post created successfully!');
      print('Response status: ${response.statusCode}');
      print('Response data: ${response.data}');

      return PostModel.fromJson(response.data);
    } on DioException catch (e) {
      print('=== DIOEXCEPTION CAUGHT ===');
      print('Status code: ${e.response?.statusCode}');
      print('Response data: ${e.response?.data}');
      print('Error type: ${e.type}');
      print('Error message: ${e.message}');
      throw _handleError(e);
    } catch (e, stackTrace) {
      print('=== UNEXPECTED ERROR ===');
      print('Error: $e');
      print('Stack trace: $stackTrace');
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
    print('=== HANDLING ERROR ===');
    print('Error type: ${error.type}');
    print('Has response: ${error.response != null}');

    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      print('Status code: $statusCode');
      print('Response data type: ${data.runtimeType}');
      print('Response data: $data');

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

    print('Network error - no response from server');
    return 'Network error. Please check your connection.';
  }
}
