import 'package:dio/dio.dart';
import '../models/search_model.dart';
import '../core/constants/api_constants.dart';

class SearchService {
  final Dio _dio;

  SearchService(this._dio);

  /// Global search across posts, users, and hashtags
  Future<SearchResults> search(String query, {int limit = 5}) async {
    try {
      final response = await _dio.get(
        ApiConstants.search,
        queryParameters: {'q': query, 'limit': limit},
      );
      return SearchResults.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to search: $e');
    }
  }

  /// Search posts only
  Future<PostSearchResults> searchPosts(
    String query, {
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.searchPosts,
        queryParameters: {'q': query, 'page': page, 'page_size': pageSize},
      );
      return PostSearchResults.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to search posts: $e');
    }
  }

  /// Search users only
  Future<UserSearchResults> searchUsers(
    String query, {
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.searchUsers,
        queryParameters: {'q': query, 'page': page, 'page_size': pageSize},
      );
      return UserSearchResults.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }

  /// Search hashtags only
  Future<HashtagSearchResults> searchHashtags(
    String query, {
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.searchHashtags,
        queryParameters: {'q': query, 'page': page, 'page_size': pageSize},
      );
      return HashtagSearchResults.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to search hashtags: $e');
    }
  }

  /// Get trending hashtags
  Future<TrendingHashtags> getTrendingHashtags({int limit = 10}) async {
    try {
      final response = await _dio.get(
        ApiConstants.trendingHashtags,
        queryParameters: {'limit': limit},
      );
      return TrendingHashtags.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to get trending hashtags: $e');
    }
  }

  /// Get trending posts
  Future<TrendingPosts> getTrendingPosts({
    int hours = 24,
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.trendingPosts,
        queryParameters: {'hours': hours, 'limit': limit},
      );
      return TrendingPosts.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to get trending posts: $e');
    }
  }
}
