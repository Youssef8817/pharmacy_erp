import 'package:front/core/api_client_interface.dart';
import '../models/stock_adjustment.dart';

class StockAdjustmentRepository {
  final ApiClientInterface apiClient;
  StockAdjustmentRepository(this.apiClient);

  Future<PaginatedStockAdjustmentResponse> list({String? cursor}) async {
    final res = await apiClient.get('/api/v1/stock/adjustments', queryParameters: {if (cursor != null) 'cursor': cursor});
    return PaginatedStockAdjustmentResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<StockAdjustment> create(CreateStockAdjustmentRequest request) async {
    final res = await apiClient.post('/api/v1/stock/adjust', data: request.toJson());
    return StockAdjustment.fromJson(res.data as Map<String, dynamic>);
  }
}