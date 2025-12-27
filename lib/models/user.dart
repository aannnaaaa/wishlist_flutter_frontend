class User {
  final int id;
  final String name;
  final String email;
  final String? avatar;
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

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: (json['name'] as String?) ?? 'Без имени',
      email: (json['email'] as String?) ?? 'no@email.com',
      avatar: json['avatar'] as String?,
      age: json['age'] as int?,
      height: json['height'] as int?,
      clothingSize: json['clothing_size'] as String?,
      shoeSize: json['shoe_size'] as int?,
      bio: json['bio'] as String?,
      emailVerifiedAt: json['email_verified_at'] != null
          ? DateTime.parse(json['email_verified_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),

      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),

    );
  }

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