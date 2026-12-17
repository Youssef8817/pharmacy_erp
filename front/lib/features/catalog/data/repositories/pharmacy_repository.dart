import 'package:front/core/api_client_interface.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/features/catalog/data/models/pharmacy.dart';

class PharmacyRepository {
  final ApiClientInterface _api;

  PharmacyRepository(this._api);

  /// Public cursor feed: `GET /public/v1/pharmacies?cursor=…`.
  Future<PaginatedPharmacyResponse> list({String? cursor}) async {
    final res = await _api.get(
      '/public/v1/pharmacies',
      queryParameters: cursor != null ? {'cursor': cursor} : null,
      extra: {'skipAuth': true},
    );
    return PaginatedPharmacyResponse.fromJson(bodyMap(res.data));
  }
}
