import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/app_notification.dart';
import '../../services/notification_service.dart';
import '../../services/friendship_service.dart';
import '../../widgets/custom_button.dart';


class NotificationDetailScreen extends StatefulWidget {
  final AppNotification notification;

  const NotificationDetailScreen({super.key, required this.notification});

  @override
  State<NotificationDetailScreen> createState() => _NotificationDetailScreenState();
}

class _NotificationDetailScreenState extends State<NotificationDetailScreen> {
  final _notificationService = NotificationService();
  final _friendshipService = FriendshipService();
  bool _isProcessing = false;

  Color get _accentColor {
    switch (widget.notification.type) {
      case 'friend_request':
        return AppColors.primary;
      case 'friend_response':
        return AppColors.success;
      case 'reservation':
        return AppColors.warning;
      default:
        return AppColors.info;
    }
  }

  IconData get _iconData {
    switch (widget.notification.type) {
      case 'friend_request':
        return Icons.person_add_alt_1;
      case 'friend_response':
        return Icons.people;
      case 'reservation':
        return Icons.card_giftcard;
      default:
        return Icons.notifications;
    }
  }

  Future<void> _markAsRead() async {
    if (!widget.notification.isRead) {
      await _notificationService.markAsRead(widget.notification.id);
      setState(() {});
    }
  }

  Future<void> _acceptFriend() async {
    if (widget.notification.relatedId == null) return;
    setState(() => _isProcessing = true);
    try {
      await _friendshipService.acceptFriend(widget.notification.relatedId!);
      await _markAsRead();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Запрос в друзья принят')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _rejectFriend() async {
    if (widget.notification.relatedId == null) return;
    setState(() => _isProcessing = true);
    try {
      await _friendshipService.rejectFriend(widget.notification.relatedId!);
      await _markAsRead();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Запрос в друзья отклонен')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _deleteNotification() async {
    try {
      await _notificationService.deleteNotification(widget.notification.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Уведомление удалено')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка удаления: $e')));
    }
  }

  @override
  void initState() {
    super.initState();
    _markAsRead();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.notification;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Уведомление'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _deleteNotification,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: n.isRead ? Colors.white : _accentColor.withOpacity(0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: n.isRead ? AppColors.divider : _accentColor.withOpacity(0.4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: _accentColor.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_iconData, color: _accentColor, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      n.message,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: n.isRead ? FontWeight.normal : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Тип уведомления: ${n.type}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              if (_isProcessing) const Center(child: CircularProgressIndicator()),
              if (!_isProcessing && n.type == 'friend_request')
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Принять',
                        onPressed: _acceptFriend,
                        isLoading: _isProcessing,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        text: 'Отклонить',
                        onPressed: _rejectFriend,
                        isLoading: _isProcessing,
                        isOutlined: true,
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
