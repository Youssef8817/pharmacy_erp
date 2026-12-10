// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleItem _$SaleItemFromJson(Map<String, dynamic> json) => SaleItem(
  drugId: (json['drugId'] as num).toInt(),
  drugNameAr: json['drugNameAr'] as String,
  drugNameEn: json['drugNameEn'] as String,
  qty: (json['qty'] as num).toInt(),
  unitPrice: (json['unitPrice'] as num).toDouble(),
  discount: (json['discount'] as num).toDouble(),
  lineTotal: (json['lineTotal'] as num).toDouble(),
  batchId: (json['batchId'] as num).toInt(),
  batchExpiry: json['batchExpiry'] as String,
);

Map<String, dynamic> _$SaleItemToJson(SaleItem instance) => <String, dynamic>{
  'drugId': instance.drugId,
  'drugNameAr': instance.drugNameAr,
  'drugNameEn': instance.drugNameEn,
  'qty': instance.qty,
  'unitPrice': instance.unitPrice,
  'discount': instance.discount,
  'lineTotal': instance.lineTotal,
  'batchId': instance.batchId,
  'batchExpiry': instance.batchExpiry,
};

Sale _$SaleFromJson(Map<String, dynamic> json) => Sale(
  id: (json['id'] as num).toInt(),
  pharmacyId: (json['pharmacyId'] as num).toInt(),
  userId: (json['userId'] as num).toInt(),
  items: (json['items'] as List<dynamic>)
      .map((e) => SaleItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  subtotal: (json['subtotal'] as num).toDouble(),
  discount: (json['discount'] as num).toDouble(),
  tax: (json['tax'] as num).toDouble(),
  total: (json['total'] as num).toDouble(),
  paymentMethod: json['paymentMethod'] as String,
  amountPaid: (json['amountPaid'] as num).toDouble(),
  changeAmount: (json['changeAmount'] as num).toDouble(),
  createdAt: json['createdAt'] as String,
  updatedAt: json['updatedAt'] as String,
);

Map<String, dynamic> _$SaleToJson(Sale instance) => <String, dynamic>{
  'id': instance.id,
  'pharmacyId': instance.pharmacyId,
  'userId': instance.userId,
  'items': instance.items,
  'subtotal': instance.subtotal,
  'discount': instance.discount,
  'tax': instance.tax,
  'total': instance.total,
  'paymentMethod': instance.paymentMethod,
  'amountPaid': instance.amountPaid,
  'changeAmount': instance.changeAmount,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
};

CreateSaleRequest _$CreateSaleRequestFromJson(Map<String, dynamic> json) =>
    CreateSaleRequest(
      items: (json['items'] as List<dynamic>)
          .map((e) => CreateSaleItemRequest.fromJson(e as Map<String, dynamic>))
          .toList(),
      discount: (json['discount'] as num).toDouble(),
      paymentMethod: json['paymentMethod'] as String,
      amountPaid: (json['amountPaid'] as num).toDouble(),
    );

Map<String, dynamic> _$CreateSaleRequestToJson(CreateSaleRequest instance) =>
    <String, dynamic>{
      'items': instance.items,
      'discount': instance.discount,
      'paymentMethod': instance.paymentMethod,
      'amountPaid': instance.amountPaid,
    };

CreateSaleItemRequest _$CreateSaleItemRequestFromJson(
  Map<String, dynamic> json,
) => CreateSaleItemRequest(
  drugId: (json['drugId'] as num).toInt(),
  qty: (json['qty'] as num).toInt(),
  discount: (json['discount'] as num).toDouble(),
);

Map<String, dynamic> _$CreateSaleItemRequestToJson(
  CreateSaleItemRequest instance,
) => <String, dynamic>{
  'drugId': instance.drugId,
  'qty': instance.qty,
  'discount': instance.discount,
};

PaginatedSaleResponse _$PaginatedSaleResponseFromJson(
  Map<String, dynamic> json,
) => PaginatedSaleResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => Sale.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['nextCursor'] as String?,
  hasMore: json['hasMore'] as bool,
);

Map<String, dynamic> _$PaginatedSaleResponseToJson(
  PaginatedSaleResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'nextCursor': instance.nextCursor,
  'hasMore': instance.hasMore,
};
