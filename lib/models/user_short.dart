class UserShort {
  final int id;
  final String name;
  final String? avatar;

  UserShort({
    required this.id,
    required this.name,
    this.avatar,
  });

  factory UserShort.fromJson(Map<String, dynamic> json) {
    return UserShort(
      id: json['id'],
      name: json['name'],
      avatar: json['avatar'],
    );
  }
}
