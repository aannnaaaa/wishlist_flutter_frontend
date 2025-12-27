import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../services/auth_service.dart';
import '../../models/user.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  File? _avatarFile;
  String? _avatarBase64;
  User? _user;

  TextEditingController _nameController = TextEditingController();
  TextEditingController _emailController = TextEditingController();
  TextEditingController _ageController = TextEditingController();
  TextEditingController _heightController = TextEditingController();
  TextEditingController _shoeSizeController = TextEditingController();
  TextEditingController _bioController = TextEditingController();

  String? _clothingSize;
  bool _isLoading = true;

  final List<String> _clothingSizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = await _authService.getCurrentUser();
      if (mounted) {
        setState(() {
          _user = user;
          _nameController.text = user.name ?? '';
          _emailController.text = user.email ?? '';
          _ageController.text = user.age?.toString() ?? '';
          _heightController.text = user.height?.toString() ?? '';
          _shoeSizeController.text = user.shoeSize?.toString() ?? '';
          _bioController.text = user.bio ?? '';
          _clothingSize = user.clothingSize;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _shoeSizeController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _authService.updateProfile(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        age: _ageController.text.isEmpty ? null : int.tryParse(_ageController.text),
        height: _heightController.text.isEmpty ? null : int.tryParse(_heightController.text),
        clothingSize: _clothingSize,
        shoeSize: _shoeSizeController.text.isEmpty ? null : int.tryParse(_shoeSizeController.text),
        bio: _bioController.text.trim().isEmpty ? '' : _bioController.text.trim(),
        avatarFile: _avatarFile,
      );

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Профиль обновлен!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }


  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      maxHeight: 600,
      imageQuality: 80,
    );

    if (pickedFile != null) {
      setState(() => _avatarFile = File(pickedFile.path));
    }
  }


  @override
  Widget build(BuildContext context) {
    ImageProvider? avatarImage;
    if (_avatarFile != null) {
      avatarImage = FileImage(_avatarFile!);
    } else if (_user?.avatar != null) {
      avatarImage = NetworkImage(_user!.avatar!);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Редактировать профиль')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.primary.withOpacity(0.2),
                      backgroundImage: avatarImage,
                      child: avatarImage == null
                          ? Text(
                        _user?.name != null ? _user!.name[0].toUpperCase() : '',
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      )
                          : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.primary,
                        child: IconButton(
                          icon: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                          padding: EdgeInsets.zero,
                          onPressed: _pickAvatar,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text('Основная информация',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.primary)),
              const SizedBox(height: 16),
              CustomTextField(label: 'Имя *', hint: 'Ваше имя', controller: _nameController, validator: (v) {
                if (v == null || v.isEmpty) return 'Введите имя';
                return null;
              }),
              const SizedBox(height: 20),
              CustomTextField(
                label: 'Email *',
                hint: 'example@email.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Введите email';
                  if (!v.contains('@')) return 'Введите корректный email';
                  return null;
                },
              ),
              const SizedBox(height: 32),
              Text('Параметры для подарков',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.primary)),
              const SizedBox(height: 8),
              Text('Помогите друзьям выбрать подарок идеального размера',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              CustomTextField(label: 'Возраст', hint: '25', controller: _ageController, keyboardType: TextInputType.number),
              const SizedBox(height: 20),
              CustomTextField(label: 'Рост (см)', hint: '170', controller: _heightController, keyboardType: TextInputType.number),
              const SizedBox(height: 20),
              Text('Размер одежды', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _clothingSize,
                decoration: const InputDecoration(hintText: 'Выберите размер'),
                items: _clothingSizes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _clothingSize = v),
              ),
              const SizedBox(height: 20),
              CustomTextField(label: 'Размер обуви', hint: '38', controller: _shoeSizeController, keyboardType: TextInputType.number),
              const SizedBox(height: 32),
              Text('О себе', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.primary)),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Био',
                hint: 'Например:\n• предпочтения в стиле\n• любимые цвета\n• увлечения и хобби',
                controller: _bioController,
                maxLines: 4,
              ),
              const SizedBox(height: 32),
              CustomButton(text: 'Сохранить изменения', onPressed: _saveProfile, isLoading: _isLoading),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
            ],
          ),
        ),
      ),
    );
  }
}
