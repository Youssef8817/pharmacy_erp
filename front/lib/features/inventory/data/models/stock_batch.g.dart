// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_batch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StockBatch _$StockBatchFromJson(Map<String, dynamic> json) => StockBatch(
  id: (json['id'] as num).toInt(),
  pharmacyId: (json['pharmacyId'] as num).toInt(),
  drugId: (json['drugId'] as num).toInt(),
  batchNo: json['batchNo'] as String,
  drugNameAr: json['drugNameAr'] as String?,
  drugNameEn: json['drugNameEn'] as String?,
  qty: (json['qty'] as num).toInt(),
  expiryDate: json['expiryDate'] as String,
  unitCost: (json['unitCost'] as num).toDouble(),
  createdAt: json['createdAt'] as String,
  updatedAt: json['updatedAt'] as String,
);

Map<String, dynamic> _$StockBatchToJson(StockBatch instance) =>
    <String, dynamic>{
      'id': instance.id,
      'pharmacyId': instance.pharmacyId,
      'drugId': instance.drugId,
      'batchNo': instance.batchNo,
      'drugNameAr': instance.drugNameAr,
      'drugNameEn': instance.drugNameEn,
      'qty': instance.qty,
      'expiryDate': instance.expiryDate,
      'unitCost': instance.unitCost,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };

BatchPick _$BatchPickFromJson(Map<String, dynamic> json) => BatchPick(
  batchId: (json['batchId'] as num).toInt(),
  qty: (json['qty'] as num).toInt(),
  expiryDate: json['expiryDate'] as String,
);

Map<String, dynamic> _$BatchPickToJson(BatchPick instance) => <String, dynamic>{
  'batchId': instance.batchId,
  'qty': instance.qty,
  'expiryDate': instance.expiryDate,
};

FefoPickRequest _$FefoPickRequestFromJson(Map<String, dynamic> json) =>
    FefoPickRequest(
      drugId: (json['drugId'] as num).toInt(),
      qty: (json['qty'] as num).toInt(),
    );

Map<String, dynamic> _$FefoPickRequestToJson(FefoPickRequest instance) =>
    <String, dynamic>{'drugId': instance.drugId, 'qty': instance.qty};

FefoPickResponse _$FefoPickResponseFromJson(Map<String, dynamic> json) =>
    FefoPickResponse(
      batches: (json['batches'] as List<dynamic>)
          .map((e) => BatchPick.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalAvailable: (json['totalAvailable'] as num).toInt(),
    );

Map<String, dynamic> _$FefoPickResponseToJson(FefoPickResponse instance) =>
    <String, dynamic>{
      'batches': instance.batches,
      'totalAvailable': instance.totalAvailable,
    };

PaginatedStockBatchResponse _$PaginatedStockBatchResponseFromJson(
  Map<String, dynamic> json,
) => PaginatedStockBatchResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => StockBatch.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['nextCursor'] as String?,
  hasMore: json['hasMore'] as bool,
);

Map<String, dynamic> _$PaginatedStockBatchResponseToJson(
  PaginatedStockBatchResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'nextCursor': instance.nextCursor,
  'hasMore': instance.hasMore,
};
