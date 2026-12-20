import 'package:collection/collection.dart';
import 'package:front/core/json_helpers.dart';

/// Sale line as returned with `items` eager-loaded by the backend.
/// Drug display names are not part of the wire shape; the POS keeps its
/// own cart snapshot for the receipt.
class SaleItem {
  final int? id;
  final int drugId;
  final int? stockBatchId;
  final int qty;
  final double unitPrice;
  final double unitCost;
  final int returnedQty;
  final String? drugNameAr;
  final String? drugNameEn;

  const SaleItem({
    this.id,
    required this.drugId,
    this.stockBatchId,
    required this.qty,
    required this.unitPrice,
    this.unitCost = 0,
    this.returnedQty = 0,
    this.drugNameAr,
    this.drugNameEn,
  });

  double get lineTotal => unitPrice * qty;

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    return SaleItem(
      id: asInt(json['id']),
      drugId: asIntOr(json['drug_id'], 0),
      stockBatchId: asInt(json['stock_batch_id']),
      qty: asIntOr(json['qty'], 0),
      unitPrice: asDoubleOr(json['unit_price'], 0),
      unitCost: asDoubleOr(json['unit_cost'], 0),
      returnedQty: asIntOr(json['returned_qty'], 0),
      drugNameAr: _drugName(json, 'name_ar'),
      drugNameEn: _drugName(json, 'name_en'),
    );
  }

  static String? _drugName(Map<String, dynamic> json, String field) {
    final drug = json['drug'];
    if (drug is! Map) return null;
    return asString(drug[field]);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'drug_id': drugId,
    'stock_batch_id': stockBatchId,
    'qty': qty,
    'unit_price': unitPrice,
    'unit_cost': unitCost,
    'returned_qty': returnedQty,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaleItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          drugId == other.drugId &&
          stockBatchId == other.stockBatchId &&
          qty == other.qty &&
          unitPrice == other.unitPrice &&
          drugNameAr == other.drugNameAr &&
          drugNameEn == other.drugNameEn;

  @override
  int get hashCode =>
      Object.hash(id, drugId, stockBatchId, qty, unitPrice, drugNameAr, drugNameEn);
}

/// Backend sale record. The server is authoritative for money: it picks
/// FEFO batches, prices from `drugs.price`, computes COGS and the
/// cash/card split, and links the sale to the cashier's open shift.
class Sale {
  final int id;
  final int? pharmacyId;
  final int? userId;
  final int? shiftId;
  final double total;
  final double discount;
  final double subtotal;
  final double taxAmount;
  final double cogs;
  final String paymentMethod;
  final double cashAmount;
  final double cardAmount;
  final String status;
  final List<SaleItem> items;
  final String? createdAt;
  final String? updatedAt;
  final String? cashierName;
  final int? itemsCount;

  const Sale({
    required this.id,
    this.pharmacyId,
    this.userId,
    this.shiftId,
    required this.total,
    required this.discount,
    this.subtotal = 0,
    this.taxAmount = 0,
    this.cogs = 0,
    this.paymentMethod = 'cash',
    this.cashAmount = 0,
    this.cardAmount = 0,
    this.status = 'completed',
    this.items = const [],
    this.createdAt,
    this.updatedAt,
    this.cashierName,
    this.itemsCount,
  });

  double get grossProfit => total - cogs;

