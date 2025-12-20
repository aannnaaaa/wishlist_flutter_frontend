import 'package:flutter/material.dart';
import 'config/theme.dart';
import 'config/routes.dart';
import 'services/auth_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wishlist App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      
      // Начинаем с экрана загрузки, который проверит авторизацию
      home: const SplashScreen(),
      
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}

// Экран загрузки с проверкой авторизации
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // Небольшая задержка для красоты
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    try {
      // Проверяем, авторизован ли пользователь
      final isAuthenticated = await _authService.isAuthenticated();

      if (isAuthenticated) {
        // Пробуем получить данные пользователя
        try {
          await _authService.getCurrentUser();
          // Если успешно - переходим на главный экран
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/home');
          }
        } catch (e) {
          // Токен невалидный - на экран входа
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/welcome');
          }
        }
      } else {
        // Не авторизован - на экран приветствия
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/welcome');
        }
      }
    } catch (e) {
      // При ошибке - на экран приветствия
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/welcome');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Иконка приложения
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.card_giftcard_rounded,
                size: 60,
                color: Colors.white,
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Название
            const Text(
              'Wishlist App',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            
            const SizedBox(height: 48),
            
            // Индикатор загрузки
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}