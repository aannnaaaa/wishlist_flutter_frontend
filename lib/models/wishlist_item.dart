// Модель товара в вишлисте
class WishlistItem {
  final int id;
  final int wishlistId;
  final String name;
  final double? price;
  final String? link;
  final String? image;
  final String? description;
  final String? category;
  final ItemPriority priority;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Дополнительные поля (если нужно показать кто забронировал)
  final bool? isReserved;
  final int? reservedByUserId;

  WishlistItem({
    required this.id,
    required this.wishlistId,
    required this.name,
    this.price,
    this.link,
    this.image,
    this.description,
    this.category,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
    this.isReserved,
    this.reservedByUserId,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    return WishlistItem(
      id: json['id'],
      wishlistId: json['wishlist_id'],
      name: json['name'],
      price: json['price'] != null ? double.parse(json['price'].toString()) : null,
      link: json['link'],
      image: json['image'],
      description: json['description'],
      category: json['category'],
      priority: ItemPriority.fromString(json['priority']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      isReserved: json['is_reserved'],
      reservedByUserId: json['reserved_by_user_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'wishlist_id': wishlistId,
      'name': name,
      'price': price,
      'link': link,
      'image': image,
      'description': description,
      'category': category,
      'priority': priority.value,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_reserved': isReserved,
      'reserved_by_user_id': reservedByUserId,
    };
  }

  WishlistItem copyWith({
    int? id,
    int? wishlistId,
    String? name,
    double? price,
    String? link,
    String? image,
    String? description,
    String? category,
    ItemPriority? priority,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isReserved,
    int? reservedByUserId,
  }) {
    return WishlistItem(
      id: id ?? this.id,
      wishlistId: wishlistId ?? this.wishlistId,
      name: name ?? this.name,
      price: price ?? this.price,
      link: link ?? this.link,
      image: image ?? this.image,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isReserved: isReserved ?? this.isReserved,
      reservedByUserId: reservedByUserId ?? this.reservedByUserId,
    );
  }
}

// Enum для приоритета товара
enum ItemPriority {
  low('low'),
  medium('medium'),
  high('high');

  final String value;
  const ItemPriority(this.value);

  static ItemPriority fromString(String value) {
    switch (value) {
      case 'low':
        return ItemPriority.low;
      case 'medium':
        return ItemPriority.medium;
      case 'high':
        return ItemPriority.high;
      default:
        return ItemPriority.medium;
    }
  }
}
