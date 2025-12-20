import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../wishlist/wishlist_list_screen.dart';
import '../profile/profile_screen.dart';
import '../friends/friends_screen.dart';
import '../notification_screen.dart';

// Главный экран с навигацией (Bottom Navigation Bar)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  
  // Список экранов для навигации
  final List<Widget> _screens = [
    const WishlistListScreen(),
    const FriendsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      // Блокируем кнопку "назад" на Android
      onWillPop: () async => false,
      child: Scaffold(
        body: _screens[_currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.card_giftcard),
              label: 'Вишлисты',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'Друзья',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Профиль',
            ),
          ],
        ),
      ),
    );
  }
}