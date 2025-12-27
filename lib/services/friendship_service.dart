import 'api_service.dart';
import '../models/friendship.dart';

class FriendshipService {
  final ApiService _apiService = ApiService();

  Future<List<Friendship>> getFriends() async {
    final response = await _apiService.get('friends');
    final List<dynamic> data = response['data'] ?? response;
    return data.map((json) => Friendship.fromJson(json)).toList();
  }

  Future<List<Friendship>> getPendingRequests() async {
    final response = await _apiService.get('friends/pending');
    final List<dynamic> data = response['data'] ?? response;
    return data.map((json) => Friendship.fromJson(json)).toList();
  }

  Future<void> addFriend(int friendId) async {
    await _apiService.post('friends', {'friend_id': friendId});
  }

  Future<void> acceptFriend(int friendshipId) async {
    await _apiService.put('friends/$friendshipId', {'status': 'accepted'});
  }

  Future<void> rejectFriend(int friendshipId) async {
    await _apiService.put('friends/$friendshipId', {'status': 'rejected'});
  }

  Future<void> removeFriend(int friendshipId) async {
    await _apiService.delete('friends/$friendshipId');
  }

}