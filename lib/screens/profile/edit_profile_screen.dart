import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

import '../../services/auth_service.dart';

// Экран редактирования профиля
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService(); 
  
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _ageController;
  late TextEditingController _heightController;
  late TextEditingController _shoeSizeController;
  late TextEditingController _bioController;
  
  String? _clothingSize;
  bool _isLoading = false;

  final List<String> _clothingSizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = await _authService.getCurrentUser();
      
      _nameController = TextEditingController(text: user.name);
      _emailController = TextEditingController(text: user.email);
      _ageController = TextEditingController(text: user.age?.toString() ?? '');
      _heightController = TextEditingController(text: user.height?.toString() ?? '');
      _shoeSizeController = TextEditingController(text: user.shoeSize?.toString() ?? '');
      _bioController = TextEditingController(text: user.bio ?? '');
      
      setState(() {
        _clothingSize = user.clothingSize;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки: $e')),
        );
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
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.updateProfile(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        age: _ageController.text.isEmpty ? null : int.tryParse(_ageController.text),
        height: _heightController.text.isEmpty ? null : int.tryParse(_heightController.text),
        clothingSize: _clothingSize,
        shoeSize: _shoeSizeController.text.isEmpty ? null : int.tryParse(_shoeSizeController.text),
        bio: _bioController.text.isEmpty ? null : _bioController.text.trim(),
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
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Редактировать профиль'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Аватар
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.primary.withOpacity(0.2),
                      child: const Icon(
                        Icons.person,
                        size: 50,
                        color: AppColors.primary,
                      ),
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
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Загрузка фото (в разработке)')),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Основная информация
              Text(
                'Основная информация',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Имя *',
                hint: 'Ваше имя',
                controller: _nameController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите имя';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 20),
              
              CustomTextField(
                label: 'Email *',
                hint: 'example@email.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите email';
                  }
                  if (!value.contains('@')) {
                    return 'Введите корректный email';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 32),
              
              // Параметры
              Text(
                'Параметры для подарков',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Помогите друзьям выбрать подарок идеального размера',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Возраст',
                hint: '25',
                controller: _ageController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final age = int.tryParse(value);
                    if (age == null || age < 1 || age > 120) {
                      return 'Введите корректный возраст';
                    }
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 20),
              
              CustomTextField(
                label: 'Рост (см)',
                hint: '170',
                controller: _heightController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final height = int.tryParse(value);
                    if (height == null || height < 50 || height > 250) {
                      return 'Введите корректный рост';
                    }
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 20),
              
              // Размер одежды
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Размер одежды',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _clothingSize,
                    decoration: const InputDecoration(
                      hintText: 'Выберите размер',
                    ),
                    items: _clothingSizes.map((size) {
                      return DropdownMenuItem(
                        value: size,
                        child: Text(size),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _clothingSize = value;
                      });
                    },
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              CustomTextField(
                label: 'Размер обуви',
                hint: '38',
                controller: _shoeSizeController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final size = int.tryParse(value);
                    if (size == null || size < 20 || size > 60) {
                      return 'Введите корректный размер';
                    }
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 32),
              
              // О себе
              Text(
                'О себе',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Био',
                hint: 'Расскажите о своих интересах и увлечениях...',
                controller: _bioController,
                maxLines: 4,
              ),
              
              const SizedBox(height: 32),
              
              // Кнопка сохранения
              CustomButton(
                text: 'Сохранить изменения',
                onPressed: _saveProfile,
                isLoading: _isLoading,
              ),
              
              const SizedBox(height: 12),
              
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Отмена'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
