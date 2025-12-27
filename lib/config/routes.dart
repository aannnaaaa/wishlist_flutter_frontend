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
import '../screens/friends/friend_wishlist_screen.dart';
import '../screens/notification/notification_screen.dart';
import '../screens/notification/notification_detail_screen.dart';
import '../models/wishlist_item.dart';
import '../models/app_notification.dart';
import '../screens/wishlist/add_edit_wishlist_screen.dart';

class AppRoutes {
  // названия маршрутов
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
  static const String friendWishlist = '/friend-wishlist';
  static const String notifications = '/notifications';
  static const String notificationDetail = '/notification-detail';
  static const String addWishlist = '/add-wishlist';
  static const String editWishlist = '/edit-wishlist';

  // генератор маршрутов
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
      case addWishlist:
        return MaterialPageRoute(
          builder: (_) => const AddEditWishlistScreen(), // wishlistId = null → создание
        );
      case editWishlist:
        final wishlistId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => AddEditWishlistScreen(wishlistId: wishlistId),
        );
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
        final args = settings.arguments as Map<String, dynamic>;
        final WishlistItem item = args['item'] as WishlistItem;
        final bool isOwner = args['isOwner'] as bool? ?? true;
        return MaterialPageRoute(
          builder: (_) => ItemDetailScreen(
            item: item,
            isOwner: isOwner,
          ),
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
      case friendWishlist:
        final wishlistId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => FriendWishlistScreen(wishlistId: wishlistId),
        );
      case notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case notificationDetail:
        final notification = settings.arguments as AppNotification;
        return MaterialPageRoute(
          builder: (_) => NotificationDetailScreen(notification: notification),
        );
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