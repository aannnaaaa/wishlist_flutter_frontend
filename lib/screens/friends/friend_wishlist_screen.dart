import 'package:flutter/material.dart';

import '../../config/theme.dart';
import '../../models/wishlist.dart';
import '../../models/wishlist_item.dart';
import '../../services/wishlist_service.dart';
import '../wishlist/item_detail_screen.dart';

class FriendWishlistScreen extends StatefulWidget {
  final int wishlistId;

  const FriendWishlistScreen({
    super.key,
    required this.wishlistId,
  });

  @override
  State<FriendWishlistScreen> createState() => _FriendWishlistScreenState();
}

class _FriendWishlistScreenState extends State<FriendWishlistScreen> {
  final WishlistService _wishlistService = WishlistService();

  Wishlist? _wishlist;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    setState(() => _isLoading = true);

    try {
      final wishlist = await _wishlistService.getWishlist(widget.wishlistId);

      setState(() {
        _wishlist = wishlist;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка загрузки вишлиста: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_wishlist == null) {
      return const Scaffold(
        body: Center(child: Text('Вишлист недоступен')),
      );
    }

    final items = _wishlist!.items ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(_wishlist!.name),
      ),
      body: items.isEmpty
          ? const Center(
        child: Text(
          'В этом вишлисте пока нет подарков',
          style: TextStyle(color: Colors.grey),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return _itemCard(item);
        },
      ),
    );
  }

  Widget _itemCard(WishlistItem item) {
    final bool isReserved = item.isReserved == true;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ItemDetailScreen(
                item: item,
                isOwner: false,
              ),
            ),
          );
          if (result == true) {
            _loadWishlist(); // обновляем после брони/отмены
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // иконка подарка
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.card_giftcard,
                  color: AppColors.primary,
                  size: 32,
                ),
              ),
              const SizedBox(width: 14),

              // название и цена
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.price != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${item.price!.toStringAsFixed(0)} ₽',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                    if (item.category != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.category!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // кнопка или статус брони
              if (isReserved)
                Icon(
                  Icons.lock_outline,
                  color: Colors.grey.shade700,
                  size: 32,
                )
              else
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: () => _reserveItem(item),
                    icon: const Icon(
                      Icons.bookmark_add,
                      color: Colors.white,
                      size: 26,
                    ),
                    tooltip: 'Забронировать',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _reserveItem(WishlistItem item) async {
    try {
      await _wishlistService.reserveItem(item.id, item.wishlistId);
      _loadWishlist();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка бронирования: $e')),
      );
    }
  }
}
