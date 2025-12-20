import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/friendship.dart';
import '../../services/friendship_service.dart';

// Экран друзей
class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final _friendshipService = FriendshipService();
  
  List<Friendship> _friends = [];
  List<Friendship> _pendingRequests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final friends = await _friendshipService.getFriends();
      final pending = await _friendshipService.getPendingRequests();
      
      setState(() {
        _friends = friends;
        _pendingRequests = pending;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки: $e')),
        );
      }
    }
  }

  Future<void> _acceptFriend(int friendshipId) async {
    try {
      await _friendshipService.acceptFriend(friendshipId);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Заявка принята'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _rejectFriend(int friendshipId) async {
    try {
      await _friendshipService.rejectFriend(friendshipId);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Заявка отклонена')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Друзья'),
        automaticallyImplyLeading: false, // Убираем кнопку назад
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () async {
              final result = await Navigator.pushNamed(context, '/search-users');
              if (result == true) {
                _loadData();
              }
            },
            tooltip: 'Найти друзей',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: _buildContent(),
            ),
    );
  }

  Widget _buildContent() {
    if (_friends.isEmpty && _pendingRequests.isEmpty) {
      return _buildEmptyState();
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Заявки в друзья
        if (_pendingRequests.isNotEmpty) ...[
          Row(
            children: [
              Text(
                'Заявки',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_pendingRequests.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          ..._pendingRequests.map((friendship) => _FriendRequestCard(
            friendship: friendship,
            onAccept: () => _acceptFriend(friendship.id),
            onReject: () => _rejectFriend(friendship.id),
          )),
          
          const SizedBox(height: 24),
        ],
        
        // Список друзей
        Text(
          'Мои друзья (${_friends.length})',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        if (_friends.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 60,
                    color: AppColors.textHint,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'У вас пока нет друзей',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ..._friends.map((friendship) => _FriendCard(
            friendship: friendship,
            onTap: () {
              // Переход к профилю друга
              Navigator.pushNamed(
                context,
                '/friend-profile',
                arguments: friendship.friendId,
              );
            },
          )),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 100,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 24),
          Text(
            'У вас пока нет друзей',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Найдите друзей и начните делиться вишлистами',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              final result = await Navigator.pushNamed(context, '/search-users');
              if (result == true) {
                _loadData();
              }
            },
            icon: const Icon(Icons.person_add),
            label: const Text('Найти друзей'),
          ),
        ],
      ),
    );
  }
}

// Карточка заявки в друзья
class _FriendRequestCard extends StatelessWidget {
  final Friendship friendship;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _FriendRequestCard({
    required this.friendship,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Аватар
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              backgroundImage: friendship.friendAvatar != null
                  ? NetworkImage(friendship.friendAvatar!)
                  : null,
              child: friendship.friendAvatar == null
                  ? Text(
                      (friendship.friendName ?? 'U')[0].toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            
            // Информация
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    friendship.friendName ?? 'Пользователь',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Хочет добавить вас в друзья',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (friendship.friendEmail != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      friendship.friendEmail!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            // Кнопки действий
            IconButton(
              icon: const Icon(Icons.check_circle, color: AppColors.success),
              onPressed: onAccept,
              tooltip: 'Принять',
            ),
            IconButton(
              icon: const Icon(Icons.cancel, color: AppColors.error),
              onPressed: onReject,
              tooltip: 'Отклонить',
            ),
          ],
        ),
      ),
    );
  }
}

// Карточка друга
class _FriendCard extends StatelessWidget {
  final Friendship friendship;
  final VoidCallback onTap;

  const _FriendCard({
    required this.friendship,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Аватар
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                backgroundImage: friendship.friendAvatar != null
                    ? NetworkImage(friendship.friendAvatar!)
                    : null,
                child: friendship.friendAvatar == null
                    ? Text(
                        (friendship.friendName ?? 'U')[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 20,
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              
              // Информация
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      friendship.friendName ?? 'Пользователь',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (friendship.friendEmail != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        friendship.friendEmail!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.card_giftcard,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Посмотреть вишлисты',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Стрелка
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}