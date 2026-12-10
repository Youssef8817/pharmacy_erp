import 'package:json_annotation/json_annotation.dart';

part 'sale.g.dart';

@JsonSerializable()
class SaleItem {
  final int drugId;
  final String drugNameAr;
  final String drugNameEn;
  final int qty;
  final double unitPrice;
  final double discount;
  final double lineTotal;
  final int batchId;
  final String batchExpiry;

  const SaleItem({
    required this.drugId,
    required this.drugNameAr,
    required this.drugNameEn,
    required this.qty,
    required this.unitPrice,
    required this.discount,
    required this.lineTotal,
    required this.batchId,
    required this.batchExpiry,
  });

  factory SaleItem.fromJson(Map<String, dynamic> json) => _$SaleItemFromJson(json);
  Map<String, dynamic> toJson() => _$SaleItemToJson(this);

  SaleItem copyWith({
    int? drugId,
    String? drugNameAr,
    String? drugNameEn,
    int? qty,
    double? unitPrice,
    double? discount,
    double? lineTotal,
    int? batchId,
    String? batchExpiry,
  }) {
    return SaleItem(
      drugId: drugId ?? this.drugId,
      drugNameAr: drugNameAr ?? this.drugNameAr,
      drugNameEn: drugNameEn ?? this.drugNameEn,
      qty: qty ?? this.qty,
      unitPrice: unitPrice ?? this.unitPrice,
      discount: discount ?? this.discount,
      lineTotal: lineTotal ?? this.lineTotal,
      batchId: batchId ?? this.batchId,
      batchExpiry: batchExpiry ?? this.batchExpiry,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaleItem &&
          runtimeType == other.runtimeType &&
          drugId == other.drugId &&
          drugNameAr == other.drugNameAr &&
          drugNameEn == other.drugNameEn &&
          qty == other.qty &&
          unitPrice == other.unitPrice &&
          discount == other.discount &&
          lineTotal == other.lineTotal &&
          batchId == other.batchId &&
          batchExpiry == other.batchExpiry;

  @override
  int get hashCode => Object.hash(drugId, drugNameAr, drugNameEn, qty, unitPrice, discount, lineTotal, batchId, batchExpiry);

  @override
  String toString() => 'SaleItem(drugId: $drugId, drugNameAr: $drugNameAr, drugNameEn: $drugNameEn, qty: $qty, unitPrice: $unitPrice, discount: $discount, lineTotal: $lineTotal, batchId: $batchId, batchExpiry: $batchExpiry)';
}

@JsonSerializable()
class Sale {
  final int id;
  final int pharmacyId;
  final int userId;
  final List<SaleItem> items;
  final double subtotal;
  final double discount;
  final double tax;
  final double total;
  final String paymentMethod;
  final double amountPaid;
  final double changeAmount;
  final String createdAt;
  final String updatedAt;

  const Sale({
    required this.id,
    required this.pharmacyId,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,
    required this.paymentMethod,
    required this.amountPaid,
    required this.changeAmount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Sale.fromJson(Map<String, dynamic> json) => _$SaleFromJson(json);
  Map<String, dynamic> toJson() => _$SaleToJson(this);

  Sale copyWith({
    int? id,
    int? pharmacyId,
    int? userId,
    List<SaleItem>? items,
    double? subtotal,
    double? discount,
    double? tax,
    double? total,
    String? paymentMethod,
    double? amountPaid,
    double? changeAmount,
    String? createdAt,
    String? updatedAt,
  }) {
    return Sale(
      id: id ?? this.id,
      pharmacyId: pharmacyId ?? this.pharmacyId,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      amountPaid: amountPaid ?? this.amountPaid,
      changeAmount: changeAmount ?? this.changeAmount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Sale &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          pharmacyId == other.pharmacyId &&
          userId == other.userId &&
          items == other.items &&
          subtotal == other.subtotal &&
          discount == other.discount &&
          tax == other.tax &&
          total == other.total &&
          paymentMethod == other.paymentMethod &&
          amountPaid == other.amountPaid &&
          changeAmount == other.changeAmount &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(id, pharmacyId, userId, items, subtotal, discount, tax, total, paymentMethod, amountPaid, changeAmount, createdAt, updatedAt);

  @override
  String toString() => 'Sale(id: $id, pharmacyId: $pharmacyId, userId: $userId, items: $items, subtotal: $subtotal, discount: $discount, tax: $tax, total: $total, paymentMethod: $paymentMethod, amountPaid: $amountPaid, changeAmount: $changeAmount, createdAt: $createdAt, updatedAt: $updatedAt)';
}

@JsonSerializable()
class CreateSaleRequest {
  final List<CreateSaleItemRequest> items;
  final double discount;
  final String paymentMethod;
  final double amountPaid;

  const CreateSaleRequest({
    required this.items,
    required this.discount,
    required this.paymentMethod,
    required this.amountPaid,
  });

  factory CreateSaleRequest.fromJson(Map<String, dynamic> json) => _$CreateSaleRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CreateSaleRequestToJson(this);

  CreateSaleRequest copyWith({
    List<CreateSaleItemRequest>? items,
    double? discount,
    String? paymentMethod,
    double? amountPaid,
  }) {
    return CreateSaleRequest(
      items: items ?? this.items,
      discount: discount ?? this.discount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      amountPaid: amountPaid ?? this.amountPaid,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateSaleRequest &&
          runtimeType == other.runtimeType &&
          items == other.items &&
          discount == other.discount &&
          paymentMethod == other.paymentMethod &&
          amountPaid == other.amountPaid;

  @override
  int get hashCode => Object.hash(items, discount, paymentMethod, amountPaid);

  @override
  String toString() => 'CreateSaleRequest(items: $items, discount: $discount, paymentMethod: $paymentMethod, amountPaid: $amountPaid)';
}

@JsonSerializable()
class CreateSaleItemRequest {
  final int drugId;
  final int qty;
  final double discount;

  const CreateSaleItemRequest({
    required this.drugId,
    required this.qty,
    required this.discount,
  });

  factory CreateSaleItemRequest.fromJson(Map<String, dynamic> json) => _$CreateSaleItemRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CreateSaleItemRequestToJson(this);

  CreateSaleItemRequest copyWith({
    int? drugId,
    int? qty,
    double? discount,
  }) {
    return CreateSaleItemRequest(
      drugId: drugId ?? this.drugId,
      qty: qty ?? this.qty,
      discount: discount ?? this.discount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateSaleItemRequest &&
          runtimeType == other.runtimeType &&
          drugId == other.drugId &&
          qty == other.qty &&
          discount == other.discount;

  @override
  int get hashCode => Object.hash(drugId, qty, discount);

  @override
  String toString() => 'CreateSaleItemRequest(drugId: $drugId, qty: $qty, discount: $discount)';
}

@JsonSerializable()
class PaginatedSaleResponse {
  final List<Sale> items;
  final String? nextCursor;
  final bool hasMore;

  const PaginatedSaleResponse({
    required this.items,
    this.nextCursor,
    required this.hasMore,
  });

  factory PaginatedSaleResponse.fromJson(Map<String, dynamic> json) => _$PaginatedSaleResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PaginatedSaleResponseToJson(this);

  PaginatedSaleResponse copyWith({
    List<Sale>? items,
    String? nextCursor,
    bool? hasMore,
  }) {
    return PaginatedSaleResponse(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginatedSaleResponse &&
          runtimeType == other.runtimeType &&
          items == other.items &&
          nextCursor == other.nextCursor &&
          hasMore == other.hasMore;

  @override
  int get hashCode => Object.hash(items, nextCursor, hasMore);

  @override
  String toString() => 'PaginatedSaleResponse(items: $items, nextCursor: $nextCursor, hasMore: $hasMore)';
}