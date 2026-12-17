import 'package:front/core/api_client_interface.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/features/inventory/data/models/stock_adjustment.dart';

class StockAdjustmentRepository {
  final ApiClientInterface _api;

  StockAdjustmentRepository(this._api);

  /// `POST /v1/stock/adjust` → `{ok: true}`.
  Future<StockAdjustmentResult> create(
    CreateStockAdjustmentRequest request,
  ) async {
    final res = await _api.post('/v1/stock/adjust', data: request.toJson());
    return StockAdjustmentResult.fromJson(bodyMap(res.data));
  }
}
