import 'user.dart';

enum FriendshipStatus {
  pending('pending'),
  accepted('accepted'),
  rejected('rejected');

  final String value;
  const FriendshipStatus(this.value);

  static FriendshipStatus fromString(String value) {
    return values.firstWhere(
          (e) => e.value == value,
      orElse: () => FriendshipStatus.pending,
    );
  }

  bool get isPending => this == FriendshipStatus.pending;
  bool get isAccepted => this == FriendshipStatus.accepted;
  bool get isRejected => this == FriendshipStatus.rejected;
}

class Friendship {
  final int id;
  final int userId;
  final int friendId;
  final FriendshipStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  // данные о друге
  final String? friendName;
  final String? friendEmail;
  final String? friendAvatar;



  Friendship({
    required this.id,
    required this.userId,
    required this.friendId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.friendName,
    this.friendEmail,
    this.friendAvatar,
  });

  factory Friendship.fromJson(Map<String, dynamic> json) {
    return Friendship(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      friendId: json['friend_id'] as int,
      status: FriendshipStatus.fromString(json['status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      friendName: json['friend_name'] as String?,
      friendEmail: json['friend_email'] as String?,
      friendAvatar: json['friend_avatar'] as String?,
    );
  }

  String get displayName => friendName ?? 'Пользователь #${friendId}';

  bool get isIncoming => friendId == null;

  @override
  String toString() {
    return 'Friendship(id: $id, userId: $userId, friendId: $friendId, status: $status, friendName: $friendName)';
  }
}