import 'package:front/core/api_client_interface.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/features/catalog/data/models/availability.dart';

class AvailabilityRepository {
  final ApiClientInterface _api;

  AvailabilityRepository(this._api);

  /// Public delta feed: `GET /public/v1/availability/changes?cursor=…`.
  Future<PaginatedAvailabilityResponse> changes({String? cursor}) async {
    final res = await _api.get(
      '/public/v1/availability/changes',
      queryParameters: cursor != null ? {'cursor': cursor} : null,
      extra: {'skipAuth': true},
    );
    return PaginatedAvailabilityResponse.fromJson(bodyMap(res.data));
  }
}
