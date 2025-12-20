import 'api_service.dart';

class NotificationService {
  final ApiService _apiService = ApiService();

  // Получить список уведомлений
  Future<List<Map<String, dynamic>>> getNotifications() async {
    try {
      final response = await _apiService.get('notifications');
      
      // Обрабатываем ответ - может быть массив напрямую или в data
      final dynamic data = response['data'] ?? response;
      
      if (data is List) {
        return data.map((item) => item as Map<String, dynamic>).toList();
      }
      
      return [];
    } catch (e) {
      rethrow;
    }
  }

  // Отметить уведомление как прочитанное
  Future<void> markAsRead(int notificationId) async {
    try {
      await _apiService.put('notifications/$notificationId', {'is_read': true});
    } catch (e) {
      rethrow;
    }
  }

  // Отметить все уведомления как прочитанные
  Future<void> markAllAsRead() async {
    try {
      await _apiService.post('notifications/mark-all-read', {});
    } catch (e) {
      rethrow;
    }
  }

  // Удалить уведомление
  Future<void> deleteNotification(int notificationId) async {
    try {
      await _apiService.delete('notifications/$notificationId');
    } catch (e) {
      rethrow;
    }
  }
}