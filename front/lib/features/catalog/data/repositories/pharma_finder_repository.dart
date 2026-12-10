import 'package:front/core/api_client_interface.dart';
import 'package:front/features/pharma_finder/data/models/pharma_finder_models.dart';

class PharmaFinderRepository {
  final ApiClientInterface apiClient;
  PharmaFinderRepository(this.apiClient);

  Future<SearchInsightsResponse> getSearchInsights({int? branchId, int days = 30}) async {
    final queryParams = <String, dynamic>{
      'days': days,
    };
    if (branchId != null) {
      queryParams['branch_id'] = branchId;
    }
    final res = await apiClient.get('/api/v1/search-insights', queryParameters: queryParams);
    return SearchInsightsResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<OnboardResponse> onboard(OnboardRequest request) async {
    final res = await apiClient.post('/api/v1/onboarding', data: request.toJson());
    return OnboardResponse.fromJson(res.data as Map<String, dynamic>);
  }
}