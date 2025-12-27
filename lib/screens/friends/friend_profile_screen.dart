// lib/screens/friends/friend_profile_screen.dart

import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/user.dart';
import '../../models/wishlist.dart';
import '../../services/api_service.dart';
import '../../services/user_service.dart';
import 'friend_wishlist_screen.dart';

class FriendProfileScreen extends StatefulWidget {
  final int userId;

  const FriendProfileScreen({super.key, required this.userId});

  @override
  State<FriendProfileScreen> createState() => _FriendProfileScreenState();
}

class _FriendProfileScreenState extends State<FriendProfileScreen> {
  final UserService _userService = UserService();
  User? _user;
  List<Wishlist> _wishlists = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFriendProfile();
  }

  Future<void> _loadFriendProfile() async {
    setState(() => _isLoading = true);
    try {
      final response = await _userService.getFriendProfile(widget.userId);
      print('Friend profile response: $response');

      final user = User.fromJson(response['user']);
      final wishlists = (response['wishlists'] as List)
          .map((w) => Wishlist.fromJson(w))
          .toList();

      setState(() {
        _user = user;
        _wishlists = wishlists;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _user = null;
      });

      if (e is ApiException) {
        if (e.message.contains('Доступ запрещен') ||
            e.message.contains('это не ваш друг')) {
          return;
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Не удалось загрузить профиль. Попробуйте позже.'),
            backgroundColor: Colors.red[700],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_user == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('Профиль'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline,
                size: 80,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 24),
              Text(
                'Профиль недоступен',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'Вы сможете увидеть профиль и вишлисты этого пользователя только после того, как вы станете друзьями.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_user!.name),
      ),
      body: RefreshIndicator(
        onRefresh: _loadFriendProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Аватар
              CircleAvatar(
                radius: 50,
                backgroundColor: AppColors.primary.withOpacity(0.2),
                backgroundImage:
                _user!.avatar != null ? NetworkImage(_user!.avatar!) : null,
                child: _user!.avatar == null
                    ? Text(
                  _user!.name[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                )
                    : null,
              ),
              const SizedBox(height: 16),

              // Имя
              Text(
                _user!.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),

              // Email
              Text(
                _user!.email,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),

              // био
              if (_user!.bio != null && _user!.bio!.isNotEmpty) ...[
                _InfoSection(
                  title: 'О себе',
                  child: Text(
                    _user!.bio!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(height: 16),
              ],

              _InfoSection(
                title: 'Основная информация',
                child: Column(
                  children: [
                    if (_user!.age != null)
                      _InfoRow(
                        icon: Icons.cake,
                        label: 'Возраст',
                        value: '${_user!.age} лет',
                      ),
                    if (_user!.height != null)
                      _InfoRow(
                        icon: Icons.height,
                        label: 'Рост',
                        value: '${_user!.height} см',
                      ),
                    if (_user!.clothingSize != null)
                      _InfoRow(
                        icon: Icons.checkroom,
                        label: 'Размер одежды',
                        value: _user!.clothingSize!,
                      ),
                    if (_user!.shoeSize != null)
                      _InfoRow(
                        icon: Icons.shopping_bag,
                        label: 'Размер обуви',
                        value: '${_user!.shoeSize}',
                      ),
                    if (_user!.age == null &&
                        _user!.height == null &&
                        _user!.clothingSize == null &&
                        _user!.shoeSize == null)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Нет дополнительной информации',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              _InfoSection(
                title: 'Вишлисты',
                child: _wishlists.isEmpty
                    ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Нет вишлистов',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
                    : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _wishlists.length,
                  itemBuilder: (context, index) {
                    final w = _wishlists[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(
                          w.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: w.description != null
                            ? Text(
                          w.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        )
                            : null,
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FriendWishlistScreen(
                                wishlistId: w.id,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}


class _InfoSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _InfoSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}