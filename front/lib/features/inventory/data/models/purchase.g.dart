// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PurchaseItem _$PurchaseItemFromJson(Map<String, dynamic> json) => PurchaseItem(
  drugId: (json['drugId'] as num).toInt(),
  drugNameAr: json['drugNameAr'] as String,
  drugNameEn: json['drugNameEn'] as String,
  qtyOrdered: (json['qtyOrdered'] as num).toInt(),
  qtyReceived: (json['qtyReceived'] as num).toInt(),
  unitCost: (json['unitCost'] as num).toDouble(),
  lineTotal: (json['lineTotal'] as num).toDouble(),
);

Map<String, dynamic> _$PurchaseItemToJson(PurchaseItem instance) =>
    <String, dynamic>{
      'drugId': instance.drugId,
      'drugNameAr': instance.drugNameAr,
      'drugNameEn': instance.drugNameEn,
      'qtyOrdered': instance.qtyOrdered,
      'qtyReceived': instance.qtyReceived,
      'unitCost': instance.unitCost,
      'lineTotal': instance.lineTotal,
    };

Purchase _$PurchaseFromJson(Map<String, dynamic> json) => Purchase(
  id: (json['id'] as num).toInt(),
  pharmacyId: (json['pharmacyId'] as num).toInt(),
  supplierId: (json['supplierId'] as num).toInt(),
  supplierName: json['supplierName'] as String?,
  items: (json['items'] as List<dynamic>)
      .map((e) => PurchaseItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  subtotal: (json['subtotal'] as num).toDouble(),
  tax: (json['tax'] as num).toDouble(),
  total: (json['total'] as num).toDouble(),
  status: json['status'] as String,
  expectedDate: json['expectedDate'] as String,
  receivedAt: json['receivedAt'] as String?,
  createdAt: json['createdAt'] as String,
  updatedAt: json['updatedAt'] as String,
);

Map<String, dynamic> _$PurchaseToJson(Purchase instance) => <String, dynamic>{
  'id': instance.id,
  'pharmacyId': instance.pharmacyId,
  'supplierId': instance.supplierId,
  'supplierName': instance.supplierName,
  'items': instance.items,
  'subtotal': instance.subtotal,
  'tax': instance.tax,
  'total': instance.total,
  'status': instance.status,
  'expectedDate': instance.expectedDate,
  'receivedAt': instance.receivedAt,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
};

CreatePurchaseRequest _$CreatePurchaseRequestFromJson(
  Map<String, dynamic> json,
) => CreatePurchaseRequest(
  supplierId: (json['supplierId'] as num).toInt(),
  items: (json['items'] as List<dynamic>)
      .map((e) => CreatePurchaseItemRequest.fromJson(e as Map<String, dynamic>))
      .toList(),
  expectedDate: json['expectedDate'] as String,
);

Map<String, dynamic> _$CreatePurchaseRequestToJson(
  CreatePurchaseRequest instance,
) => <String, dynamic>{
  'supplierId': instance.supplierId,
  'items': instance.items,
  'expectedDate': instance.expectedDate,
};

CreatePurchaseItemRequest _$CreatePurchaseItemRequestFromJson(
  Map<String, dynamic> json,
) => CreatePurchaseItemRequest(
  drugId: (json['drugId'] as num).toInt(),
  qty: (json['qty'] as num).toInt(),
  unitCost: (json['unitCost'] as num).toDouble(),
);

Map<String, dynamic> _$CreatePurchaseItemRequestToJson(
  CreatePurchaseItemRequest instance,
) => <String, dynamic>{
  'drugId': instance.drugId,
  'qty': instance.qty,
  'unitCost': instance.unitCost,
};

ReceivePurchaseRequest _$ReceivePurchaseRequestFromJson(
  Map<String, dynamic> json,
) => ReceivePurchaseRequest(
  items: (json['items'] as List<dynamic>)
      .map(
        (e) => ReceivePurchaseItemRequest.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$ReceivePurchaseRequestToJson(
  ReceivePurchaseRequest instance,
) => <String, dynamic>{'items': instance.items};

ReceivePurchaseItemRequest _$ReceivePurchaseItemRequestFromJson(
  Map<String, dynamic> json,
) => ReceivePurchaseItemRequest(
  drugId: (json['drugId'] as num).toInt(),
  qtyReceived: (json['qtyReceived'] as num).toInt(),
  expiryDate: json['expiryDate'] as String,
);

Map<String, dynamic> _$ReceivePurchaseItemRequestToJson(
  ReceivePurchaseItemRequest instance,
) => <String, dynamic>{
  'drugId': instance.drugId,
  'qtyReceived': instance.qtyReceived,
  'expiryDate': instance.expiryDate,
};

PaginatedPurchaseResponse _$PaginatedPurchaseResponseFromJson(
  Map<String, dynamic> json,
) => PaginatedPurchaseResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => Purchase.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['nextCursor'] as String?,
  hasMore: json['hasMore'] as bool,
);

Map<String, dynamic> _$PaginatedPurchaseResponseToJson(
  PaginatedPurchaseResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'nextCursor': instance.nextCursor,
  'hasMore': instance.hasMore,
};
