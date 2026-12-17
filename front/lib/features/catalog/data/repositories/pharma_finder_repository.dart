import 'package:front/core/api_client_interface.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/features/pharma_finder/data/models/pharma_finder_models.dart';

class PharmaFinderRepository {
  final ApiClientInterface _api;

  PharmaFinderRepository(this._api);

  /// `GET /v1/search-insights?days=&branch_id=` (staff auth).
  Future<SearchInsightsResponse> searchInsights({
    int days = 30,
    int? branchId,
  }) async {
    final res = await _api.get(
      '/v1/search-insights',
      queryParameters: {'days': days, 'branch_id': branchId},
    );
    return SearchInsightsResponse.fromJson(bodyMap(res.data));
  }

  /// `POST /v1/onboarding` — creates pharmacy + owner + branch.
  Future<Map<String, dynamic>> onboard(OnboardRequest request) async {
    final res = await _api.post('/v1/onboarding', data: request.toJson());
    return bodyMap(res.data);
  }
}
