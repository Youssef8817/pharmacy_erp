import 'package:json_annotation/json_annotation.dart';

part 'stock_batch.g.dart';

@JsonSerializable()
class StockBatch {
  final int id;
  final int pharmacyId;
  final int drugId;
  final String batchNo;
  final String? drugNameAr;
  final String? drugNameEn;
  final int qty;
  final String expiryDate;
  final double unitCost;
  final String createdAt;
  final String updatedAt;

  const StockBatch({
    required this.id,
    required this.pharmacyId,
    required this.drugId,
    required this.batchNo,
    this.drugNameAr,
    this.drugNameEn,
    required this.qty,
    required this.expiryDate,
    required this.unitCost,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StockBatch.fromJson(Map<String, dynamic> json) => _$StockBatchFromJson(json);
  Map<String, dynamic> toJson() => _$StockBatchToJson(this);

  StockBatch copyWith({
    int? id,
    int? pharmacyId,
    int? drugId,
    String? batchNo,
    String? drugNameAr,
    String? drugNameEn,
    int? qty,
    String? expiryDate,
    double? unitCost,
    String? createdAt,
    String? updatedAt,
  }) {
    return StockBatch(
      id: id ?? this.id,
      pharmacyId: pharmacyId ?? this.pharmacyId,
      drugId: drugId ?? this.drugId,
      batchNo: batchNo ?? this.batchNo,
      drugNameAr: drugNameAr ?? this.drugNameAr,
      drugNameEn: drugNameEn ?? this.drugNameEn,
      qty: qty ?? this.qty,
      expiryDate: expiryDate ?? this.expiryDate,
      unitCost: unitCost ?? this.unitCost,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockBatch &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          pharmacyId == other.pharmacyId &&
          drugId == other.drugId &&
          batchNo == other.batchNo &&
          drugNameAr == other.drugNameAr &&
          drugNameEn == other.drugNameEn &&
          qty == other.qty &&
          expiryDate == other.expiryDate &&
          unitCost == other.unitCost &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(id, pharmacyId, drugId, batchNo, drugNameAr, drugNameEn, qty, expiryDate, unitCost, createdAt, updatedAt);

  @override
  String toString() => 'StockBatch(id: $id, pharmacyId: $pharmacyId, drugId: $drugId, batchNo: $batchNo, drugNameAr: $drugNameAr, drugNameEn: $drugNameEn, qty: $qty, expiryDate: $expiryDate, unitCost: $unitCost, createdAt: $createdAt, updatedAt: $updatedAt)';
}

@JsonSerializable()
class BatchPick {
  final int batchId;
  final int qty;
  final String expiryDate;

  const BatchPick({
    required this.batchId,
    required this.qty,
    required this.expiryDate,
  });

  factory BatchPick.fromJson(Map<String, dynamic> json) => _$BatchPickFromJson(json);
  Map<String, dynamic> toJson() => _$BatchPickToJson(this);

  BatchPick copyWith({
    int? batchId,
    int? qty,
    String? expiryDate,
  }) {
    return BatchPick(
      batchId: batchId ?? this.batchId,
      qty: qty ?? this.qty,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }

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

  @override
  String toString() => 'BatchPick(batchId: $batchId, qty: $qty, expiryDate: $expiryDate)';
}

@JsonSerializable()
class FefoPickRequest {
  final int drugId;
  final int qty;

  const FefoPickRequest({
    required this.drugId,
    required this.qty,
  });

  factory FefoPickRequest.fromJson(Map<String, dynamic> json) => _$FefoPickRequestFromJson(json);
  Map<String, dynamic> toJson() => _$FefoPickRequestToJson(this);

  FefoPickRequest copyWith({
    int? drugId,
    int? qty,
  }) {
    return FefoPickRequest(
      drugId: drugId ?? this.drugId,
      qty: qty ?? this.qty,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FefoPickRequest &&
          runtimeType == other.runtimeType &&
          drugId == other.drugId &&
          qty == other.qty;

  @override
  int get hashCode => Object.hash(drugId, qty);

  @override
  String toString() => 'FefoPickRequest(drugId: $drugId, qty: $qty)';
}

@JsonSerializable()
class FefoPickResponse {
  final List<BatchPick> batches;
  final int totalAvailable;

  const FefoPickResponse({
    required this.batches,
    required this.totalAvailable,
  });

  factory FefoPickResponse.fromJson(Map<String, dynamic> json) => _$FefoPickResponseFromJson(json);
  Map<String, dynamic> toJson() => _$FefoPickResponseToJson(this);

  FefoPickResponse copyWith({
    List<BatchPick>? batches,
    int? totalAvailable,
  }) {
    return FefoPickResponse(
      batches: batches ?? this.batches,
      totalAvailable: totalAvailable ?? this.totalAvailable,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FefoPickResponse &&
          runtimeType == other.runtimeType &&
          batches == other.batches &&
          totalAvailable == other.totalAvailable;

  @override
  int get hashCode => Object.hash(batches, totalAvailable);

  @override
  String toString() => 'FefoPickResponse(batches: $batches, totalAvailable: $totalAvailable)';
}

@JsonSerializable()
class PaginatedStockBatchResponse {
  final List<StockBatch> items;
  final String? nextCursor;
  final bool hasMore;

  const PaginatedStockBatchResponse({
    required this.items,
    this.nextCursor,
    required this.hasMore,
  });

  factory PaginatedStockBatchResponse.fromJson(Map<String, dynamic> json) => _$PaginatedStockBatchResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PaginatedStockBatchResponseToJson(this);

  PaginatedStockBatchResponse copyWith({
    List<StockBatch>? items,
    String? nextCursor,
    bool? hasMore,
  }) {
    return PaginatedStockBatchResponse(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginatedStockBatchResponse &&
          runtimeType == other.runtimeType &&
          items == other.items &&
          nextCursor == other.nextCursor &&
          hasMore == other.hasMore;

  @override
  int get hashCode => Object.hash(items, nextCursor, hasMore);

  @override
  String toString() => 'PaginatedStockBatchResponse(items: $items, nextCursor: $nextCursor, hasMore: $hasMore)';
}