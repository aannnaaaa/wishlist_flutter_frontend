import 'api_service.dart';
import '../models/user.dart';

class UserService {
  final ApiService _apiService = ApiService();

  // поиск пользователей
  Future<List<User>> searchUsers(String query) async {
    try {
      if (query.trim().isEmpty) {
        return [];
      }

      // кодируем запрос
      final encodedQuery = Uri.encodeQueryComponent(query.trim());

      final response = await _apiService.get('users/search?query=$encodedQuery');

      final dynamic rawData = response['data'] ?? response;

      if (rawData is List) {
        return rawData
            .map((json) => User.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      return [];
    } catch (e) {
      rethrow;
    }
  }
  Future<List<User>> getAllUsers() async {
    final response = await _apiService.get('users');

    final List data = response['data'];
    print(response);

    return data
        .map((e) => User.fromJson(e as Map<String, dynamic>))
        .toList();
  }



  //профиль друга
  Future<Map<String, dynamic>> getFriendProfile(int userId) async {
    final response = await _apiService.get('friends/$userId/profile');
    return response;
  }


  //получить данные конкретного пользователя
  Future<User> getUser(int userId) async {
    try {
      final response = await _apiService.get('users/$userId');

      final userJson = response['user'] ?? response;

      return User.fromJson(userJson as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

}