import 'package:front/core/api_client_interface.dart';
import '../models/pharmacy.dart';

class PharmacyRepository {
  final ApiClientInterface apiClient;
  PharmacyRepository(this.apiClient);

  Future<PaginatedPharmacyResponse> list({String? cursor}) async {
    final res = await apiClient.get('/public/v1/pharmacies', queryParameters: {if (cursor != null) 'cursor': cursor});
    return PaginatedPharmacyResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Pharmacy> getById(int id) async {
    final res = await apiClient.get('/public/v1/pharmacies/$id');
    return Pharmacy.fromJson(res.data as Map<String, dynamic>);
  }
}