  factory Sale.fromJson(Map<String, dynamic> json) {
    final total = asDoubleOr(json['total'], 0);
    final discount = asDoubleOr(json['discount'], 0);
    return Sale(
      id: asIntOr(json['id'], 0),
      pharmacyId: asInt(json['pharmacy_id']),
      userId: asInt(json['user_id']),
      shiftId: asInt(json['shift_id']),
      total: total,
      discount: discount,
      // Legacy payloads omit subtotal; derive it from the money fields.
      subtotal: asDouble(json['subtotal']) ?? (total + discount),
      taxAmount: asDoubleOr(json['tax_amount'], 0),
      cogs: asDoubleOr(json['cogs'], 0),
      paymentMethod: asStringOr(json['payment_method'], 'cash'),
      cashAmount: asDoubleOr(json['cash_amount'], 0),
      cardAmount: asDoubleOr(json['card_amount'], 0),
      status: asStringOr(json['status'], 'completed'),
      items: asList(json['items'], SaleItem.fromJson),
      createdAt: asString(json['created_at']),
      updatedAt: asString(json['updated_at']),
      cashierName: asString(json['cashier_name']),
      itemsCount: asInt(json['items_count']) ?? asList(json['items'], SaleItem.fromJson).length,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'pharmacy_id': pharmacyId,
    'user_id': userId,
    'shift_id': shiftId,
    'total': total,
    'discount': discount,
    'subtotal': subtotal,
    'tax_amount': taxAmount,
    'cogs': cogs,
    'payment_method': paymentMethod,
    'cash_amount': cashAmount,
    'card_amount': cardAmount,
    'status': status,
    'items': items.map((e) => e.toJson()).toList(),
    'created_at': createdAt,
    'updated_at': updatedAt,
    'cashier_name': cashierName,
    'items_count': itemsCount,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Sale &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          pharmacyId == other.pharmacyId &&
          userId == other.userId &&
          total == other.total &&
          discount == other.discount &&
          taxAmount == other.taxAmount &&
          const ListEquality<SaleItem>().equals(items, other.items) &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          cashierName == other.cashierName &&
          itemsCount == other.itemsCount;

  @override
  int get hashCode => Object.hash(
    id,
    pharmacyId,
    userId,
    total,
    discount,
    taxAmount,
    Object.hashAll(items),
    createdAt,
    updatedAt,
    cashierName,
    itemsCount,
  );

  @override
  String toString() => 'Sale(id: $id, total: $total, discount: $discount)';
}

/// Paginated envelope returned by `GET /v1/sales`.
class SalePage {
  final List<Sale> items;
  final int currentPage;
  final int? lastPage;
  final int? total;

  const SalePage({
    required this.items,
    required this.currentPage,
    this.lastPage,
    this.total,
  });

  factory SalePage.fromJson(Map<String, dynamic> json) {
    return SalePage(
      items: asList(json['data'], Sale.fromJson),
      currentPage: asIntOr(json['current_page'], 1),
      lastPage: asInt(json['last_page']),
      total: asInt(json['total']),
    );
  }
}

class CreateSaleItemRequest {
  final int drugId;
  final int qty;

  const CreateSaleItemRequest({required this.drugId, required this.qty});

  factory CreateSaleItemRequest.fromJson(Map<String, dynamic> json) {
    return CreateSaleItemRequest(
      drugId: asIntOr(json['drug_id'], 0),
      qty: asIntOr(json['qty'], 0),
    );
  }

  Map<String, dynamic> toJson() => {'drug_id': drugId, 'qty': qty};
}

/// Backend `StoreSaleRequest` contract:
/// `{items: [{drug_id, qty}], discount, payment_method, cash_amount,
/// card_amount, shift_id}`. Branch, pricing, FEFO, COGS and the final
/// split are server-side; there is no credit sale in MVP.
class CreateSaleRequest {
  final List<CreateSaleItemRequest> items;
  final double discount;
  final String? clientRequestId;
  final String paymentMethod;
  final double? cashAmount;
  final double? cardAmount;
  final int? shiftId;

  const CreateSaleRequest({
    required this.items,
    this.discount = 0,
    this.clientRequestId,
    this.paymentMethod = 'cash',
    this.cashAmount,
    this.cardAmount,
    this.shiftId,
  });

  factory CreateSaleRequest.fromJson(Map<String, dynamic> json) {
    return CreateSaleRequest(
      items: asList(json['items'], CreateSaleItemRequest.fromJson),
      discount: asDoubleOr(json['discount'], 0),
      clientRequestId: asString(json['client_request_id']),
      paymentMethod: asStringOr(json['payment_method'], 'cash'),
      cashAmount: asDouble(json['cash_amount']),
      cardAmount: asDouble(json['card_amount']),
      shiftId: asInt(json['shift_id']),
    );
  }

  CreateSaleRequest copyWith({
    List<CreateSaleItemRequest>? items,
    double? discount,
    String? clientRequestId,
    String? paymentMethod,
    double? cashAmount,
    double? cardAmount,
    int? shiftId,
  }) {
    return CreateSaleRequest(
      items: items ?? this.items,
      discount: discount ?? this.discount,
      clientRequestId: clientRequestId ?? this.clientRequestId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      cashAmount: cashAmount ?? this.cashAmount,
      cardAmount: cardAmount ?? this.cardAmount,
      shiftId: shiftId ?? this.shiftId,
    );
  }

  Map<String, dynamic> toJson() => {
    'items': items.map((e) => e.toJson()).toList(),
    'discount': discount,
    'payment_method': paymentMethod,
    if (cashAmount != null) 'cash_amount': cashAmount,
    if (cardAmount != null) 'card_amount': cardAmount,
    if (shiftId != null) 'shift_id': shiftId,
    if (clientRequestId != null) 'client_request_id': clientRequestId,
  };
}
