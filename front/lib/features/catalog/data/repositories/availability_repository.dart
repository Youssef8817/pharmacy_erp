import 'package:front/core/api_client_interface.dart';
import '../models/availability.dart';

class AvailabilityRepository {
  final ApiClientInterface apiClient;
  AvailabilityRepository(this.apiClient);

  Future<PaginatedAvailabilityResponse> changes({String? cursor, int limit = 500}) async {
    final res = await apiClient.get('/public/v1/availability/changes', queryParameters: {if (cursor != null) 'cursor': cursor, 'limit': limit});
    return PaginatedAvailabilityResponse.fromJson(res.data as Map<String, dynamic>);
  }
}