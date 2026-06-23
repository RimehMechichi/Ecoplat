import '../notifications.dart';

class NotificationsState {
  final List<NotificationModel> notifications;
  final bool isLoading;
  final int unreadCount;
  final String? error;
  final NotificationType? filterType;

  const NotificationsState({
    this.notifications = const [],
    this.isLoading = false,
    this.unreadCount = 0,
    this.error,
    this.filterType,
  });

  NotificationsState copyWith({
    List<NotificationModel>? notifications,
    bool? isLoading,
    int? unreadCount,
    String? error,
    NotificationType? filterType,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      unreadCount: unreadCount ?? this.unreadCount,
      error: error,
      filterType: filterType ?? this.filterType,
    );
  }

  List<NotificationModel> get filteredNotifications {
    if (filterType == null) return notifications;
    return notifications.where((n) => n.type == filterType).toList();
  }

  int get filteredUnreadCount {
    return filteredNotifications.where((n) => !n.isRead).length;
  }
}
