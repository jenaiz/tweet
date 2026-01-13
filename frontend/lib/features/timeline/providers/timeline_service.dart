import 'package:dio/dio.dart';
import 'dart:developer' as developer;
import '../../../core/constants/api_constants.dart';
import '../../../core/models/post_model.dart';
import '../../../core/services/api_service.dart';

class TimelineService {
  final ApiService _apiService = ApiService();

  // Get home timeline
  Future<PostListResponse> getHomeTimeline({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      developer.log(
        'Fetching home timeline - page: $page, pageSize: $pageSize',
        name: 'TimelineService.getHomeTimeline',
      );

      final response = await _apiService.get(
        ApiConstants.homeTimeline,
        queryParameters: {'page': page, 'page_size': pageSize},
      );

      developer.log(
        'Home timeline fetched: ${response.data['posts'].length} posts',
        name: 'TimelineService.getHomeTimeline',
      );

      return PostListResponse.fromJson(response.data);
    } on DioException catch (e) {
      developer.log(
        'Failed to fetch home timeline',
        name: 'TimelineService.getHomeTimeline',
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleError(e);
    } catch (e, stackTrace) {
      developer.log(
        'Unexpected error fetching home timeline',
        name: 'TimelineService.getHomeTimeline',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  // Get discover timeline
  Future<PostListResponse> getDiscoverTimeline({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      developer.log(
        'Fetching discover timeline - page: $page, pageSize: $pageSize',
        name: 'TimelineService.getDiscoverTimeline',
      );

      final response = await _apiService.get(
        ApiConstants.discoverTimeline,
        queryParameters: {'page': page, 'page_size': pageSize},
      );

      developer.log(
        'Discover timeline fetched: ${response.data['posts'].length} posts',
        name: 'TimelineService.getDiscoverTimeline',
      );

      return PostListResponse.fromJson(response.data);
    } on DioException catch (e) {
      developer.log(
        'Failed to fetch discover timeline',
        name: 'TimelineService.getDiscoverTimeline',
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleError(e);
    } catch (e, stackTrace) {
      developer.log(
        'Unexpected error fetching discover timeline',
        name: 'TimelineService.getDiscoverTimeline',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  // Get user timeline
  Future<PostListResponse> getUserTimeline({
    required String username,
    int page = 1,
    int pageSize = 20,
    bool includeReplies = true,
    bool includeReposts = true,
  }) async {
    try {
      developer.log(
        'Fetching user timeline for: $username',
        name: 'TimelineService.getUserTimeline',
      );

      final response = await _apiService.get(
        ApiConstants.userTimeline(username),
        queryParameters: {
          'page': page,
          'page_size': pageSize,
          'include_replies': includeReplies,
          'include_reposts': includeReposts,
        },
      );

      developer.log(
        'User timeline fetched: ${response.data['posts'].length} posts',
        name: 'TimelineService.getUserTimeline',
      );

      return PostListResponse.fromJson(response.data);
    } on DioException catch (e) {
      developer.log(
        'Failed to fetch user timeline',
        name: 'TimelineService.getUserTimeline',
        error: e,
        stackTrace: e.stackTrace,
      );
      throw _handleError(e);
    } catch (e, stackTrace) {
      developer.log(
        'Unexpected error fetching user timeline',
        name: 'TimelineService.getUserTimeline',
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
      name: 'TimelineService._handleError',
      error: error,
    );

    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      developer.log(
        'Response error - Status: $statusCode, Data: $data',
        name: 'TimelineService._handleError',
      );

      if (data is Map && data.containsKey('detail')) {
        return data['detail'].toString();
      }
      return 'Error: ${error.response!.statusCode}';
    }

    developer.log(
      'Network error',
      name: 'TimelineService._handleError',
      error: error,
    );
    return 'Network error. Please check your connection.';
  }
}
