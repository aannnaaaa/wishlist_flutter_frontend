// Модель пользователя - описывает структуру данных юзера
class User {
  final int id;
  final String name;
  final String email;
  final String? avatar; // ? означает что может быть null
  final int? age;
  final int? height;
  final String? clothingSize;
  final int? shoeSize;
  final String? bio;
  final DateTime? emailVerifiedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
    this.age,
    this.height,
    this.clothingSize,
    this.shoeSize,
    this.bio,
    this.emailVerifiedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  // Создаем объект User из JSON (который приходит от API)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      avatar: json['avatar'],
      age: json['age'],
      height: json['height'],
      clothingSize: json['clothing_size'],
      shoeSize: json['shoe_size'],
      bio: json['bio'],
      emailVerifiedAt: json['email_verified_at'] != null 
          ? DateTime.parse(json['email_verified_at']) 
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  // Преобразуем объект User в JSON (для отправки на API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatar': avatar,
      'age': age,
      'height': height,
      'clothing_size': clothingSize,
      'shoe_size': shoeSize,
      'bio': bio,
      'email_verified_at': emailVerifiedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Создаем копию объекта с измененными полями
  User copyWith({
    int? id,
    String? name,
    String? email,
    String? avatar,
    int? age,
    int? height,
    String? clothingSize,
    int? shoeSize,
    String? bio,
    DateTime? emailVerifiedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      age: age ?? this.age,
      height: height ?? this.height,
      clothingSize: clothingSize ?? this.clothingSize,
      shoeSize: shoeSize ?? this.shoeSize,
      bio: bio ?? this.bio,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
