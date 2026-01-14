import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:twitter_clone/core/models/notification_model.dart';
import 'package:twitter_clone/features/notifications/services/notification_service.dart';
import 'package:twitter_clone/core/services/api_service.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final apiService = ApiService();
  return NotificationService(apiService);
});

class NotificationsState {
  final List<NotificationModel> notifications;
  final bool isLoading;
  final String? error;
  final int unreadCount;
  final bool hasMore;

  NotificationsState({
    this.notifications = const [],
    this.isLoading = false,
    this.error,
    this.unreadCount = 0,
    this.hasMore = true,
  });

  NotificationsState copyWith({
    List<NotificationModel>? notifications,
    bool? isLoading,
    String? error,
    int? unreadCount,
    bool? hasMore,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      unreadCount: unreadCount ?? this.unreadCount,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class NotificationsNotifier extends Notifier<NotificationsState> {
  final NotificationService _notificationService = NotificationService(
    ApiService(),
  );

  @override
  NotificationsState build() {
    return NotificationsState();
  }

  Future<void> loadNotifications({bool refresh = false}) async {
    if (state.isLoading) return;

    if (refresh) {
      state = NotificationsState(isLoading: true);
    } else {
      state = state.copyWith(isLoading: true, error: null);
    }

    try {
      final notifications = await _notificationService.getNotifications(
        skip: refresh ? 0 : state.notifications.length,
        limit: 20,
      );

      if (refresh) {
        state = state.copyWith(
          notifications: notifications,
          isLoading: false,
          hasMore: notifications.length >= 20,
        );
      } else {
        state = state.copyWith(
          notifications: [...state.notifications, ...notifications],
          isLoading: false,
          hasMore: notifications.length >= 20,
        );
      }

      // Update unread count
      await updateUnreadCount();
    } catch (e) {
      // If 401, user is not authenticated, silently fail
      if (e.toString().contains('401')) {
        state = NotificationsState();
      } else {
        state = state.copyWith(isLoading: false, error: e.toString());
      }
    }
  }

  Future<void> updateUnreadCount() async {
    try {
      final stats = await _notificationService.getNotificationStats();
      state = state.copyWith(unreadCount: stats['unread'] ?? 0);
    } catch (e) {
      // Silently fail on 401 (not authenticated) or other errors
      // Don't update state on error, just log it
      if (!e.toString().contains('401')) {
        print('Failed to update unread count: $e');
      }
    }
  }

  Future<void> markAsRead(int notificationId) async {
    try {
      final updatedNotification = await _notificationService.markAsRead(
        notificationId,
      );

      // Update the notification in the list
      final updatedList = state.notifications.map((n) {
        if (n.id == notificationId) {
          return updatedNotification;
        }
        return n;
      }).toList();

      state = state.copyWith(
        notifications: updatedList,
        unreadCount: state.unreadCount > 0 ? state.unreadCount - 1 : 0,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _notificationService.markAllAsRead();

      // Mark all as read in local state
      final updatedList = state.notifications.map((n) {
        return n.copyWith(isRead: true);
      }).toList();

      state = state.copyWith(notifications: updatedList, unreadCount: 0);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteNotification(int notificationId) async {
    try {
      await _notificationService.deleteNotification(notificationId);

      // Remove from local state
      final notification = state.notifications.firstWhere(
        (n) => n.id == notificationId,
      );
      final updatedList = state.notifications
          .where((n) => n.id != notificationId)
          .toList();

      state = state.copyWith(
        notifications: updatedList,
        unreadCount: !notification.isRead && state.unreadCount > 0
            ? state.unreadCount - 1
            : state.unreadCount,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, NotificationsState>(
      NotificationsNotifier.new,
    );
