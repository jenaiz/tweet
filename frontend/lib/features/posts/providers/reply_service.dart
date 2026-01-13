import 'package:dio/dio.dart';
import 'dart:developer' as developer;
import '../../../core/constants/api_constants.dart';
import '../../../core/models/post_model.dart';
import '../../../core/services/api_service.dart';

class ReplyService {
  final ApiService _apiService = ApiService();

  /// Create a reply to a post
  Future<PostModel> createReply({
    required String postId,
    required String content,
    List<String>? mediaUrls,
  }) async {
    try {
      developer.log(
        'Creating reply to post: $postId',
        name: 'ReplyService.createReply',
      );

      final response = await _apiService.post(
        '${ApiConstants.posts}/$postId/reply',
        data: {
          'content': content,
          if (mediaUrls != null) 'media_urls': mediaUrls,
        },
      );

      developer.log(
        'Reply created successfully',
        name: 'ReplyService.createReply',
      );

      return PostModel.fromJson(response.data);
    } on DioException catch (e) {
      developer.log(
        'Failed to create reply',
        name: 'ReplyService.createReply',
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleError(e);
    } catch (e, stackTrace) {
      developer.log(
        'Unexpected error creating reply',
        name: 'ReplyService.createReply',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Get replies for a post
  Future<PostListResponse> getReplies({
    required String postId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      developer.log(
        'Fetching replies for post: $postId (page: $page)',
        name: 'ReplyService.getReplies',
      );

      final response = await _apiService.get(
        '${ApiConstants.posts}/$postId/replies',
        queryParameters: {'page': page, 'page_size': pageSize},
      );

      developer.log(
        'Replies fetched: ${response.data['posts'].length} replies',
        name: 'ReplyService.getReplies',
      );

      return PostListResponse.fromJson(response.data);
    } on DioException catch (e) {
      developer.log(
        'Failed to fetch replies',
        name: 'ReplyService.getReplies',
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleError(e);
    } catch (e, stackTrace) {
      developer.log(
        'Unexpected error fetching replies',
        name: 'ReplyService.getReplies',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map<String, dynamic> && data.containsKey('detail')) {
        return data['detail'];
      }
      return 'Server error: ${e.response!.statusCode}';
    } else if (e.type == DioExceptionType.connectionTimeout) {
      return 'Connection timeout';
    } else if (e.type == DioExceptionType.receiveTimeout) {
      return 'Receive timeout';
    } else if (e.type == DioExceptionType.connectionError) {
      return 'Connection error. Check your internet connection.';
    }
    return 'Network error: ${e.message}';
  }
}
