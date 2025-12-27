import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// базовый сервис для api
class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';
  
  // получаем токен
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }
  
  // сохраняем токен
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }
  
  // удаляем токен (при выходе)
  Future<void> _removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }
  
  // получаем заголовк для запросов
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


  // гет запрос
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
  
  // пост запрос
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

  // delete запрос
  Future<Map<String, dynamic>> delete(String endpoint, {bool needsAuth = true}) async {
    try {
      final url = Uri.parse('$baseUrl/$endpoint');
      final headers = await _getHeaders(needsAuth: needsAuth);
      
      print('DELETE: $url');
      
      final response = await http.delete(url, headers: headers);
      
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('Ошибка: $e');
    }
  }

  // обработка ответа от сервера
  Map<String, dynamic> _handleResponse(http.Response response) {
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    
    // если пустой ответ
    if (response.body.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {'success': true};
      }
      throw ApiException('Пустой ответ от сервера');
    }
    
    // декодируем ответ
    final decoded = jsonDecode(response.body);
    
    // если ответ успешный
    if (response.statusCode >= 200 && response.statusCode < 300) {
      //  если пришел массив то оборачиваем его в объект
      if (decoded is List) {
        return {'data': decoded};
      }
      return decoded as Map<String, dynamic>;
    }

    // Если ошибка валидации
    if (response.statusCode == 422 && decoded is Map) {
      final data = decoded as Map<String, dynamic>;
      final errors = data['errors'] as Map<String, dynamic>?;
      if (errors != null && errors.isNotEmpty) {
        // берем первую ошибку
        final firstError = errors.values.first;
        final errorMessage = firstError is List ? firstError.first : firstError;
        throw ApiException(errorMessage.toString());
      }
    }
    
    // если неавторизован
    if (response.statusCode == 401) {
      throw ApiException('Необходима авторизация');
    }
    
    // если нет прав
    if (response.statusCode == 403) {
      throw ApiException('Доступ запрещен');
    }
    
    // если не найдено
    if (response.statusCode == 404) {
      throw ApiException('Ресурс не найден');
    }
    
    // остальные ошибки
    final message = decoded is Map 
        ? (decoded['message'] ?? 'Произошла ошибка')
        : 'Произошла ошибка';
    throw ApiException(message.toString());
  }
}

// класс для исключений
class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  
  @override
  String toString() => message;
}