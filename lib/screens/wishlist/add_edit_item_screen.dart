import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/wishlist_item.dart';
import '../../services/wishlist_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

// Экран добавления/редактирования товара
class AddEditItemScreen extends StatefulWidget {
  final int wishlistId;
  final WishlistItem? item; // null = новый товар, не null = редактирование

  const AddEditItemScreen({
    super.key,
    required this.wishlistId,
    this.item,
  });

  @override
  State<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends State<AddEditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _wishlistService = WishlistService();
  
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _linkController;
  late TextEditingController _descriptionController;
  late TextEditingController _categoryController;
  
  ItemPriority _priority = ItemPriority.medium;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    
    // Если редактируем - заполняем поля
    _nameController = TextEditingController(text: widget.item?.name);
    _priceController = TextEditingController(
      text: widget.item?.price?.toStringAsFixed(0) ?? '',
    );
    _linkController = TextEditingController(text: widget.item?.link);
    _descriptionController = TextEditingController(text: widget.item?.description);
    _categoryController = TextEditingController(text: widget.item?.category);
    
    if (widget.item != null) {
      _priority = widget.item!.priority;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _linkController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _saveItem() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final price = _priceController.text.isEmpty
          ? null
          : double.tryParse(_priceController.text);

      if (widget.item == null) {
        // Создаем новый товар
        await _wishlistService.addItem(
          wishlistId: widget.wishlistId,
          name: _nameController.text.trim(),
          price: price,
          link: _linkController.text.isEmpty ? null : _linkController.text.trim(),
          description: _descriptionController.text.isEmpty ? null : _descriptionController.text.trim(),
          category: _categoryController.text.isEmpty ? null : _categoryController.text.trim(),
          priority: _priority,
        );

        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Товар добавлен!')),
          );
        }
      } else {
        // Обновляем существующий товар
        await _wishlistService.updateItem(
          itemId: widget.item!.id,
          wishlistId: widget.wishlistId,
          name: _nameController.text.trim(),
          price: price,
          link: _linkController.text.isEmpty ? null : _linkController.text.trim(),
          description: _descriptionController.text.isEmpty ? null : _descriptionController.text.trim(),
          category: _categoryController.text.isEmpty ? null : _categoryController.text.trim(),
          priority: _priority,
        );

        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Товар обновлен!')),
          );
        }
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
    final isEditing = widget.item != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редактировать товар' : 'Добавить товар'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Название
              CustomTextField(
                label: 'Название товара *',
                hint: 'Например: iPhone 15 Pro',
                controller: _nameController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите название';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 20),
              
              // Цена
              CustomTextField(
                label: 'Цена',
                hint: '0',
                controller: _priceController,
                keyboardType: TextInputType.number,
                suffixIcon: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('₽', style: TextStyle(fontSize: 16)),
                ),
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (double.tryParse(value) == null) {
                      return 'Введите корректную цену';
                    }
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 20),
              
              // Категория
              CustomTextField(
                label: 'Категория',
                hint: 'Например: Электроника, Одежда',
                controller: _categoryController,
              ),
              
              const SizedBox(height: 20),
              
              // Ссылка
              CustomTextField(
                label: 'Ссылка',
                hint: 'https://...',
                controller: _linkController,
                keyboardType: TextInputType.url,
              ),
              
              const SizedBox(height: 20),
              
              // Описание
              CustomTextField(
                label: 'Описание',
                hint: 'Дополнительная информация',
                controller: _descriptionController,
                maxLines: 3,
              ),
              
              const SizedBox(height: 24),
              
              // Приоритет
              Text(
                'Приоритет',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              
              _PrioritySelector(
                value: _priority,
                onChanged: (value) {
                  setState(() {
                    _priority = value;
                  });
                },
              ),
              
              const SizedBox(height: 32),
              
              // Кнопка сохранения
              CustomButton(
                text: isEditing ? 'Сохранить' : 'Добавить',
                onPressed: _saveItem,
                isLoading: _isLoading,
              ),
              
              if (isEditing) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Отмена'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Виджет выбора приоритета
class _PrioritySelector extends StatelessWidget {
  final ItemPriority value;
  final ValueChanged<ItemPriority> onChanged;

  const _PrioritySelector({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PriorityOption(
            priority: ItemPriority.low,
            isSelected: value == ItemPriority.low,
            onTap: () => onChanged(ItemPriority.low),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _PriorityOption(
            priority: ItemPriority.medium,
            isSelected: value == ItemPriority.medium,
            onTap: () => onChanged(ItemPriority.medium),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _PriorityOption(
            priority: ItemPriority.high,
            isSelected: value == ItemPriority.high,
            onTap: () => onChanged(ItemPriority.high),
          ),
        ),
      ],
    );
  }
}

class _PriorityOption extends StatelessWidget {
  final ItemPriority priority;
  final bool isSelected;
  final VoidCallback onTap;

  const _PriorityOption({
    required this.priority,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;

    switch (priority) {
      case ItemPriority.high:
        label = 'Высокий';
        color = AppColors.error;
        break;
      case ItemPriority.medium:
        label = 'Средний';
        color = AppColors.warning;
        break;
      case ItemPriority.low:
        label = 'Низкий';
        color = AppColors.textSecondary;
        break;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.15) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected ? color : AppColors.textSecondary,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? color : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
