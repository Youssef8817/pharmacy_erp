// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalesSummary _$SalesSummaryFromJson(Map<String, dynamic> json) => SalesSummary(
  period: json['period'] as String,
  totalSales: (json['totalSales'] as num).toInt(),
  totalRevenue: (json['totalRevenue'] as num).toDouble(),
  totalDiscount: (json['totalDiscount'] as num).toDouble(),
  totalTax: (json['totalTax'] as num).toDouble(),
  totalItemsSold: (json['totalItemsSold'] as num).toInt(),
  paymentMethodBreakdown:
      (json['paymentMethodBreakdown'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
);

Map<String, dynamic> _$SalesSummaryToJson(SalesSummary instance) =>
    <String, dynamic>{
      'period': instance.period,
      'totalSales': instance.totalSales,
      'totalRevenue': instance.totalRevenue,
      'totalDiscount': instance.totalDiscount,
      'totalTax': instance.totalTax,
      'totalItemsSold': instance.totalItemsSold,
      'paymentMethodBreakdown': instance.paymentMethodBreakdown,
    };

ItemMovement _$ItemMovementFromJson(Map<String, dynamic> json) => ItemMovement(
  drugId: (json['drugId'] as num).toInt(),
  drugNameAr: json['drugNameAr'] as String,
  drugNameEn: json['drugNameEn'] as String,
  qtyIn: (json['qtyIn'] as num).toInt(),
  qtyOut: (json['qtyOut'] as num).toInt(),
  currentStock: (json['currentStock'] as num).toInt(),
  totalRevenue: (json['totalRevenue'] as num).toDouble(),
);

Map<String, dynamic> _$ItemMovementToJson(ItemMovement instance) =>
    <String, dynamic>{
      'drugId': instance.drugId,
      'drugNameAr': instance.drugNameAr,
      'drugNameEn': instance.drugNameEn,
      'qtyIn': instance.qtyIn,
      'qtyOut': instance.qtyOut,
      'currentStock': instance.currentStock,
      'totalRevenue': instance.totalRevenue,
    };

ExpiryReportItem _$ExpiryReportItemFromJson(Map<String, dynamic> json) =>
    ExpiryReportItem(
      drugId: (json['drugId'] as num).toInt(),
      drugNameAr: json['drugNameAr'] as String,
      drugNameEn: json['drugNameEn'] as String,
      batchId: (json['batchId'] as num).toInt(),
      qty: (json['qty'] as num).toInt(),
      expiryDate: json['expiryDate'] as String,
      daysUntilExpiry: (json['daysUntilExpiry'] as num).toInt(),
    );

Map<String, dynamic> _$ExpiryReportItemToJson(ExpiryReportItem instance) =>
    <String, dynamic>{
      'drugId': instance.drugId,
      'drugNameAr': instance.drugNameAr,
      'drugNameEn': instance.drugNameEn,
      'batchId': instance.batchId,
      'qty': instance.qty,
      'expiryDate': instance.expiryDate,
      'daysUntilExpiry': instance.daysUntilExpiry,
    };

LowStockItem _$LowStockItemFromJson(Map<String, dynamic> json) => LowStockItem(
  drugId: (json['drugId'] as num).toInt(),
  drugNameAr: json['drugNameAr'] as String,
  drugNameEn: json['drugNameEn'] as String,
  currentStock: (json['currentStock'] as num).toInt(),
  threshold: (json['threshold'] as num).toInt(),
);

Map<String, dynamic> _$LowStockItemToJson(LowStockItem instance) =>
    <String, dynamic>{
      'drugId': instance.drugId,
      'drugNameAr': instance.drugNameAr,
      'drugNameEn': instance.drugNameEn,
      'currentStock': instance.currentStock,
      'threshold': instance.threshold,
    };

ZReport _$ZReportFromJson(Map<String, dynamic> json) => ZReport(
  pharmacyId: (json['pharmacyId'] as num).toInt(),
  date: json['date'] as String,
  totalSales: (json['totalSales'] as num).toInt(),
  totalRevenue: (json['totalRevenue'] as num).toDouble(),
  totalDiscount: (json['totalDiscount'] as num).toDouble(),
  totalTax: (json['totalTax'] as num).toDouble(),
  cashTotal: (json['cashTotal'] as num).toDouble(),
  cardTotal: (json['cardTotal'] as num).toDouble(),
  walletTotal: (json['walletTotal'] as num).toDouble(),
  itemsSold: Map<String, int>.from(json['itemsSold'] as Map),
  openedAt: json['openedAt'] as String,
  closedAt: json['closedAt'] as String,
  userId: (json['userId'] as num).toInt(),
  userName: json['userName'] as String?,
);

Map<String, dynamic> _$ZReportToJson(ZReport instance) => <String, dynamic>{
  'pharmacyId': instance.pharmacyId,
  'date': instance.date,
  'totalSales': instance.totalSales,
  'totalRevenue': instance.totalRevenue,
  'totalDiscount': instance.totalDiscount,
  'totalTax': instance.totalTax,
  'cashTotal': instance.cashTotal,
  'cardTotal': instance.cardTotal,
  'walletTotal': instance.walletTotal,
  'itemsSold': instance.itemsSold,
  'openedAt': instance.openedAt,
  'closedAt': instance.closedAt,
  'userId': instance.userId,
  'userName': instance.userName,
};
