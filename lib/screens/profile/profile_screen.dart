import 'package:flutter/material.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../models/reservation.dart';
import '../../models/wishlist_item.dart';
import '../../services/auth_service.dart';
import '../../services/reservation_service.dart';
import '../../services/wishlist_service.dart';
import '../../models/user.dart';

// Экран профиля
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  User? _user;
  bool _isLoading = true;

  List<Reservation> _myReservations = [];
  final _reservationService = ReservationService();

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = await _authService.getCurrentUser();
      setState(() {
        _user = user;
      });
      // загрузка бронирований после получения пользователя
      await _loadReservations();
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

  Future<void> _loadReservations() async {
    try {
      final reservations = await _reservationService.getMyReservations();
      setState(() {
        _myReservations = reservations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки брони: $e')),
        );
      }
    }
  }

  Widget _buildReservationsList() {
    if (_myReservations.isEmpty) {
      return const Center(
        child: Text('У вас нет активных броней', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _myReservations.length,
      itemBuilder: (context, index) {
        final res = _myReservations[index];

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            title: Text(
              res.itemName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (res.item?.description != null && res.item!.description!.isNotEmpty)
                  Text(
                    res.item!.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                const SizedBox(height: 4),

                Text(
                  res.wishlist != null && res.wishlistOwner != null
                      ? '${res.wishlist!.name} • ${res.wishlistOwner!.name}'
                      : 'Вишлист недоступен',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),

            leading: const Icon(Icons.card_giftcard, size: 40, color: AppColors.primary),
            onTap: () async {
              if (res.item == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Детали подарка недоступны')),
                );
                return;
              }

              final result = await Navigator.pushNamed(
                context,
                AppRoutes.itemDetail,
                arguments: {
                  'item': res.item,
                  'isOwner': false,
                },
              );

              if (result == true) {
                _loadReservations(); // обновляем список бронирований
              }
            },
          ),
        );
      },
    );
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выйти?'),
        content: const Text('Вы уверены, что хотите выйти из аккаунта?'),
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
            child: const Text('Выйти'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _authService.logout();
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/welcome',
                (route) => false,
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
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _user == null
        ? _buildErrorState()
        : _buildProfile();
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 80,
            color: AppColors.error,
          ),
          const SizedBox(height: 16),
          const Text(
            'Не удалось загрузить профиль',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loadUser,
            icon: const Icon(Icons.refresh),
            label: const Text('Попробовать снова'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfile() {
    return RefreshIndicator(
      onRefresh: _loadUser,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // аватар и имя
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
            Text(
              _user!.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              _user!.email,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            // кнопка редактирования профиля
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final result = await Navigator.pushNamed(context, '/edit-profile');
                  if (result == true) {
                    _loadUser(); // чтобы профиль обновился сразу
                  }

                },
                icon: const Icon(Icons.edit),
                label: const Text('Редактировать профиль'),
              ),
            ),
            const SizedBox(height: 32),
            // информация профиля
            _InfoSection(
              title: 'О себе',
              child: (_user!.bio != null && _user!.bio!.trim().isNotEmpty)
                  ? Text(
                _user!.bio!,
                style: Theme.of(context).textTheme.bodyMedium,
              )
                  : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Эти данные помогут друзьям выбрать идеальный подарок!',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Укажите предпочтения в стиле\n'
                        '• Любимые цвета\n'
                        '• Увлечения и хобби',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            _InfoSection(
              title: 'Основная информация',
              child: Column(
                children: [
                  if (_user!.age != null)
                    _InfoRow(
                        icon: Icons.cake,
                        label: 'Возраст',
                        value: '${_user!.age} лет'),
                  if (_user!.height != null)
                    _InfoRow(
                        icon: Icons.height,
                        label: 'Рост',
                        value: '${_user!.height} см'),
                  if (_user!.clothingSize != null)
                    _InfoRow(
                        icon: Icons.checkroom,
                        label: 'Размер одежды',
                        value: _user!.clothingSize!),
                  if (_user!.shoeSize != null)
                    _InfoRow(
                        icon: Icons.shopping_bag,
                        label: 'Размер обуви',
                        value: '${_user!.shoeSize}'),
                  if (_user!.age == null &&
                      _user!.height == null &&
                      _user!.clothingSize == null &&
                      _user!.shoeSize == null)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Заполните информацию о себе',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // блок бронирований
            _InfoSection(
              title: 'Мои бронирования',
              child: _buildReservationsList(),
            ),
            const SizedBox(height: 16),
            // кнопка выхода
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text('Выйти'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// секция информации
class _InfoSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _InfoSection({
    required this.title,
    required this.child,
  });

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

// строка информации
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
