import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Базовый сервис для работы с API
class ApiService {
  // ВАЖНО: Замени на адрес своего Laravel API
  // Для локального тестирования:
  // - Android эмулятор: 'http://10.0.2.2:8000/api'
  // - iOS симулятор: 'http://localhost:8000/api'
  // - Реальное устройство: 'http://192.168.X.X:8000/api' (IP твоего компьютера)
  // - Flutter Web: 'http://localhost:8000/api'
  static const String baseUrl = 'http://10.0.2.2:8000/api';
  
  // Получаем токен авторизации из локального хранилища
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }
  
  // Сохраняем токен
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }
  
  // Удаляем токен (при выходе)
  Future<void> _removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }
  
  // Получаем headers для запросов
  Future<Map<String, String>> _getHeaders({bool needsAuth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (needsAuth) {
      final token = await _getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    
    return headers;
  }
  
  // GET запрос
  Future<Map<String, dynamic>> get(String endpoint, {bool needsAuth = true}) async {
    try {
      final url = Uri.parse('$baseUrl/$endpoint');
      final headers = await _getHeaders(needsAuth: needsAuth);
      
      print('GET: $url');
      
      final response = await http.get(url, headers: headers);
      
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('Ошибка сети: $e');
    }
  }
  
  // POST запрос
  Future<Map<String, dynamic>> post(
    String endpoint, 
    Map<String, dynamic> data, 
    {bool needsAuth = true}
  ) async {
    try {
      final url = Uri.parse('$baseUrl/$endpoint');
      final headers = await _getHeaders(needsAuth: needsAuth);
      
      print('POST: $url');
      print('Data: $data');
      
      final response = await http.post(
        url, 
        headers: headers,
        body: jsonEncode(data),
      );
      
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('Ошибка сети: $e');
    }
  }
  
  // PUT запрос (для обновления данных)
  Future<Map<String, dynamic>> put(
    String endpoint, 
    Map<String, dynamic> data,
    {bool needsAuth = true}
  ) async {
    try {
      final url = Uri.parse('$baseUrl/$endpoint');
      final headers = await _getHeaders(needsAuth: needsAuth);
      
      print('PUT: $url');
      print('Data: $data');
      
      final response = await http.put(
        url, 
        headers: headers,
        body: jsonEncode(data),
      );
      
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('Ошибка сети: $e');
    }
  }
  
  // DELETE запрос
  Future<Map<String, dynamic>> delete(String endpoint, {bool needsAuth = true}) async {
    try {
      final url = Uri.parse('$baseUrl/$endpoint');
      final headers = await _getHeaders(needsAuth: needsAuth);
      
      print('DELETE: $url');
      
      final response = await http.delete(url, headers: headers);
      
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('Ошибка сети: $e');
    }
  }
  
  // ✅ ИСПРАВЛЕН - правильная обработка ответа от сервера
  Map<String, dynamic> _handleResponse(http.Response response) {
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    
    // Если ответ пустой
    if (response.body.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {'success': true};
      }
      throw ApiException('Пустой ответ от сервера');
    }
    
    // Декодируем ответ
    final decoded = jsonDecode(response.body);
    
    // Если ответ успешный (200-299)
    if (response.statusCode >= 200 && response.statusCode < 300) {
      // ✅ НОВОЕ - если пришел массив (Laravel вернул коллекцию напрямую)
      // оборачиваем его в объект для единообразной обработки
      if (decoded is List) {
        return {'data': decoded};
      }
      return decoded as Map<String, dynamic>;
    }
    
    // ✅ УЛУЧШЕНА обработка ошибок
    // Если ошибка валидации (422)
    if (response.statusCode == 422 && decoded is Map) {
      final data = decoded as Map<String, dynamic>;
      final errors = data['errors'] as Map<String, dynamic>?;
      if (errors != null && errors.isNotEmpty) {
        // Берем первую ошибку
        final firstError = errors.values.first;
        final errorMessage = firstError is List ? firstError.first : firstError;
        throw ApiException(errorMessage.toString());
      }
    }
    
    // Если неавторизован (401)
    if (response.statusCode == 401) {
      throw ApiException('Необходима авторизация');
    }
    
    // Если нет прав (403)
    if (response.statusCode == 403) {
      throw ApiException('Доступ запрещен');
    }
    
    // Если не найдено (404)
    if (response.statusCode == 404) {
      throw ApiException('Ресурс не найден');
    }
    
    // Остальные ошибки
    final message = decoded is Map 
        ? (decoded['message'] ?? 'Произошла ошибка')
        : 'Произошла ошибка';
    throw ApiException(message.toString());
  }
}

// Класс для исключений API
class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  
  @override
  String toString() => message;
}