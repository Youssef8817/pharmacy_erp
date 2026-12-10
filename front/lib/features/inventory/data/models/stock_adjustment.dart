import 'package:json_annotation/json_annotation.dart';

part 'stock_adjustment.g.dart';

@JsonSerializable()
class StockAdjustment {
  final int id;
  final int pharmacyId;
  final int drugId;
  final int batchId;
  final String? drugNameAr;
  final String? drugNameEn;
  final int qtyChange;
  final String reason;
  final int userId;
  final String? userName;
  final String createdAt;

  const StockAdjustment({
    required this.id,
    required this.pharmacyId,
    required this.drugId,
    required this.batchId,
    this.drugNameAr,
    this.drugNameEn,
    required this.qtyChange,
    required this.reason,
    required this.userId,
    this.userName,
    required this.createdAt,
  });

  factory StockAdjustment.fromJson(Map<String, dynamic> json) => _$StockAdjustmentFromJson(json);
  Map<String, dynamic> toJson() => _$StockAdjustmentToJson(this);

  StockAdjustment copyWith({
    int? id,
    int? pharmacyId,
    int? drugId,
    int? batchId,
    String? drugNameAr,
    String? drugNameEn,
    int? qtyChange,
    String? reason,
    int? userId,
    String? userName,
    String? createdAt,
  }) {
    return StockAdjustment(
      id: id ?? this.id,
      pharmacyId: pharmacyId ?? this.pharmacyId,
      drugId: drugId ?? this.drugId,
      batchId: batchId ?? this.batchId,
      drugNameAr: drugNameAr ?? this.drugNameAr,
      drugNameEn: drugNameEn ?? this.drugNameEn,
      qtyChange: qtyChange ?? this.qtyChange,
      reason: reason ?? this.reason,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockAdjustment &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          pharmacyId == other.pharmacyId &&
          drugId == other.drugId &&
          batchId == other.batchId &&
          drugNameAr == other.drugNameAr &&
          drugNameEn == other.drugNameEn &&
          qtyChange == other.qtyChange &&
          reason == other.reason &&
          userId == other.userId &&
          userName == other.userName &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(id, pharmacyId, drugId, batchId, drugNameAr, drugNameEn, qtyChange, reason, userId, userName, createdAt);

  @override
  String toString() => 'StockAdjustment(id: $id, pharmacyId: $pharmacyId, drugId: $drugId, batchId: $batchId, drugNameAr: $drugNameAr, drugNameEn: $drugNameEn, qtyChange: $qtyChange, reason: $reason, userId: $userId, userName: $userName, createdAt: $createdAt)';
}

@JsonSerializable()
class CreateStockAdjustmentRequest {
  final int drugId;
  final int batchId;
  final int qtyChange;
  final String reason;

  const CreateStockAdjustmentRequest({
    required this.drugId,
    required this.batchId,
    required this.qtyChange,
    required this.reason,
  });

  factory CreateStockAdjustmentRequest.fromJson(Map<String, dynamic> json) => _$CreateStockAdjustmentRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CreateStockAdjustmentRequestToJson(this);

  CreateStockAdjustmentRequest copyWith({
    int? drugId,
    int? batchId,
    int? qtyChange,
    String? reason,
  }) {
    return CreateStockAdjustmentRequest(
      drugId: drugId ?? this.drugId,
      batchId: batchId ?? this.batchId,
      qtyChange: qtyChange ?? this.qtyChange,
      reason: reason ?? this.reason,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateStockAdjustmentRequest &&
          runtimeType == other.runtimeType &&
          drugId == other.drugId &&
          batchId == other.batchId &&
          qtyChange == other.qtyChange &&
          reason == other.reason;

  @override
  int get hashCode => Object.hash(drugId, batchId, qtyChange, reason);

  @override
  String toString() => 'CreateStockAdjustmentRequest(drugId: $drugId, batchId: $batchId, qtyChange: $qtyChange, reason: $reason)';
}

@JsonSerializable()
class PaginatedStockAdjustmentResponse {
  final List<StockAdjustment> items;
  final String? nextCursor;
  final bool hasMore;

  const PaginatedStockAdjustmentResponse({
    required this.items,
    this.nextCursor,
    required this.hasMore,
  });

  factory PaginatedStockAdjustmentResponse.fromJson(Map<String, dynamic> json) => _$PaginatedStockAdjustmentResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PaginatedStockAdjustmentResponseToJson(this);

  PaginatedStockAdjustmentResponse copyWith({
    List<StockAdjustment>? items,
    String? nextCursor,
    bool? hasMore,
  }) {
    return PaginatedStockAdjustmentResponse(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginatedStockAdjustmentResponse &&
          runtimeType == other.runtimeType &&
          items == other.items &&
          nextCursor == other.nextCursor &&
          hasMore == other.hasMore;

  @override
  int get hashCode => Object.hash(items, nextCursor, hasMore);

  @override
  String toString() => 'PaginatedStockAdjustmentResponse(items: $items, nextCursor: $nextCursor, hasMore: $hasMore)';
}