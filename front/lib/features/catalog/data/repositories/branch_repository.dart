import 'package:front/core/api_client_interface.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/features/catalog/data/models/branch.dart';

class BranchRepository {
  final ApiClientInterface _api;

  BranchRepository(this._api);

  /// `GET /v1/branches` returns a bare array for the caller's pharmacy.
  Future<List<Branch>> list() async {
    final res = await _api.get('/v1/branches');
    final data = res.data;
    if (data is List) {
      return asList(data, Branch.fromJson);
    }
    return asList(bodyMap(data)['data'], Branch.fromJson);
  }

  Future<Branch> getById(int id) async {
    final res = await _api.get('/v1/branches/$id');
    return Branch.fromJson(bodyMap(res.data));
  }

  Future<Branch> create(Branch branch) async {
    final res = await _api.post('/v1/branches', data: branch.toJson());
    return Branch.fromJson(bodyMap(res.data));
  }

  Future<Branch> update(int id, Branch branch) async {
    final res = await _api.put('/v1/branches/$id', data: branch.toJson());
    return Branch.fromJson(bodyMap(res.data));
  }

  Future<void> delete(int id) async {
    await _api.delete('/v1/branches/$id');
  }

  /// `POST /v1/branches/{id}/generate-api-key` → `{api_key}` (owner only).
  Future<String> generateApiKey(int id) async {
    final res = await _api.post('/v1/branches/$id/generate-api-key');
    return asStringOr(bodyMap(res.data)['api_key'], '');
  }

  Future<SyncStatus> getSyncStatus(int branchId) async {
    final res = await _api.get('/v1/branches/$branchId/sync-status');
    return SyncStatus.fromJson(bodyMap(res.data));
  }
}
