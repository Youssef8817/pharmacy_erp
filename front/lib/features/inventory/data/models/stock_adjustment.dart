import 'package:front/core/json_helpers.dart';

/// Backend `AdjustStockRequest`: `POST /v1/stock/adjust` → `{ok: true}`.
class CreateStockAdjustmentRequest {
  final int drugId;
  final int batchId;
  final int qtyChange;
  final String reason;
  final String? clientRequestId;

  const CreateStockAdjustmentRequest({
    required this.drugId,
    required this.batchId,
    required this.qtyChange,
    required this.reason,
    this.clientRequestId,
  });

  factory CreateStockAdjustmentRequest.fromJson(Map<String, dynamic> json) {
    return CreateStockAdjustmentRequest(
      drugId: asIntOr(json['drug_id'], 0),
      batchId: asIntOr(json['batch_id'], 0),
      qtyChange: asIntOr(json['qty_change'], 0),
      reason: asStringOr(json['reason'], ''),
      clientRequestId: asString(json['client_request_id']),
    );
  }

  Map<String, dynamic> toJson() => {
    'drug_id': drugId,
    'batch_id': batchId,
    'qty_change': qtyChange,
    'reason': reason,
    if (clientRequestId != null) 'client_request_id': clientRequestId,
  };
}

/// Parsed acknowledgement of a stock adjustment (`{ok: true}`).
class StockAdjustmentResult {
  final bool ok;

  const StockAdjustmentResult({required this.ok});

  factory StockAdjustmentResult.fromJson(Map<String, dynamic> json) {
    return StockAdjustmentResult(ok: asBool(json['ok']));
  }
}
