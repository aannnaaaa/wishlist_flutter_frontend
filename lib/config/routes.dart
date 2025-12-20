import 'package:flutter/material.dart';
import '../screens/auth/welcome_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/wishlist/wishlist_list_screen.dart';
import '../screens/wishlist/wishlist_detail_screen.dart';
import '../screens/wishlist/add_edit_item_screen.dart';
import '../screens/wishlist/item_detail_screen.dart';
import '../screens/friends/friends_screen.dart';
import '../screens/friends/search_users_screen.dart';
import '../screens/friends/friend_profile_screen.dart';
import '../screens/notification_screen.dart';
import '../models/wishlist_item.dart';

// Класс для управления маршрутами приложения
class AppRoutes {
  // Названия маршрутов
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String wishlists = '/wishlists';
  static const String wishlistDetail = '/wishlist-detail';
  static const String addItem = '/add-item';
  static const String editItem = '/edit-item';
  static const String itemDetail = '/item-detail';
  static const String friends = '/friends';
  static const String searchUsers = '/search-users';
  static const String friendProfile = '/friend-profile';
  static const String notifications = '/notifications';

  // Генератор маршрутов
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeScreen());
        
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
        
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
        
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
        
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
        
      case editProfile:
        return MaterialPageRoute(builder: (_) => const EditProfileScreen());
        
      case wishlists:
        return MaterialPageRoute(builder: (_) => const WishlistListScreen());
        
      case wishlistDetail:
        final wishlistId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => WishlistDetailScreen(wishlistId: wishlistId),
        );
        
      case addItem:
        final wishlistId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => AddEditItemScreen(wishlistId: wishlistId),
        );
        
      case editItem:
        final item = settings.arguments as WishlistItem;
        return MaterialPageRoute(
          builder: (_) => AddEditItemScreen(
            wishlistId: item.wishlistId,
            item: item,
          ),
        );
        
      case itemDetail:
        final item = settings.arguments as WishlistItem;
        return MaterialPageRoute(
          builder: (_) => ItemDetailScreen(item: item),
        );
        
      case friends:
        return MaterialPageRoute(builder: (_) => const FriendsScreen());
        
      case searchUsers:
        return MaterialPageRoute(builder: (_) => const SearchUsersScreen());
        
      case friendProfile:
        final userId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => FriendProfileScreen(userId: userId),
        );
        
      case notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
        
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Маршрут ${settings.name} не найден'),
            ),
          ),
        );
    }
  }
}