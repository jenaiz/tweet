import 'package:dio/dio.dart';
import 'package:twitter_clone/core/models/notification_model.dart';
import 'package:twitter_clone/core/services/api_service.dart';

class NotificationService {
  final ApiService _apiService;

  NotificationService(this._apiService);

  /// Get notifications with optional filters
  Future<List<NotificationModel>> getNotifications({
    int skip = 0,
    int limit = 50,
    bool unreadOnly = false,
  }) async {
    try {
      final response = await _apiService.get(
        '/notifications/',
        queryParameters: {
          'skip': skip,
          'limit': limit,
          'unread_only': unreadOnly,
        },
      );

      if (response.data is List) {
        return (response.data as List)
            .map((json) => NotificationModel.fromJson(json))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception('Failed to load notifications: ${e.message}');
    }
  }

  /// Mark a notification as read
  Future<NotificationModel> markAsRead(int notificationId) async {
    try {
      final response = await _apiService.put(
        '/notifications/$notificationId/read',
      );

      return NotificationModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Failed to mark notification as read: ${e.message}');
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      await _apiService.post('/notifications/read-all');
    } on DioException catch (e) {
      throw Exception('Failed to mark all notifications as read: ${e.message}');
    }
  }

  /// Get notification statistics
  Future<Map<String, int>> getNotificationStats() async {
    try {
      final response = await _apiService.get('/notifications/stats');
      return {
        'total': response.data['total'] as int,
        'unread': response.data['unread'] as int,
      };
    } on DioException catch (e) {
      throw Exception('Failed to get notification stats: ${e.message}');
    }
  }

  /// Delete a notification
  Future<void> deleteNotification(int notificationId) async {
    try {
      await _apiService.delete('/notifications/$notificationId');
    } on DioException catch (e) {
      throw Exception('Failed to delete notification: ${e.message}');
    }
  }
}
