import 'api_service.dart';
import '../models/wishlist.dart';
import '../models/wishlist_item.dart';

class WishlistService {
  final ApiService _apiService = ApiService();
  
  // ========== WISHLISTS ==========
  
  // ✅ ИСПРАВЛЕНО - правильное получение данных из response['data']
  Future<List<Wishlist>> getWishlists() async {
    try {
      final response = await _apiService.get('wishlists');
      
      // После исправлений Laravel возвращает {'data': [...]}
      final List<dynamic> data = response['data'] as List;
      return data.map((json) => Wishlist.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }
  
  Future<Wishlist> getWishlist(int id) async {
    try {
      final response = await _apiService.get('wishlists/$id');
      // Laravel возвращает объект напрямую для show()
      return Wishlist.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }
  
  Future<Wishlist> createWishlist({
    required String name,
    String? description,
    required WishlistPrivacy privacy,
  }) async {
    try {
      final response = await _apiService.post('wishlists', {
        'name': name,
        'description': description,
        'privacy': privacy.value,
      });
      return Wishlist.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }
  
  Future<Wishlist> updateWishlist({
    required int id,
    String? name,
    String? description,
    WishlistPrivacy? privacy,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (description != null) data['description'] = description;
      if (privacy != null) data['privacy'] = privacy.value;
      
      final response = await _apiService.put('wishlists/$id', data);
      return Wishlist.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> deleteWishlist(int id) async {
    try {
      await _apiService.delete('wishlists/$id');
    } catch (e) {
      rethrow;
    }
  }
  
  // ========== WISHLIST ITEMS ==========
  
  // ✅ ИСПРАВЛЕНО - правильное получение данных из response['data']
  Future<List<WishlistItem>> getWishlistItems(int wishlistId) async {
    try {
      final response = await _apiService.get('wishlists/$wishlistId/items');
      
      // После исправлений Laravel возвращает {'data': [...]}
      final List<dynamic> data = response['data'] as List;
      return data.map((json) => WishlistItem.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }
  
  Future<WishlistItem> addItem({
    required int wishlistId,
    required String name,
    double? price,
    String? link,
    String? description,
    String? category,
    ItemPriority priority = ItemPriority.medium,
  }) async {
    try {
      final response = await _apiService.post('wishlists/$wishlistId/items', {
        'name': name,
        'price': price,
        'link': link,
        'description': description,
        'category': category,
        'priority': priority.value,
      });
      return WishlistItem.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }
  
  Future<WishlistItem> updateItem({
    required int itemId,
    required int wishlistId,
    String? name,
    double? price,
    String? link,
    String? description,
    String? category,
    ItemPriority? priority,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (price != null) data['price'] = price;
      if (link != null) data['link'] = link;
      if (description != null) data['description'] = description;
      if (category != null) data['category'] = category;
      if (priority != null) data['priority'] = priority.value;
      
      final response = await _apiService.put('items/$itemId', data);
      return WishlistItem.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> deleteItem(int itemId, int wishlistId) async {
    try {
      await _apiService.delete('items/$itemId');
    } catch (e) {
      rethrow;
    }
  }
  
  // ========== RESERVATIONS ==========
  
  Future<void> reserveItem(int itemId, int wishlistId) async {
    try {
      await _apiService.post('items/$itemId/reserve', {});
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> unreserveItem(int itemId, int wishlistId) async {
    try {
      await _apiService.post('items/$itemId/unreserve', {});
    } catch (e) {
      rethrow;
    }
  }
}