import 'package:front/core/api_client_interface.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/features/inventory/data/models/stock_batch.dart';
import 'package:front/features/reports/data/models/report.dart';

class StockBatchRepository {
  final ApiClientInterface _api;

  StockBatchRepository(this._api);

  /// First FEFO batch for a drug in the caller's branch, or null when no
  /// unexpired stock exists (backend returns an empty body in that case).
  Future<StockBatch?> fefoFirstBatch(int drugId) async {
    final res = await _api.get('/v1/stock/fefo/$drugId');
    final data = res.data;
    if (data is! Map) return null;
    final map = bodyMap(data);
    if (map.isEmpty || map['id'] == null) return null;
    return StockBatch.fromJson(map);
  }

  /// `GET /v1/stock/low` → `[{drug_id, total}]` for the caller's branch.
  Future<List<LowStockItem>> lowStock() async {
    final res = await _api.get('/v1/stock/low');
    return asList(res.data, LowStockItem.fromJson);
  }

  /// `GET /v1/stock/near-expiry` → batches expiring within 90 days.
  Future<List<StockBatch>> nearExpiry() async {
    final res = await _api.get('/v1/stock/near-expiry');
    return asList(res.data, StockBatch.fromJson);
  }

  /// `POST /v1/stock/receive` — creates a batch + stock movement.
  Future<StockBatch> receive(ReceiveStockRequest request) async {
    final res = await _api.post('/v1/stock/receive', data: request.toJson());
    return StockBatch.fromJson(bodyMap(res.data));
  }
}
