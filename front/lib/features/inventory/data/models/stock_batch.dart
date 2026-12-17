import 'package:collection/collection.dart';
import 'package:front/core/json_helpers.dart';

/// Stock batch as returned by receive/low-stock/near-expiry endpoints.
/// `drug_name_*` are not sent by the backend and stay null.
class StockBatch {
  final int id;
  final int? pharmacyId;
  final int? branchId;
  final int drugId;
  final String batchNo;
  final String? drugNameAr;
  final String? drugNameEn;
  final int qty;
  final String? expiryDate;
  final String? createdAt;
  final String? updatedAt;

  const StockBatch({
    required this.id,
    this.pharmacyId,
    this.branchId,
    required this.drugId,
    required this.batchNo,
    this.drugNameAr,
    this.drugNameEn,
    required this.qty,
    this.expiryDate,
    this.createdAt,
    this.updatedAt,
  });

  factory StockBatch.fromJson(Map<String, dynamic> json) {
    return StockBatch(
      id: asIntOr(json['id'], 0),
      pharmacyId: asInt(json['pharmacy_id']),
      branchId: asInt(json['branch_id']),
      drugId: asIntOr(json['drug_id'], 0),
      batchNo: asStringOr(json['batch_no'], ''),
      drugNameAr: asString(json['drug_name_ar']),
      drugNameEn: asString(json['drug_name_en']),
      qty: asIntOr(json['qty'], 0),
      expiryDate: asString(json['expiry_date']),
      createdAt: asString(json['created_at']),
      updatedAt: asString(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'pharmacy_id': pharmacyId,
    'branch_id': branchId,
    'drug_id': drugId,
    'batch_no': batchNo,
    'qty': qty,
    'expiry_date': expiryDate,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockBatch &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          pharmacyId == other.pharmacyId &&
          branchId == other.branchId &&
          drugId == other.drugId &&
          batchNo == other.batchNo &&
          drugNameAr == other.drugNameAr &&
          drugNameEn == other.drugNameEn &&
          qty == other.qty &&
          expiryDate == other.expiryDate &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    pharmacyId,
    branchId,
    drugId,
    batchNo,
    drugNameAr,
    drugNameEn,
    qty,
    expiryDate,
    createdAt,
    updatedAt,
  );

  @override
  String toString() =>
      'StockBatch(id: $id, drugId: $drugId, batchNo: $batchNo, qty: $qty, expiry: $expiryDate)';
}

/// Backend `ReceiveStockRequest`: `POST /v1/stock/receive`.
class ReceiveStockRequest {
  final int drugId;
  final String batchNo;
  final String expiryDate;
  final int qty;

  const ReceiveStockRequest({
    required this.drugId,
    required this.batchNo,
    required this.expiryDate,
    required this.qty,
  });

  Map<String, dynamic> toJson() => {
    'drug_id': drugId,
    'batch_no': batchNo,
    'expiry_date': expiryDate,
    'qty': qty,
  };
}

class BatchPick {
  final int batchId;
  final int qty;
  final String expiryDate;

  const BatchPick({
    required this.batchId,
    required this.qty,
    required this.expiryDate,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BatchPick &&
          runtimeType == other.runtimeType &&
          batchId == other.batchId &&
          qty == other.qty &&
          expiryDate == other.expiryDate;

  @override
  int get hashCode => Object.hash(batchId, qty, expiryDate);
}

/// Helper kept for call-site readability: equality for lists of batches.
const listEquality = ListEquality<StockBatch>();
