import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme.dart';
import '../../models/wishlist_item.dart';
import '../../services/auth_service.dart';
import '../../services/wishlist_service.dart';
import 'add_edit_item_screen.dart';

class ItemDetailScreen extends StatefulWidget {
  final WishlistItem item;
  final bool isOwner;

  const ItemDetailScreen({
    super.key,
    required this.item,
    required this.isOwner,
  });

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  final WishlistService _wishlistService = WishlistService();
  final AuthService _authService = AuthService();

  late WishlistItem _currentItem; // актуальная версия товара
  int? _currentUserId;
  bool _isProcessing = false;
  bool _isLoadingUser = true;

  @override
  @override
  void initState() {
    super.initState();
    _currentItem = widget.item;
    _loadCurrentUser();
    _refreshItem();
  }


  Future<void> _loadCurrentUser() async {
    try {
      final user = await _authService.getCurrentUser();
      setState(() {
        _currentUserId = user.id;
        _isLoadingUser = false;
      });
    } catch (e) {
      setState(() => _isLoadingUser = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки пользователя: $e')),
        );
      }
    }
  }

  Future<void> _refreshItem() async {
    setState(() => _isProcessing = true);
    try {
      final updatedItem = await _wishlistService.getItem(_currentItem.id);
      setState(() {
        _currentItem = updatedItem;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка обновления товара: $e')),
        );
      }
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _reserve() async {
    setState(() => _isProcessing = true);
    try {
      await _wishlistService.reserveItem(_currentItem.id, _currentItem.wishlistId);
      await _refreshItem();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Подарок успешно забронирован!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка бронирования: $e')),
        );
      }
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _unreserve() async {
    setState(() => _isProcessing = true);
    try {
      await _wishlistService.unreserveItem(_currentItem.id, _currentItem.wishlistId);
      await _refreshItem();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Бронь успешно снята')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка отмены брони: $e')),
        );
      }
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _deleteItem() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить подарок?'),
        content: const Text('Это действие нельзя отменить.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _wishlistService.deleteItem(_currentItem.id, _currentItem.wishlistId);
        if (mounted) {
          Navigator.pop(context, true); // обновить список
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

  void _openLink(String url) {
    Clipboard.setData(ClipboardData(text: url));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ссылка скопирована в буфер обмена')),
    );
  }

  String _getPriorityLabel(ItemPriority priority) {
    switch (priority) {
      case ItemPriority.high:
        return 'Высокий';
      case ItemPriority.medium:
        return 'Средний';
      case ItemPriority.low:
        return 'Низкий';
    }
  }

  Color _getPriorityColor(ItemPriority priority) {
    switch (priority) {
      case ItemPriority.high:
        return AppColors.error;
      case ItemPriority.medium:
        return AppColors.warning;
      case ItemPriority.low:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingUser) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final bool isReservedByMe = _currentItem.isReserved == true && _currentItem.reservedByUserId == _currentUserId;
    final bool isReservedBySomeoneElse = _currentItem.isReserved == true && _currentItem.reservedByUserId != _currentUserId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали подарка'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Поделиться (в разработке)')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // изображение
            Container(
              width: double.infinity,
              height: 300,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                border: Border(bottom: BorderSide(color: AppColors.divider)),
              ),
              child: Center(
                child: Icon(
                  Icons.card_giftcard,
                  size: 120,
                  color: AppColors.primary.withOpacity(0.5),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // название + статус брони
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          _currentItem.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      if (_currentItem.isReserved == true)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.bookmark, size: 16, color: AppColors.success),
                              const SizedBox(width: 4),
                              Text(
                                'Забронировано',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),

                  if (_currentItem.price != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      '${_currentItem.price!.toStringAsFixed(0)} ₽',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // инфо карточка
                  _InfoCard(
                    children: [
                      if (_currentItem.category != null)
                        _InfoRow(
                          icon: Icons.category,
                          label: 'Категория',
                          value: _currentItem.category!,
                        ),
                      _InfoRow(
                        icon: Icons.priority_high,
                        label: 'Приоритет',
                        value: _getPriorityLabel(_currentItem.priority),
                        valueColor: _getPriorityColor(_currentItem.priority),
                      ),
                      if (_currentItem.link != null)
                        _InfoRow(
                          icon: Icons.link,
                          label: 'Ссылка',
                          value: 'Перейти',
                          onTap: () => _openLink(_currentItem.link!),
                          valueColor: AppColors.primary,
                        ),
                    ],
                  ),

                  if (_currentItem.description != null) ...[
                    const SizedBox(height: 24),
                    Text('Описание', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      _currentItem.description!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],

                  const SizedBox(height: 32),

                  // КНОПКИ
                  if (widget.isOwner) ...[
                    // владелец — редактировать / удалить
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.edit),
                        label: const Text('Редактировать'),
                        onPressed: _isProcessing
                            ? null
                            : () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddEditItemScreen(
                                wishlistId: _currentItem.wishlistId,
                                item: _currentItem,
                              ),
                            ),
                          );
                          if (result == true && mounted) {
                            Navigator.pop(context, true);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        label: const Text('Удалить', style: TextStyle(color: Colors.red)),
                        onPressed: _isProcessing ? null : _deleteItem,
                      ),
                    ),
                  ] else ...[
                    // не владелец — бронирование
                    if (isReservedBySomeoneElse)
                      const Center(
                        child: Chip(
                          avatar: Icon(Icons.lock, color: Colors.grey),
                          label: Text('Забронирован кем-то другим'),
                          backgroundColor: Color(0xFFE0E0E0),
                        ),
                      )
                    else if (isReservedByMe)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                          onPressed: _isProcessing ? null : _unreserve,
                          child: _isProcessing
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.red))
                              : const Text('Отменить бронь'),
                        ),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isProcessing ? null : _reserve,
                          child: _isProcessing
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text('Забронировать'),
                        ),
                      ),
                  ],

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// карточка информации
class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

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
      child: Column(children: children),
    );
  }
}

// строка информации
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final VoidCallback? onTap;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            Icon(Icons.arrow_forward_ios, size: 12, color: valueColor ?? AppColors.textSecondary),
          ],
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(8), child: content);
    }
    return content;
  }
}