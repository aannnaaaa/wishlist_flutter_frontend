import 'package:wishlist_app/models/user_short.dart';
import 'package:wishlist_app/models/wishlist_item.dart';
import 'package:wishlist_app/models/wishlist_short.dart';

class Reservation {
  final int id;
  final int wishlistItemId;
  final int? wishlistId;
  final int userId;
  final String status;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  final WishlistItem? item;
  final WishlistShort? wishlist;
  final UserShort? wishlistOwner;

  String get itemName => item?.name ?? 'Подарок #$wishlistItemId';

  Reservation({
    required this.id,
    required this.wishlistItemId,
    this.wishlistId,
    required this.userId,
    required this.status,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.item,
    this.wishlist,
    this.wishlistOwner,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'],
      wishlistItemId: json['wishlist_item_id'],
      wishlistId: json['wishlist_id'] is int ? json['wishlist_id'] : null,
      userId: json['user_id'],
      status: json['status'],
      note: json['note'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      item: json['wishlist_item'] != null
          ? WishlistItem.fromJson(json['wishlist_item'])
          : null,
      wishlist: json['wishlist'] != null
          ? WishlistShort.fromJson(json['wishlist'])
          : null,
      wishlistOwner: json['wishlist_owner'] != null
          ? UserShort.fromJson(json['wishlist_owner'])
          : null,
    );
  }
}
