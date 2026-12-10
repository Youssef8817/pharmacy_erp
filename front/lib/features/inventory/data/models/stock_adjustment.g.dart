// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_adjustment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StockAdjustment _$StockAdjustmentFromJson(Map<String, dynamic> json) =>
    StockAdjustment(
      id: (json['id'] as num).toInt(),
      pharmacyId: (json['pharmacyId'] as num).toInt(),
      drugId: (json['drugId'] as num).toInt(),
      batchId: (json['batchId'] as num).toInt(),
      drugNameAr: json['drugNameAr'] as String?,
      drugNameEn: json['drugNameEn'] as String?,
      qtyChange: (json['qtyChange'] as num).toInt(),
      reason: json['reason'] as String,
      userId: (json['userId'] as num).toInt(),
      userName: json['userName'] as String?,
      createdAt: json['createdAt'] as String,
    );

Map<String, dynamic> _$StockAdjustmentToJson(StockAdjustment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'pharmacyId': instance.pharmacyId,
      'drugId': instance.drugId,
      'batchId': instance.batchId,
      'drugNameAr': instance.drugNameAr,
      'drugNameEn': instance.drugNameEn,
      'qtyChange': instance.qtyChange,
      'reason': instance.reason,
      'userId': instance.userId,
      'userName': instance.userName,
      'createdAt': instance.createdAt,
    };

CreateStockAdjustmentRequest _$CreateStockAdjustmentRequestFromJson(
  Map<String, dynamic> json,
) => CreateStockAdjustmentRequest(
  drugId: (json['drugId'] as num).toInt(),
  batchId: (json['batchId'] as num).toInt(),
  qtyChange: (json['qtyChange'] as num).toInt(),
  reason: json['reason'] as String,
);

Map<String, dynamic> _$CreateStockAdjustmentRequestToJson(
  CreateStockAdjustmentRequest instance,
) => <String, dynamic>{
  'drugId': instance.drugId,
  'batchId': instance.batchId,
  'qtyChange': instance.qtyChange,
  'reason': instance.reason,
};

PaginatedStockAdjustmentResponse _$PaginatedStockAdjustmentResponseFromJson(
  Map<String, dynamic> json,
) => PaginatedStockAdjustmentResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => StockAdjustment.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['nextCursor'] as String?,
  hasMore: json['hasMore'] as bool,
);

Map<String, dynamic> _$PaginatedStockAdjustmentResponseToJson(
  PaginatedStockAdjustmentResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'nextCursor': instance.nextCursor,
  'hasMore': instance.hasMore,
};
