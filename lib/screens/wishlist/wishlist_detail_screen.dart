import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/wishlist.dart';
import '../../models/wishlist_item.dart';
import '../../services/wishlist_service.dart';

// Экран деталей вишлиста (со списком товаров)
class WishlistDetailScreen extends StatefulWidget {
  final int wishlistId;

  const WishlistDetailScreen({
    super.key,
    required this.wishlistId,
  });

  @override
  State<WishlistDetailScreen> createState() => _WishlistDetailScreenState();
}

class _WishlistDetailScreenState extends State<WishlistDetailScreen> {
  final _wishlistService = WishlistService();
  Wishlist? _wishlist;
  List<WishlistItem> _items = [];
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
      final wishlist = await _wishlistService.getWishlist(widget.wishlistId);
      final items = await _wishlistService.getWishlistItems(widget.wishlistId);
      
      setState(() {
        _wishlist = wishlist;
        _items = items;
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
        title: Text(_wishlist?.name ?? 'Вишлист'),
        actions: [
          if (_wishlist != null)
            PopupMenuButton(
              itemBuilder: (context) => [
                PopupMenuItem(
                  onTap: () {
                    // TODO: Редактирование вишлиста
                    Future.delayed(Duration.zero, () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Редактирование (в разработке)')),
                      );
                    });
                  },
                  child: const Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 8),
                      Text('Редактировать'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  onTap: () => _deleteWishlist(),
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildContent(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddItem(),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Добавить товар', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildContent() {
    if (_wishlist == null) {
      return const Center(child: Text('Вишлист не найден'));
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: Column(
        children: [
          // Заголовок с описанием
          if (_wishlist!.description != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                border: Border(
                  bottom: BorderSide(color: AppColors.divider),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _wishlist!.description!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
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
                      Text(
                        '${_items.length} товаров',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // Список товаров
          Expanded(
            child: _items.isEmpty
                ? _buildEmptyState()
                : _buildItemsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 80,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 16),
          Text(
            'Список желаний пуст',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Добавьте первый товар!',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList() {
    // Группируем по приоритету
    final highPriority = _items.where((i) => i.priority == ItemPriority.high).toList();
    final mediumPriority = _items.where((i) => i.priority == ItemPriority.medium).toList();
    final lowPriority = _items.where((i) => i.priority == ItemPriority.low).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (highPriority.isNotEmpty) ...[
          _PriorityHeader(
            priority: ItemPriority.high,
            count: highPriority.length,
          ),
          const SizedBox(height: 8),
          ...highPriority.map((item) => _ItemCard(
            item: item,
            onTap: () => _navigateToItemDetail(item),
            onEdit: () => _navigateToEditItem(item),
            onDelete: () => _deleteItem(item.id),
            onReserve: () => _toggleReservation(item),
          )),
          const SizedBox(height: 16),
        ],
        if (mediumPriority.isNotEmpty) ...[
          _PriorityHeader(
            priority: ItemPriority.medium,
            count: mediumPriority.length,
          ),
          const SizedBox(height: 8),
          ...mediumPriority.map((item) => _ItemCard(
            item: item,
            onTap: () => _navigateToItemDetail(item),
            onEdit: () => _navigateToEditItem(item),
            onDelete: () => _deleteItem(item.id),
            onReserve: () => _toggleReservation(item),
          )),
          const SizedBox(height: 16),
        ],
        if (lowPriority.isNotEmpty) ...[
          _PriorityHeader(
            priority: ItemPriority.low,
            count: lowPriority.length,
          ),
          const SizedBox(height: 8),
          ...lowPriority.map((item) => _ItemCard(
            item: item,
            onTap: () => _navigateToItemDetail(item),
            onEdit: () => _navigateToEditItem(item),
            onDelete: () => _deleteItem(item.id),
            onReserve: () => _toggleReservation(item),
          )),
        ],
        const SizedBox(height: 80), // Отступ для FAB
      ],
    );
  }

  IconData _getPrivacyIcon() {
    switch (_wishlist!.privacy) {
      case WishlistPrivacy.public:
        return Icons.public;
      case WishlistPrivacy.friends:
        return Icons.people;
      case WishlistPrivacy.private:
        return Icons.lock;
    }
  }

  String _getPrivacyLabel() {
    switch (_wishlist!.privacy) {
      case WishlistPrivacy.public:
        return 'Публичный';
      case WishlistPrivacy.friends:
        return 'Друзья';
      case WishlistPrivacy.private:
        return 'Приватный';
    }
  }

  Future<void> _navigateToAddItem() async {
    final result = await Navigator.pushNamed(
      context,
      '/add-item',
      arguments: widget.wishlistId,
    );
    if (result == true) {
      _loadData();
    }
  }

  Future<void> _navigateToEditItem(WishlistItem item) async {
    final result = await Navigator.pushNamed(
      context,
      '/edit-item',
      arguments: item,
    );
    if (result == true) {
      _loadData();
    }
  }

  void _navigateToItemDetail(WishlistItem item) {
    Navigator.pushNamed(
      context,
      '/item-detail',
      arguments: item,
    );
  }

  Future<void> _deleteItem(int itemId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить товар?'),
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
        await _wishlistService.deleteItem(itemId, widget.wishlistId);
        _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Товар удален')),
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

  Future<void> _deleteWishlist() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить вишлист?'),
        content: const Text('Все товары из этого списка будут удалены'),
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
        await _wishlistService.deleteWishlist(widget.wishlistId);
        if (mounted) {
          Navigator.pop(context, true); // Возвращаемся назад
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

  Future<void> _toggleReservation(WishlistItem item) async {
    try {
      if (item.isReserved == true) {
        await _wishlistService.unreserveItem(item.id, widget.wishlistId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Бронирование отменено')),
          );
        }
      } else {
        await _wishlistService.reserveItem(item.id, widget.wishlistId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Товар забронирован')),
          );
        }
      }
      _loadData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }
}

// Заголовок приоритета
class _PriorityHeader extends StatelessWidget {
  final ItemPriority priority;
  final int count;

  const _PriorityHeader({
    required this.priority,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;

    switch (priority) {
      case ItemPriority.high:
        label = 'Высокий приоритет';
        color = AppColors.error;
        break;
      case ItemPriority.medium:
        label = 'Средний приоритет';
        color = AppColors.warning;
        break;
      case ItemPriority.low:
        label = 'Низкий приоритет';
        color = AppColors.textSecondary;
        break;
    }

    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: color,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '($count)',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: color,
          ),
        ),
      ],
    );
  }
}

// Карточка товара
class _ItemCard extends StatelessWidget {
  final WishlistItem item;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onReserve;

  const _ItemCard({
    required this.item,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onReserve,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Иконка/изображение товара
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.card_giftcard,
                  color: AppColors.primary,
                  size: 30,
                ),
              ),
              const SizedBox(width: 12),
              
              // Информация о товаре
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.price != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${item.price!.toStringAsFixed(0)} ₽',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (item.category != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.category!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    if (item.isReserved == true) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.bookmark,
                            size: 14,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Забронировано',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              
              // Меню действий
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
                    onTap: onReserve,
                    child: Row(
                      children: [
                        Icon(
                          item.isReserved == true ? Icons.bookmark_remove : Icons.bookmark_add,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(item.isReserved == true ? 'Снять бронь' : 'Забронировать'),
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
        ),
      ),
    );
  }
}
