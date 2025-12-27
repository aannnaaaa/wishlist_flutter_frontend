import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/wishlist.dart';
import '../../services/wishlist_service.dart';

class AddEditWishlistScreen extends StatefulWidget {
  final int? wishlistId;

  const AddEditWishlistScreen({
    super.key,
    this.wishlistId,
  });

  @override
  State<AddEditWishlistScreen> createState() => _AddEditWishlistScreenState();
}

class _AddEditWishlistScreenState extends State<AddEditWishlistScreen> {
  final _formKey = GlobalKey<FormState>();
  final _wishlistService = WishlistService();

  bool _isLoading = false;
  String _name = '';
  String _description = '';
  WishlistPrivacy _privacy = WishlistPrivacy.private;

  @override
  void initState() {
    super.initState();
    if (widget.wishlistId != null) {
      _loadWishlist();
    }
  }

  Future<void> _loadWishlist() async {
    setState(() => _isLoading = true);
    try {
      final wishlist = await _wishlistService.getWishlist(widget.wishlistId!);
      setState(() {
        _name = wishlist.name;
        _description = wishlist.description ?? '';
        _privacy = wishlist.privacy;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка загрузки: $e')),
      );
    }
  }

  Future<void> _saveWishlist() async {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    try {
      Wishlist updatedWishlist;
      if (widget.wishlistId == null) {
        // создание
        updatedWishlist = await _wishlistService.createWishlist(
          name: _name,
          description: _description,
          privacy: _privacy,
        );
      } else {
        // редактирование
        updatedWishlist = await _wishlistService.updateWishlist(
          id: widget.wishlistId!,
          name: _name,
          description: _description,
          privacy: _privacy,
        );
      }

      setState(() => _isLoading = false);
      Navigator.pop(context, updatedWishlist);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.wishlistId == null ? 'Вишлист создан' : 'Вишлист обновлен')),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.wishlistId == null ? 'Создать вишлист' : 'Редактировать вишлист'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(
                  labelText: 'Название',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value!.isEmpty ? 'Введите название' : null,
                onSaved: (value) => _name = value!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _description,
                decoration: const InputDecoration(
                  labelText: 'Описание (опционально)',
                  border: OutlineInputBorder(),
                ),
                onSaved: (value) => _description = value ?? '',
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<WishlistPrivacy>(
                value: _privacy,
                decoration: const InputDecoration(
                  labelText: 'Приватность',
                  border: OutlineInputBorder(),
                ),
                items: WishlistPrivacy.values.map((privacy) {
                  return DropdownMenuItem(
                    value: privacy,
                    child: Text(_getPrivacyLabel(privacy)),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _privacy = value!),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveWishlist,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: Text(widget.wishlistId == null ? 'Создать' : 'Сохранить'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getPrivacyLabel(WishlistPrivacy privacy) {
    switch (privacy) {
      case WishlistPrivacy.public: return 'Публичный';
      case WishlistPrivacy.friends: return 'Только для друзей';
      case WishlistPrivacy.private: return 'Приватный';
    }
  }
}