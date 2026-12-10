import 'package:front/core/api_client_interface.dart';
import '../models/reservation.dart';

class ReservationRepository {
  final ApiClientInterface apiClient;
  ReservationRepository(this.apiClient);

  Future<PaginatedReservationResponse> list({int? branchId, String? cursor}) async {
    final queryParams = <String, dynamic>{};
    if (branchId != null) queryParams['branch_id'] = branchId;
    if (cursor != null) queryParams['cursor'] = cursor;
    final res = await apiClient.get('/api/v1/reservations', queryParameters: queryParams);
    return PaginatedReservationResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Reservation> create(CreateReservationRequest request) async {
    final res = await apiClient.post('/public/v1/reservations', data: request.toJson());
    return Reservation.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Reservation> getById(int id) async {
    // Staff view: authenticated internal endpoint returns the full record.
    // The public endpoint is PII-free and meant for external status polling.
    final res = await apiClient.get('/api/v1/reservations/$id');
    return Reservation.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Reservation> accept(int id) async {
    final res = await apiClient.post('/api/v1/reservations/$id/accept');
    return Reservation.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Reservation> reject(int id, {String? reason}) async {
    final res = await apiClient.post('/api/v1/reservations/$id/reject', data: {if (reason != null) 'reason': reason});
    return Reservation.fromJson(res.data as Map<String, dynamic>);
  }
}