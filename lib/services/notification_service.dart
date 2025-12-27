import 'api_service.dart';
import '../models/app_notification.dart';

class NotificationService {
  final ApiService _apiService = ApiService();

  Future<List<AppNotification>> getNotifications() async {
    try {
      final response = await _apiService.get('notifications');
      final List<dynamic> data = response['data'] ?? [];
      return data.map((json) => AppNotification.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final notifications = await getNotifications();
      return notifications.where((n) => !n.isRead).length;
    } catch (e) {
      return 0;
    }
  }

  Future<void> markAsRead(int notificationId) async {
    try {
      await _apiService.put('notifications/$notificationId', {'is_read': true});
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _apiService.post('notifications/mark-all-read', {});
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteNotification(int notificationId) async {
    try {
      await _apiService.delete('notifications/$notificationId');
    } catch (e) {
      rethrow;
    }
  }
}