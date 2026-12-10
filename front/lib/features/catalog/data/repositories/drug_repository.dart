import 'package:front/core/api_client_interface.dart';
import '../models/drug.dart';

class DrugRepository {
  final ApiClientInterface apiClient;
  DrugRepository(this.apiClient);

  Future<PaginatedDrugResponse> list({String? cursor}) async {
    final res = await apiClient.get('/public/v1/drugs', queryParameters: {if (cursor != null) 'cursor': cursor});
    return PaginatedDrugResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<PaginatedDrugResponse> search(String query) async {
    final res = await apiClient.get('/api/v1/drugs', queryParameters: {'q': query});
    return PaginatedDrugResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Drug> getById(int id) async {
    final res = await apiClient.get('/public/v1/drugs/$id');
    return Drug.fromJson(res.data as Map<String, dynamic>);
  }
}