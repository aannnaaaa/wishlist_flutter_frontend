// Модель дружбы (заявка в друзья)
class Friendship {
  final int id;
  final int userId;
  final int friendId;
  final FriendshipStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Дополнительные поля для отображения данных друга
  final String? friendName;
  final String? friendAvatar;
  final String? friendEmail;

  Friendship({
    required this.id,
    required this.userId,
    required this.friendId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.friendName,
    this.friendAvatar,
    this.friendEmail,
  });

  factory Friendship.fromJson(Map<String, dynamic> json) {
    return Friendship(
      id: json['id'],
      userId: json['user_id'],
      friendId: json['friend_id'],
      status: FriendshipStatus.fromString(json['status']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      friendName: json['friend_name'],
      friendAvatar: json['friend_avatar'],
      friendEmail: json['friend_email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'friend_id': friendId,
      'status': status.value,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'friend_name': friendName,
      'friend_avatar': friendAvatar,
      'friend_email': friendEmail,
    };
  }

  Friendship copyWith({
    int? id,
    int? userId,
    int? friendId,
    FriendshipStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? friendName,
    String? friendAvatar,
    String? friendEmail,
  }) {
    return Friendship(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      friendId: friendId ?? this.friendId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      friendName: friendName ?? this.friendName,
      friendAvatar: friendAvatar ?? this.friendAvatar,
      friendEmail: friendEmail ?? this.friendEmail,
    );
  }
}

// Enum для статуса дружбы
enum FriendshipStatus {
  pending('pending'),
  accepted('accepted'),
  rejected('rejected');

  final String value;
  const FriendshipStatus(this.value);

  static FriendshipStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return FriendshipStatus.pending;
      case 'accepted':
        return FriendshipStatus.accepted;
      case 'rejected':
        return FriendshipStatus.rejected;
      default:
        return FriendshipStatus.pending;
    }
  }
}
