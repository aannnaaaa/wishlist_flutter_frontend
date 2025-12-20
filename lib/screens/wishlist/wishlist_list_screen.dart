import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/wishlist.dart';
import '../../services/wishlist_service.dart';

// Экран со списком вишлистов
class WishlistListScreen extends StatefulWidget {
  const WishlistListScreen({super.key});

  @override
  State<WishlistListScreen> createState() => _WishlistListScreenState();
}

class _WishlistListScreenState extends State<WishlistListScreen> {
  final _wishlistService = WishlistService();
  List<Wishlist> _wishlists = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWishlists();
  }

  Future<void> _loadWishlists() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final wishlists = await _wishlistService.getWishlists();
      setState(() {
        _wishlists = wishlists;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои вишлисты'),
        automaticallyImplyLeading: false, // Убираем кнопку назад
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Поиск
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Поиск (в разработке)')),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _wishlists.isEmpty
              ? _buildEmptyState()
              : _buildWishlistList(),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateWishlistDialog,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // Пустое состояние
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.card_giftcard_outlined,
            size: 80,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 16),
          Text(
            'У вас пока нет вишлистов',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Создайте первый вишлист!',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showCreateWishlistDialog,
            icon: const Icon(Icons.add),
            label: const Text('Создать вишлист'),
          ),
        ],
      ),
    );
  }

  // Список вишлистов
  Widget _buildWishlistList() {
    return RefreshIndicator(
      onRefresh: _loadWishlists,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _wishlists.length,
        itemBuilder: (context, index) {
          final wishlist = _wishlists[index];
          return _WishlistCard(
            wishlist: wishlist,
            onTap: () async {
              final result = await Navigator.pushNamed(
                context,
                '/wishlist-detail',
                arguments: wishlist.id,
              );
              if (result == true) {
                _loadWishlists();
              }
            },
            onEdit: () => _showEditWishlistDialog(wishlist),
            onDelete: () => _deleteWishlist(wishlist.id),
          );
        },
      ),
    );
  }

  // Диалог создания вишлиста
  void _showCreateWishlistDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    WishlistPrivacy privacy = WishlistPrivacy.friends;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Новый вишлист'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Название',
                    hintText: 'Например: День рождения',
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    labelText: 'Описание',
                    hintText: 'Необязательно',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<WishlistPrivacy>(
                  value: privacy,
                  decoration: const InputDecoration(
                    labelText: 'Приватность',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: WishlistPrivacy.public,
                      child: Text('Публичный'),
                    ),
                    DropdownMenuItem(
                      value: WishlistPrivacy.friends,
                      child: Text('Друзья'),
                    ),
                    DropdownMenuItem(
                      value: WishlistPrivacy.private,
                      child: Text('Приватный'),
                    ),
                  ],
                  onChanged: (value) {
                    setDialogState(() {
                      privacy = value!;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Введите название')),
                  );
                  return;
                }

                Navigator.pop(context);

                try {
                  await _wishlistService.createWishlist(
                    name: nameController.text,
                    description: descController.text.isEmpty
                        ? null
                        : descController.text,
                    privacy: privacy,
                  );
                  _loadWishlists();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Вишлист создан!')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ошибка: $e')),
                    );
                  }
                }
              },
              child: const Text('Создать'),
            ),
          ],
        ),
      ),
    );
  }

  // Диалог редактирования
  void _showEditWishlistDialog(Wishlist wishlist) {
    // TODO: Реализовать редактирование
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Редактирование (в разработке)')),
    );
  }

  // Удаление вишлиста
  Future<void> _deleteWishlist(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить вишлист?'),
        content: const Text('Это действие нельзя отменить'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _wishlistService.deleteWishlist(id);
        _loadWishlists();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Вишлист удален')),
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
}

// Карточка вишлиста
class _WishlistCard extends StatelessWidget {
  final Wishlist wishlist;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _WishlistCard({
    required this.wishlist,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  IconData _getPrivacyIcon() {
    switch (wishlist.privacy) {
      case WishlistPrivacy.public:
        return Icons.public;
      case WishlistPrivacy.friends:
        return Icons.people;
      case WishlistPrivacy.private:
        return Icons.lock;
    }
  }

  String _getPrivacyLabel() {
    switch (wishlist.privacy) {
      case WishlistPrivacy.public:
        return 'Публичный';
      case WishlistPrivacy.friends:
        return 'Друзья';
      case WishlistPrivacy.private:
        return 'Приватный';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      wishlist.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        onTap: onEdit,
                        child: const Row(
                          children: [
                            Icon(Icons.edit, size: 20),
                            SizedBox(width: 8),
                            Text('Редактировать'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        onTap: onDelete,
                        child: const Row(
                          children: [
                            Icon(Icons.delete, size: 20, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Удалить', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (wishlist.description != null) ...[
                const SizedBox(height: 8),
                Text(
                  wishlist.description!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    _getPrivacyIcon(),
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _getPrivacyLabel(),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}