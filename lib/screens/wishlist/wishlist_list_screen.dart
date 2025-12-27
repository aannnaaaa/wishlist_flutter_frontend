import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/wishlist.dart';
import '../../services/wishlist_service.dart';

class WishlistListScreen extends StatefulWidget {
  final VoidCallback? onCreateWishlist;

  const WishlistListScreen({super.key, this.onCreateWishlist});

  @override
  State<WishlistListScreen> createState() => WishlistListScreenState();
}

class WishlistListScreenState extends State<WishlistListScreen> {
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
          SnackBar(content: Text('Ошибка загрузки вишлистов: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _wishlists.isEmpty
        ? _buildEmptyState()
        : _buildWishlistList();
  }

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
            onPressed: widget.onCreateWishlist ?? showCreateWishlistDialog,
            icon: const Icon(Icons.add),
            label: const Text('Создать вишлист'),
          ),
        ],
      ),
    );
  }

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
            onEdit: () async {
              final updated = await Navigator.pushNamed(
                context,
                '/edit-wishlist',
                arguments: wishlist.id,
              );
              if (updated != null) {
                _loadWishlists();
              }
            },
            onDelete: () => _deleteWishlist(wishlist.id),
          );
        },
      ),
    );
  }

  // создание вишлиста
  void showCreateWishlistDialog() {
    Navigator.pushNamed(context, '/add-wishlist').then((_) {
      _loadWishlists();
    });
  }

  // удаление вишлиста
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
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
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
            SnackBar(content: Text('Ошибка удаления: $e')),
          );
        }
      }
    }
  }
}

// карточка вишлиста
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

  Color _getThemeColor() {
    switch (wishlist.privacy) {
      case WishlistPrivacy.public:
        return Colors.green.shade600;
      case WishlistPrivacy.friends:
        return AppColors.primary;
      case WishlistPrivacy.private:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 6,
      shadowColor: AppColors.primary.withOpacity(0.15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: _getThemeColor().withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.celebration,
                  size: 40,
                  color: _getThemeColor(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            wishlist.name,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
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
                    if (wishlist.description != null && wishlist.description!.isNotEmpty) ...[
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
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(_getPrivacyIcon(), size: 18, color: AppColors.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          _getPrivacyLabel(),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Icon(Icons.arrow_forward_ios, size: 18, color: AppColors.textSecondary),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}