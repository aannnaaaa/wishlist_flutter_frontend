import 'api_service.dart';
import '../models/friendship.dart';

class FriendshipService {
  final ApiService _apiService = ApiService();

  // Получить список друзей (принятые заявки)
  Future<List<Friendship>> getFriends() async {
    try {
      final response = await _apiService.get('friends');
      final List<dynamic> data = response['data'] ?? [];
      return data
          .map((json) => Friendship.fromJson(json))
          .where((f) => f.status == FriendshipStatus.accepted)
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  // Получить входящие заявки в друзья (pending)
  Future<List<Friendship>> getPendingRequests() async {
    try {
      final response = await _apiService.get('friends/pending');
      final List<dynamic> data = response['data'] ?? [];
      return data
          .map((json) => Friendship.fromJson(json))
          .where((f) => f.status == FriendshipStatus.pending)
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  // Отправить заявку в друзья
  Future<void> addFriend(int friendId) async {
    try {
      await _apiService.post('friends', {'friend_id': friendId});
    } catch (e) {
      rethrow;
    }
  }

  // Принять заявку в друзья
  Future<void> acceptFriend(int friendshipId) async {
    try {
      await _apiService.put('friends/$friendshipId', {'status': 'accepted'});
    } catch (e) {
      rethrow;
    }
  }

  // Отклонить заявку в друзья
  Future<void> rejectFriend(int friendshipId) async {
    try {
      await _apiService.put('friends/$friendshipId', {'status': 'rejected'});
    } catch (e) {
      rethrow;
    }
  }

  // Удалить друга
  Future<void> removeFriend(int friendshipId) async {
    try {
      await _apiService.delete('friends/$friendshipId');
    } catch (e) {
      rethrow;
    }
  }
}