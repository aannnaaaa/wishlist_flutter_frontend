import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import '../models/user.dart';

// сервис для авторизации
class AuthService {
  final ApiService _apiService = ApiService();
  
  // регистрация нового пользователя
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _apiService.post(
        'register',
        {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
        needsAuth: false, // регистрация без токена
      );
      
      // сохраняем токен если он пришел
      if (response['token'] != null) {
        await _saveToken(response['token']);
      }
      
      return response;
    } catch (e) {
      rethrow;
    }
  }
  
  // вход
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        'login', //api/login
        {
          'email': email,
          'password': password,
        },
        needsAuth: false,
      );

      if (response['token'] != null) {
        await _saveToken(response['token']);
      }
      
      return response;
    } catch (e) {
      rethrow;
    }
  }
  
  // выход
  Future<void> logout() async {
    try {
      await _apiService.post('logout', {});
      await _removeToken();
    } catch (e) {
      // даже если запрос упал, удаляем токен локально
      await _removeToken();
      rethrow;
    }
  }
  
  // получить текущего пользователя
  Future<User> getCurrentUser() async {
    try {
      final response = await _apiService.get('user');
      final userJson = response['user'] ?? response;
      return User.fromJson(userJson);

    } catch (e) {
      rethrow;
    }
  }
  
  // обновить профиль
  Future<void> updateProfile({
    String? name,
    String? email,
    int? age,
    int? height,
    String? clothingSize,
    int? shoeSize,
    String? bio,
    File? avatarFile,
  }) async {
    final token = await _getToken();
    var uri = Uri.parse('${ApiService.baseUrl}/user/profile');

    print('--- Update Profile Request ---');
    print('URL: $uri');
    print('Token: $token');

    var request = http.MultipartRequest('POST', uri);

    // добавляем поля
    if (name != null) request.fields['name'] = name;
    if (email != null) request.fields['email'] = email;
    if (age != null) request.fields['age'] = age.toString();
    if (height != null) request.fields['height'] = height.toString();
    if (clothingSize != null) request.fields['clothing_size'] = clothingSize;
    if (shoeSize != null) request.fields['shoe_size'] = shoeSize.toString();
    if (bio != null) request.fields['bio'] = bio;

    print('Fields: ${request.fields}');

    // добавляем файл аватара
    if (avatarFile != null) {
      request.files.add(await http.MultipartFile.fromPath('avatar', avatarFile.path));
      print('Avatar file path: ${avatarFile.path}');
    }

    // заголовки
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.headers['Accept'] = 'application/json'; // чтобы Laravel возвращал JSON

    print('Headers: ${request.headers}');

    // отправка запроса
    var streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    print('--- Update Profile Response ---');
    print('Status code: ${response.statusCode}');
    print('Body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Ошибка обновления профиля: ${response.statusCode} ${response.body}');
    }
  }





  // проверка авторизован ли пользователь
  Future<bool> isAuthenticated() async {
    final token = await _getToken();
    return token != null && token.isNotEmpty;
  }
  
  // сохранение токена
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }
  
  // получение токена
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }
  
  // удаление токена
  Future<void> _removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }
}
