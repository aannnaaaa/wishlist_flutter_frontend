// Модель вишлиста (списка желаний)
class Wishlist {
  final int id;
  final int userId;
  final String name;
  final String? description;
  final WishlistPrivacy privacy;
  final DateTime createdAt;
  final DateTime updatedAt;

  Wishlist({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.privacy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Wishlist.fromJson(Map<String, dynamic> json) {
    return Wishlist(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'],
      description: json['description'],
      privacy: WishlistPrivacy.fromString(json['privacy']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'description': description,
      'privacy': privacy.value,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Wishlist copyWith({
    int? id,
    int? userId,
    String? name,
    String? description,
    WishlistPrivacy? privacy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Wishlist(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      privacy: privacy ?? this.privacy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// Enum для приватности вишлиста
enum WishlistPrivacy {
  public('public'),
  friends('friends'),
  private('private');

  final String value;
  const WishlistPrivacy(this.value);

  static WishlistPrivacy fromString(String value) {
    switch (value) {
      case 'public':
        return WishlistPrivacy.public;
      case 'friends':
        return WishlistPrivacy.friends;
      case 'private':
        return WishlistPrivacy.private;
      default:
        return WishlistPrivacy.private;
    }
  }
}
