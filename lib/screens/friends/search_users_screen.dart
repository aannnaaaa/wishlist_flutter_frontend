import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/user.dart';
import '../../services/user_service.dart';
import '../../services/friendship_service.dart';

class SearchUsersScreen extends StatefulWidget {
  const SearchUsersScreen({super.key});

  @override
  State<SearchUsersScreen> createState() => _SearchUsersScreenState();
}

class _SearchUsersScreenState extends State<SearchUsersScreen> {
  final _userService = UserService();
  final _friendshipService = FriendshipService();
  final _searchController = TextEditingController();

  List<User> _results = [];
  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadAllUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAllUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final users = await _userService.getAllUsers();
      setState(() => _results = users);
    } catch (e) {
      setState(() => _errorMessage = 'Ошибка загрузки пользователей');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _performSearch() async {
    final query = _searchController.text.trim();

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      if (query.isEmpty) {
        final users = await _userService.getAllUsers();
        setState(() => _results = users);
      } else {
        final users = await _userService.searchUsers(query);
        setState(() => _results = users);
      }
    } catch (e) {
      setState(() => _errorMessage = 'Ошибка поиска');
    } finally {
      setState(() => _isLoading = false);
    }
  }


  Future<void> _sendFriendRequest(User user) async {
    try {
      await _friendshipService.addFriend(user.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Заявка отправлена ${user.name}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Не удалось отправить заявку: $e'),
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
        title: const Text('Поиск друзей'),
      ),
      body: Column(
        children: [
          // Поле поиска
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Имя или email',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _performSearch(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _performSearch,
                  child: const Text('Найти'),
                ),
              ],
            ),
          ),

          // сообщение об ошибке
          if (_errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(_errorMessage, style: const TextStyle(color: Colors.red)),
            ),

          // результаты
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _results.isEmpty
                ? const Center(child: Text('Введите запрос для поиска'))
                : ListView.builder(
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final user = _results[index];

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 30,
                      backgroundImage: user.avatar != null && user.avatar!.isNotEmpty
                          ? NetworkImage(user.avatar!)
                          : null,
                      child: user.avatar == null || user.avatar!.isEmpty
                          ? Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                        style: const TextStyle(fontSize: 24),
                      )
                          : null,
                    ),
                    title: Text(user.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.email),
                        
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.person_add, color: AppColors.primary),
                      onPressed: () => _sendFriendRequest(user),
                      tooltip: 'Добавить в друзья',
                    ),
                    onTap: () {
                      Navigator.pushNamed(context, '/friend-profile', arguments: user.id);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}