import 'package:dio/dio.dart';
import 'package:front/core/api_client_interface.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/features/catalog/data/models/drug.dart';

class DrugRepository {
  final ApiClientInterface _api;

  DrugRepository(this._api);

  /// Public cursor feed (includes tombstones) used by delta sync:
  /// `GET /public/v1/drugs?cursor=…`.
  Future<PaginatedDrugResponse> list({String? cursor}) async {
    final res = await _api.get(
      '/public/v1/drugs',
      queryParameters: cursor != null ? {'cursor': cursor} : null,
      extra: {'skipAuth': true},
    );
    return PaginatedDrugResponse.fromJson(bodyMap(res.data));
  }

  /// Staff search: `GET /v1/drugs?q=…` (Laravel paginator envelope).
  Future<PaginatedDrugResponse> search(
    String query, {
    CancelToken? cancelToken,
  }) async {
    final res = await _api.get(
      '/v1/drugs',
      queryParameters: {'q': query, 'page': 1},
      cancelToken: cancelToken,
    );
    final data = res.data;
    final items = data is Map && data['data'] is List
        ? asList(data['data'], Drug.fromJson)
        : asList(bodyMap(data)['items'], Drug.fromJson);
    return PaginatedDrugResponse(
      items: items,
      nextCursor: null,
      hasMore: false,
    );
  }

  Future<Drug> getById(int id) async {
    final res = await _api.get('/v1/drugs/$id');
    return Drug.fromJson(bodyMap(res.data));
  }
}
