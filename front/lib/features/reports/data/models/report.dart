import 'package:front/core/json_helpers.dart';

/// One aggregated low-stock row: API returns `{drug_id, total}` where
/// `total` is the summed quantity across batches (backend `SUM(qty)`).
class LowStockItem {
  final int drugId;
  final int totalQty;

  const LowStockItem({required this.drugId, required this.totalQty});

  factory LowStockItem.fromJson(Map<String, dynamic> json) {
    return LowStockItem(
      drugId: asIntOr(json['drug_id'], 0),
      totalQty: asIntOr(json['total'], 0),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LowStockItem &&
          runtimeType == other.runtimeType &&
          drugId == other.drugId &&
          totalQty == other.totalQty;

  @override
  int get hashCode => Object.hash(drugId, totalQty);
}

/// One top-selling row: `{drug_id, total}` summed sold quantity.
class TopSellingItem {
  final int drugId;
  final int totalQty;

  const TopSellingItem({required this.drugId, required this.totalQty});

  factory TopSellingItem.fromJson(Map<String, dynamic> json) {
    return TopSellingItem(
      drugId: asIntOr(json['drug_id'], 0),
      totalQty: asIntOr(json['total'], 0),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TopSellingItem &&
          runtimeType == other.runtimeType &&
          drugId == other.drugId &&
          totalQty == other.totalQty;

  @override
  int get hashCode => Object.hash(drugId, totalQty);
}

/// One `stock_movements` row from `GET /v1/reports/item-movement/{drug}`.
class StockMovement {
  final int id;
  final int? drugId;
  final int? stockBatchId;
  final String type;
  final int qtyChange;
  final String? ref;
  final String? createdAt;

  const StockMovement({
    required this.id,
    this.drugId,
    this.stockBatchId,
    required this.type,
    required this.qtyChange,
    this.ref,
    this.createdAt,
  });

  factory StockMovement.fromJson(Map<String, dynamic> json) {
    return StockMovement(
      id: asIntOr(json['id'], 0),
      drugId: asInt(json['drug_id']),
      stockBatchId: asInt(json['stock_batch_id']),
      type: asStringOr(json['type'], ''),
      qtyChange: asIntOr(json['qty_change'], 0),
      ref: asString(json['ref']),
      createdAt: asString(json['created_at']),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockMovement &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          drugId == other.drugId &&
          stockBatchId == other.stockBatchId &&
          type == other.type &&
          qtyChange == other.qtyChange &&
          ref == other.ref &&
          createdAt == other.createdAt;

  @override
  int get hashCode =>
      Object.hash(id, drugId, stockBatchId, type, qtyChange, ref, createdAt);
}
