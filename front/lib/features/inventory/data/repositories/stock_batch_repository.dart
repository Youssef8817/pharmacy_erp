import 'package:front/core/api_client_interface.dart';
import '../models/stock_batch.dart';

class StockBatchRepository {
  final ApiClientInterface apiClient;
  StockBatchRepository(this.apiClient);

  Future<PaginatedStockBatchResponse> list({String? cursor, int? drugId, bool? expiringSoon}) async {
    final query = <String, dynamic>{if (cursor != null) 'cursor': cursor, if (drugId != null) 'drug_id': drugId, if (expiringSoon != null) 'expiring_soon': expiringSoon};
    final res = await apiClient.get('/api/v1/stock/batches', queryParameters: query);
    return PaginatedStockBatchResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<FefoPickResponse> fefoPick(FefoPickRequest request) async {
    final res = await apiClient.post('/api/v1/stock/fefo-pick', data: request.toJson());
    return FefoPickResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<StockBatch> getById(int id) async {
    final res = await apiClient.get('/api/v1/stock/batches/$id');
    return StockBatch.fromJson(res.data as Map<String, dynamic>);
  }
}