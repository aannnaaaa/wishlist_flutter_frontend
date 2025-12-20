import 'api_service.dart';
import '../models/user.dart';

class UserService {
  final ApiService _apiService = ApiService();

  // Поиск пользователей по запросу
  Future<List<User>> searchUsers(String query) async {
    try {
      // Кодируем запрос для URL
      final encodedQuery = Uri.encodeComponent(query);
      final response = await _apiService.get('users/search?q=$encodedQuery');
      
      // Обрабатываем ответ - может быть массив напрямую или в data
      final dynamic data = response['data'] ?? response;
      
      if (data is List) {
        return data.map((json) => User.fromJson(json as Map<String, dynamic>)).toList();
      }
      
      return [];
    } catch (e) {
      rethrow;
    }
  }

  // Получить пользователя по ID
  Future<User> getUser(int userId) async {
    try {
      final response = await _apiService.get('users/$userId');
      return User.fromJson(response['user'] ?? response);
    } catch (e) {
      rethrow;
    }
  }
}