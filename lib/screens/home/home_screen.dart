import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../wishlist/wishlist_list_screen.dart';
import '../friends/friends_screen.dart';
import '../profile/profile_screen.dart';
import '../notification/notification_screen.dart';
import '../../services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final _notificationService = NotificationService();
  int _unreadCount = 0;

  final GlobalKey<WishlistListScreenState> _wishlistScreenKey =
  GlobalKey<WishlistListScreenState>();

  @override
  void initState() {
    super.initState();
    _updateUnreadCount();
  }

  Future<void> _updateUnreadCount() async {
    final count = await _notificationService.getUnreadCount();
    if (mounted) {
      setState(() => _unreadCount = count);
    }
  }

  String _getTitle(int index) {
    switch (index) {
      case 0:
        return 'Мои вишлисты';
      case 1:
        return 'Друзья';
      case 2:
        return 'Профиль';
      default:
        return 'Wishlist App';
    }
  }

  List<Widget> _getActions(int index) {
    List<Widget> actions = [];

    switch (index) {
      case 0:
        actions.add(
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Поиск вишлистов (в разработке)')),
              );
            },
          ),
        );
        break;
      case 1:
        actions.add(
          IconButton(
            icon: const Icon(Icons.person_search),
            onPressed: () {
              Navigator.pushNamed(context, '/search-users');
            },
          ),
        );
        break;
      case 2:
        actions.add(
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, '/edit-profile');
            },
          ),
        );
        break;
    }

    actions.add(
      Stack(
        children: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              Navigator.pushNamed(context, '/notifications')
                  .then((_) => _updateUnreadCount());
            },
          ),
          if (_unreadCount > 0)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                child: Text(
                  '$_unreadCount',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );

    return actions;
  }

  Widget? _getFAB(int index) {
    if (index != 0) return null;

    return FloatingActionButton(
      onPressed: () {
        _wishlistScreenKey.currentState?.showCreateWishlistDialog();
      },
      backgroundColor: AppColors.primary,
      child: const Icon(Icons.add, color: Colors.white),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      WishlistListScreen(key: _wishlistScreenKey),
      const FriendsScreen(),
      const ProfileScreen(),
    ];

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_getTitle(_currentIndex)),
          actions: _getActions(_currentIndex),
          automaticallyImplyLeading: false,
        ),
        body: screens[_currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() => _currentIndex = index);
            _updateUnreadCount();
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
        floatingActionButton: _getFAB(_currentIndex),
      ),
    );
  }
}