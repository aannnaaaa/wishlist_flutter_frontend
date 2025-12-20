import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import '../models/user.dart';

// Сервис для авторизации
class AuthService {
  final ApiService _apiService = ApiService();
  
  // Регистрация нового пользователя
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _apiService.post(
        'register', // endpoint в Laravel: /api/register
        {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
        needsAuth: false, // Регистрация без токена
      );
      
      // Сохраняем токен если он пришел
      if (response['token'] != null) {
        await _saveToken(response['token']);
      }
      
      return response;
    } catch (e) {
      rethrow;
    }
  }
  
  // Вход
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        'login', // endpoint: /api/login
        {
          'email': email,
          'password': password,
        },
        needsAuth: false,
      );
      
      // Сохраняем токен
      if (response['token'] != null) {
        await _saveToken(response['token']);
      }
      
      return response;
    } catch (e) {
      rethrow;
    }
  }
  
  // Выход
  Future<void> logout() async {
    try {
      await _apiService.post('logout', {});
      await _removeToken();
    } catch (e) {
      // Даже если запрос упал, удаляем токен локально
      await _removeToken();
      rethrow;
    }
  }
  
  // Получить текущего пользователя
  Future<User> getCurrentUser() async {
    try {
      final response = await _apiService.get('user'); // endpoint: /api/user
      return User.fromJson(response['user'] ?? response);
    } catch (e) {
      rethrow;
    }
  }
  
  // Обновить профиль
  Future<User> updateProfile({
    String? name,
    String? email,
    int? age,
    int? height,
    String? clothingSize,
    int? shoeSize,
    String? bio,
    String? avatar,
  }) async {
    try {
      final data = <String, dynamic>{};
      
      if (name != null) data['name'] = name;
      if (email != null) data['email'] = email;
      if (age != null) data['age'] = age;
      if (height != null) data['height'] = height;
      if (clothingSize != null) data['clothing_size'] = clothingSize;
      if (shoeSize != null) data['shoe_size'] = shoeSize;
      if (bio != null) data['bio'] = bio;
      if (avatar != null) data['avatar'] = avatar;
      
      final response = await _apiService.put('user/profile', data);
      return User.fromJson(response['user'] ?? response);
    } catch (e) {
      rethrow;
    }
  }
  
  // Проверка авторизован ли пользователь
  Future<bool> isAuthenticated() async {
    final token = await _getToken();
    return token != null && token.isNotEmpty;
  }
  
  // Сохранение токена
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }
  
  // Получение токена
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }
  
  // Удаление токена
  Future<void> _removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }
}
