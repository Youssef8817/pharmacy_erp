import 'package:json_annotation/json_annotation.dart';

part 'report.g.dart';

@JsonSerializable()
class SalesSummary {
  final String period;
  final int totalSales;
  final double totalRevenue;
  final double totalDiscount;
  final double totalTax;
  final int totalItemsSold;
  final Map<String, double> paymentMethodBreakdown;

  const SalesSummary({
    required this.period,
    required this.totalSales,
    required this.totalRevenue,
    required this.totalDiscount,
    required this.totalTax,
    required this.totalItemsSold,
    required this.paymentMethodBreakdown,
  });

  factory SalesSummary.fromJson(Map<String, dynamic> json) => _$SalesSummaryFromJson(json);
  Map<String, dynamic> toJson() => _$SalesSummaryToJson(this);

  SalesSummary copyWith({
    String? period,
    int? totalSales,
    double? totalRevenue,
    double? totalDiscount,
    double? totalTax,
    int? totalItemsSold,
    Map<String, double>? paymentMethodBreakdown,
  }) {
    return SalesSummary(
      period: period ?? this.period,
      totalSales: totalSales ?? this.totalSales,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      totalDiscount: totalDiscount ?? this.totalDiscount,
      totalTax: totalTax ?? this.totalTax,
      totalItemsSold: totalItemsSold ?? this.totalItemsSold,
      paymentMethodBreakdown: paymentMethodBreakdown ?? this.paymentMethodBreakdown,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SalesSummary &&
          runtimeType == other.runtimeType &&
          period == other.period &&
          totalSales == other.totalSales &&
          totalRevenue == other.totalRevenue &&
          totalDiscount == other.totalDiscount &&
          totalTax == other.totalTax &&
          totalItemsSold == other.totalItemsSold &&
          paymentMethodBreakdown == other.paymentMethodBreakdown;

  @override
  int get hashCode => Object.hash(period, totalSales, totalRevenue, totalDiscount, totalTax, totalItemsSold, paymentMethodBreakdown);

  @override
  String toString() => 'SalesSummary(period: $period, totalSales: $totalSales, totalRevenue: $totalRevenue, totalDiscount: $totalDiscount, totalTax: $totalTax, totalItemsSold: $totalItemsSold, paymentMethodBreakdown: $paymentMethodBreakdown)';
}

@JsonSerializable()
class ItemMovement {
  final int drugId;
  final String drugNameAr;
  final String drugNameEn;
  final int qtyIn;
  final int qtyOut;
  final int currentStock;
  final double totalRevenue;

  const ItemMovement({
    required this.drugId,
    required this.drugNameAr,
    required this.drugNameEn,
    required this.qtyIn,
    required this.qtyOut,
    required this.currentStock,
    required this.totalRevenue,
  });

  factory ItemMovement.fromJson(Map<String, dynamic> json) => _$ItemMovementFromJson(json);
  Map<String, dynamic> toJson() => _$ItemMovementToJson(this);

  ItemMovement copyWith({
    int? drugId,
    String? drugNameAr,
    String? drugNameEn,
    int? qtyIn,
    int? qtyOut,
    int? currentStock,
    double? totalRevenue,
  }) {
    return ItemMovement(
      drugId: drugId ?? this.drugId,
      drugNameAr: drugNameAr ?? this.drugNameAr,
      drugNameEn: drugNameEn ?? this.drugNameEn,
      qtyIn: qtyIn ?? this.qtyIn,
      qtyOut: qtyOut ?? this.qtyOut,
      currentStock: currentStock ?? this.currentStock,
      totalRevenue: totalRevenue ?? this.totalRevenue,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ItemMovement &&
          runtimeType == other.runtimeType &&
          drugId == other.drugId &&
          drugNameAr == other.drugNameAr &&
          drugNameEn == other.drugNameEn &&
          qtyIn == other.qtyIn &&
          qtyOut == other.qtyOut &&
          currentStock == other.currentStock &&
          totalRevenue == other.totalRevenue;

  @override
  int get hashCode => Object.hash(drugId, drugNameAr, drugNameEn, qtyIn, qtyOut, currentStock, totalRevenue);

  @override
  String toString() => 'ItemMovement(drugId: $drugId, drugNameAr: $drugNameAr, drugNameEn: $drugNameEn, qtyIn: $qtyIn, qtyOut: $qtyOut, currentStock: $currentStock, totalRevenue: $totalRevenue)';
}

@JsonSerializable()
class ExpiryReportItem {
  final int drugId;
  final String drugNameAr;
  final String drugNameEn;
  final int batchId;
  final int qty;
  final String expiryDate;
  final int daysUntilExpiry;

  const ExpiryReportItem({
    required this.drugId,
    required this.drugNameAr,
    required this.drugNameEn,
    required this.batchId,
    required this.qty,
    required this.expiryDate,
    required this.daysUntilExpiry,
  });

  factory ExpiryReportItem.fromJson(Map<String, dynamic> json) => _$ExpiryReportItemFromJson(json);
  Map<String, dynamic> toJson() => _$ExpiryReportItemToJson(this);

  ExpiryReportItem copyWith({
    int? drugId,
    String? drugNameAr,
    String? drugNameEn,
    int? batchId,
    int? qty,
    String? expiryDate,
    int? daysUntilExpiry,
  }) {
    return ExpiryReportItem(
      drugId: drugId ?? this.drugId,
      drugNameAr: drugNameAr ?? this.drugNameAr,
      drugNameEn: drugNameEn ?? this.drugNameEn,
      batchId: batchId ?? this.batchId,
      qty: qty ?? this.qty,
      expiryDate: expiryDate ?? this.expiryDate,
      daysUntilExpiry: daysUntilExpiry ?? this.daysUntilExpiry,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpiryReportItem &&
          runtimeType == other.runtimeType &&
          drugId == other.drugId &&
          drugNameAr == other.drugNameAr &&
          drugNameEn == other.drugNameEn &&
          batchId == other.batchId &&
          qty == other.qty &&
          expiryDate == other.expiryDate &&
          daysUntilExpiry == other.daysUntilExpiry;

  @override
  int get hashCode => Object.hash(drugId, drugNameAr, drugNameEn, batchId, qty, expiryDate, daysUntilExpiry);

  @override
  String toString() => 'ExpiryReportItem(drugId: $drugId, drugNameAr: $drugNameAr, drugNameEn: $drugNameEn, batchId: $batchId, qty: $qty, expiryDate: $expiryDate, daysUntilExpiry: $daysUntilExpiry)';
}

@JsonSerializable()
class LowStockItem {
  final int drugId;
  final String drugNameAr;
  final String drugNameEn;
  final int currentStock;
  final int threshold;

  const LowStockItem({
    required this.drugId,
    required this.drugNameAr,
    required this.drugNameEn,
    required this.currentStock,
    required this.threshold,
  });

  factory LowStockItem.fromJson(Map<String, dynamic> json) => _$LowStockItemFromJson(json);
  Map<String, dynamic> toJson() => _$LowStockItemToJson(this);

  LowStockItem copyWith({
    int? drugId,
    String? drugNameAr,
    String? drugNameEn,
    int? currentStock,
    int? threshold,
  }) {
    return LowStockItem(
      drugId: drugId ?? this.drugId,
      drugNameAr: drugNameAr ?? this.drugNameAr,
      drugNameEn: drugNameEn ?? this.drugNameEn,
      currentStock: currentStock ?? this.currentStock,
      threshold: threshold ?? this.threshold,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LowStockItem &&
          runtimeType == other.runtimeType &&
          drugId == other.drugId &&
          drugNameAr == other.drugNameAr &&
          drugNameEn == other.drugNameEn &&
          currentStock == other.currentStock &&
          threshold == other.threshold;

  @override
  int get hashCode => Object.hash(drugId, drugNameAr, drugNameEn, currentStock, threshold);

  @override
  String toString() => 'LowStockItem(drugId: $drugId, drugNameAr: $drugNameAr, drugNameEn: $drugNameEn, currentStock: $currentStock, threshold: $threshold)';
}

@JsonSerializable()
class ZReport {
  final int pharmacyId;
  final String date;
  final int totalSales;
  final double totalRevenue;
  final double totalDiscount;
  final double totalTax;
  final double cashTotal;
  final double cardTotal;
  final double walletTotal;
  final Map<String, int> itemsSold;
  final String openedAt;
  final String closedAt;
  final int userId;
  final String? userName;

  const ZReport({
    required this.pharmacyId,
    required this.date,
    required this.totalSales,
    required this.totalRevenue,
    required this.totalDiscount,
    required this.totalTax,
    required this.cashTotal,
    required this.cardTotal,
    required this.walletTotal,
    required this.itemsSold,
    required this.openedAt,
    required this.closedAt,
    required this.userId,
    this.userName,
  });

  factory ZReport.fromJson(Map<String, dynamic> json) => _$ZReportFromJson(json);
  Map<String, dynamic> toJson() => _$ZReportToJson(this);

  ZReport copyWith({
    int? pharmacyId,
    String? date,
    int? totalSales,
    double? totalRevenue,
    double? totalDiscount,
    double? totalTax,
    double? cashTotal,
    double? cardTotal,
    double? walletTotal,
    Map<String, int>? itemsSold,
    String? openedAt,
    String? closedAt,
    int? userId,
    String? userName,
  }) {
    return ZReport(
      pharmacyId: pharmacyId ?? this.pharmacyId,
      date: date ?? this.date,
      totalSales: totalSales ?? this.totalSales,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      totalDiscount: totalDiscount ?? this.totalDiscount,
      totalTax: totalTax ?? this.totalTax,
      cashTotal: cashTotal ?? this.cashTotal,
      cardTotal: cardTotal ?? this.cardTotal,
      walletTotal: walletTotal ?? this.walletTotal,
      itemsSold: itemsSold ?? this.itemsSold,
      openedAt: openedAt ?? this.openedAt,
      closedAt: closedAt ?? this.closedAt,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZReport &&
          runtimeType == other.runtimeType &&
          pharmacyId == other.pharmacyId &&
          date == other.date &&
          totalSales == other.totalSales &&
          totalRevenue == other.totalRevenue &&
          totalDiscount == other.totalDiscount &&
          totalTax == other.totalTax &&
          cashTotal == other.cashTotal &&
          cardTotal == other.cardTotal &&
          walletTotal == other.walletTotal &&
          itemsSold == other.itemsSold &&
          openedAt == other.openedAt &&
          closedAt == other.closedAt &&
          userId == other.userId &&
          userName == other.userName;

  @override
  int get hashCode => Object.hash(pharmacyId, date, totalSales, totalRevenue, totalDiscount, totalTax, cashTotal, cardTotal, walletTotal, itemsSold, openedAt, closedAt, userId, userName);

  @override
  String toString() => 'ZReport(pharmacyId: $pharmacyId, date: $date, totalSales: $totalSales, totalRevenue: $totalRevenue, totalDiscount: $totalDiscount, totalTax: $totalTax, cashTotal: $cashTotal, cardTotal: $cardTotal, walletTotal: $walletTotal, itemsSold: $itemsSold, openedAt: $openedAt, closedAt: $closedAt, userId: $userId, userName: $userName)';
}