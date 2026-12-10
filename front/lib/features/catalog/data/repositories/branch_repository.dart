import 'package:front/core/api_client_interface.dart';
import '../models/branch.dart';

class BranchRepository {
  final ApiClientInterface apiClient;
  BranchRepository(this.apiClient);

  Future<PaginatedBranchResponse> list({String? cursor}) async {
    final res = await apiClient.get('/api/v1/branches', queryParameters: {if (cursor != null) 'cursor': cursor});
    return PaginatedBranchResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Branch> getById(int id) async {
    final res = await apiClient.get('/api/v1/branches/$id');
    return Branch.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Branch> create(Branch branch) async {
    final res = await apiClient.post('/api/v1/branches', data: branch.toJson());
    return Branch.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Branch> update(int id, Branch branch) async {
    final res = await apiClient.put('/api/v1/branches/$id', data: branch.toJson());
    return Branch.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> delete(int id) async {
    await apiClient.delete('/api/v1/branches/$id');
  }

  Future<String> generateApiKey(int id) async {
    final res = await apiClient.post('/api/v1/branches/$id/generate-api-key');
    return res.data['api_key'] as String;
  }

  Future<SyncStatus> getSyncStatus(int id) async {
    final res = await apiClient.get('/api/v1/branches/$id/sync-status');
    return SyncStatus.fromJson(res.data as Map<String, dynamic>);
  }
}