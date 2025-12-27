import 'api_service.dart';
import '../models/reservation.dart';

class ReservationService {
  final ApiService _apiService = ApiService();

  Future<List<Reservation>> getMyReservations() async {
    try {
      final response = await _apiService.get('reservations');
      final List<dynamic> data = response['data'] ?? response;

      return data.map((json) => Reservation.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> cancelReservation(int reservationId) async {
    try {
      await _apiService.delete('reservations/$reservationId');
    } catch (e) {
      rethrow;
    }
  }

}