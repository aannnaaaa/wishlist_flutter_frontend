class WishlistShort {
  final int id;
  final String name;
  final String? description;
  final String privacy;

  WishlistShort({
    required this.id,
    required this.name,
    this.description,
    required this.privacy,
  });

  factory WishlistShort.fromJson(Map<String, dynamic> json) {
    return WishlistShort(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      privacy: json['privacy'],
    );
  }
}
