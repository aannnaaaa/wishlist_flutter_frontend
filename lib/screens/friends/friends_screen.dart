import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/friendship.dart';
import '../../services/friendship_service.dart';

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
    setState(() => _isLoading = true);

    try {
      final friends = await _friendshipService.getFriends();
      final pending = await _friendshipService.getPendingRequests();

      setState(() {
        _friends = friends.where((f) => f.status == FriendshipStatus.accepted).toList();
        _pendingRequests = pending;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки друзей: $e')),
        );
      }
    }
  }

  Future<void> _acceptRequest(Friendship request) async {
    try {
      await _friendshipService.acceptFriend(request.id);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Заявка принята!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }

  Future<void> _rejectRequest(Friendship request) async {
    try {
      await _friendshipService.rejectFriend(request.id);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Заявка отклонена')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }

  Future<void> _removeFriend(Friendship friend) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить друга?'),
        content: Text('Вы уверены, что хотите удалить ${friend.displayName} из друзей?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _friendshipService.removeFriend(friend.id);
        _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Друг удален')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Ошибка: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Заявки в друзья
            if (_pendingRequests.isNotEmpty) ...[
              const Text(
                'Заявки в друзья',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ..._pendingRequests.map((request) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: request.friendAvatar != null
                        ? NetworkImage(request.friendAvatar!)
                        : null,
                    child: request.friendAvatar == null
                        ? Text(request.friendName?[0] ?? '?')
                        : null,
                  ),
                  title: Text(request.friendName ?? 'Пользователь'),
                  subtitle: request.friendEmail != null
                      ? Text(request.friendEmail!)
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.green),
                        onPressed: () => _acceptRequest(request),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () => _rejectRequest(request),
                      ),
                    ],
                  ),
                ),
              )),
              const SizedBox(height: 24),
            ],

            // список друзей
            const Text(
              'Мои друзья',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            if (_friends.isEmpty && _pendingRequests.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'У вас пока нет друзей. Найдите кого-нибудь!',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ..._friends.map((friend) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: friend.friendAvatar != null
                        ? NetworkImage(friend.friendAvatar!)
                        : null,
                    child: friend.friendAvatar == null
                        ? Text(friend.friendName?[0] ?? '?')
                        : null,
                  ),
                  title: Text(friend.friendName ?? 'Друг'),
                  subtitle: friend.friendEmail != null
                      ? Text(friend.friendEmail!)
                      : null,
                  trailing: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _removeFriend(friend),
                    child: const Padding(
                      padding: EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.delete_outline,
                        size: 24,
                      ),
                    ),
                  ),

                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/friend-profile',
                      arguments: friend.friendId,
                    );
                  },
                ),
              )),
          ],
        ),
      ),
    );
  }
}