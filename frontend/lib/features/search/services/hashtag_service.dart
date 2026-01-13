import 'package:dio/dio.dart';

class HashtagService {
  final Dio dio;

  HashtagService(this.dio);

  Future<Map<String, dynamic>> getPostsByHashtag(
    String tag, {
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await dio.get(
      '/search/hashtags/$tag/posts',
      queryParameters: {'page': page, 'page_size': pageSize},
    );
    return response.data;
  }

  Future<List<Map<String, dynamic>>> searchHashtags(
    String query, {
    int limit = 20,
  }) async {
    final response = await dio.get(
      '/search/hashtags',
      queryParameters: {'q': query, 'limit': limit},
    );
    return List<Map<String, dynamic>>.from(response.data);
  }

  Future<List<Map<String, dynamic>>> getTrendingHashtags({
    int limit = 10,
  }) async {
    final response = await dio.get(
      '/search/trending',
      queryParameters: {'limit': limit},
    );
    return List<Map<String, dynamic>>.from(response.data);
  }
}
