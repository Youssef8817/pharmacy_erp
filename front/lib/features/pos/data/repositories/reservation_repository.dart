import 'package:front/core/api_client_interface.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/features/pos/data/models/reservation.dart';

/// Staff reservation operations. The backend intentionally has no list
/// endpoint; reservations are processed one-by-one by ID.
class ReservationRepository {
  final ApiClientInterface _api;

  ReservationRepository(this._api);

  Future<Reservation> getById(int id) async {
    final res = await _api.get('/v1/reservations/$id');
    return Reservation.fromJson(bodyMap(res.data));
  }

  Future<Reservation> accept(int id) async {
    final res = await _api.post('/v1/reservations/$id/accept');
    return Reservation.fromJson(bodyMap(res.data));
  }

  Future<Reservation> reject(int id) async {
    final res = await _api.post('/v1/reservations/$id/reject');
    return Reservation.fromJson(bodyMap(res.data));
  }
}
