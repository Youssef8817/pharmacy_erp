import 'package:json_annotation/json_annotation.dart';

part 'purchase.g.dart';

@JsonSerializable()
class PurchaseItem {
  final int drugId;
  final String drugNameAr;
  final String drugNameEn;
  final int qtyOrdered;
  final int qtyReceived;
  final double unitCost;
  final double lineTotal;

  const PurchaseItem({
    required this.drugId,
    required this.drugNameAr,
    required this.drugNameEn,
    required this.qtyOrdered,
    required this.qtyReceived,
    required this.unitCost,
    required this.lineTotal,
  });

  factory PurchaseItem.fromJson(Map<String, dynamic> json) => _$PurchaseItemFromJson(json);
  Map<String, dynamic> toJson() => _$PurchaseItemToJson(this);

  PurchaseItem copyWith({
    int? drugId,
    String? drugNameAr,
    String? drugNameEn,
    int? qtyOrdered,
    int? qtyReceived,
    double? unitCost,
    double? lineTotal,
  }) {
    return PurchaseItem(
      drugId: drugId ?? this.drugId,
      drugNameAr: drugNameAr ?? this.drugNameAr,
      drugNameEn: drugNameEn ?? this.drugNameEn,
      qtyOrdered: qtyOrdered ?? this.qtyOrdered,
      qtyReceived: qtyReceived ?? this.qtyReceived,
      unitCost: unitCost ?? this.unitCost,
      lineTotal: lineTotal ?? this.lineTotal,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PurchaseItem &&
          runtimeType == other.runtimeType &&
          drugId == other.drugId &&
          drugNameAr == other.drugNameAr &&
          drugNameEn == other.drugNameEn &&
          qtyOrdered == other.qtyOrdered &&
          qtyReceived == other.qtyReceived &&
          unitCost == other.unitCost &&
          lineTotal == other.lineTotal;

  @override
  int get hashCode => Object.hash(drugId, drugNameAr, drugNameEn, qtyOrdered, qtyReceived, unitCost, lineTotal);

  @override
  String toString() => 'PurchaseItem(drugId: $drugId, drugNameAr: $drugNameAr, drugNameEn: $drugNameEn, qtyOrdered: $qtyOrdered, qtyReceived: $qtyReceived, unitCost: $unitCost, lineTotal: $lineTotal)';
}

@JsonSerializable()
class Purchase {
  final int id;
  final int pharmacyId;
  final int supplierId;
  final String? supplierName;
  final List<PurchaseItem> items;
  final double subtotal;
  final double tax;
  final double total;
  final String status;
  final String expectedDate;
  final String? receivedAt;
  final String createdAt;
  final String updatedAt;

  const Purchase({
    required this.id,
    required this.pharmacyId,
    required this.supplierId,
    this.supplierName,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.status,
    required this.expectedDate,
    this.receivedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Purchase.fromJson(Map<String, dynamic> json) => _$PurchaseFromJson(json);
  Map<String, dynamic> toJson() => _$PurchaseToJson(this);

  Purchase copyWith({
    int? id,
    int? pharmacyId,
    int? supplierId,
    String? supplierName,
    List<PurchaseItem>? items,
    double? subtotal,
    double? tax,
    double? total,
    String? status,
    String? expectedDate,
    String? receivedAt,
    String? createdAt,
    String? updatedAt,
  }) {
    return Purchase(
      id: id ?? this.id,
      pharmacyId: pharmacyId ?? this.pharmacyId,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      status: status ?? this.status,
      expectedDate: expectedDate ?? this.expectedDate,
      receivedAt: receivedAt ?? this.receivedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Purchase &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          pharmacyId == other.pharmacyId &&
          supplierId == other.supplierId &&
          supplierName == other.supplierName &&
          items == other.items &&
          subtotal == other.subtotal &&
          tax == other.tax &&
          total == other.total &&
          status == other.status &&
          expectedDate == other.expectedDate &&
          receivedAt == other.receivedAt &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(id, pharmacyId, supplierId, supplierName, items, subtotal, tax, total, status, expectedDate, receivedAt, createdAt, updatedAt);

  @override
  String toString() => 'Purchase(id: $id, pharmacyId: $pharmacyId, supplierId: $supplierId, supplierName: $supplierName, items: $items, subtotal: $subtotal, tax: $tax, total: $total, status: $status, expectedDate: $expectedDate, receivedAt: $receivedAt, createdAt: $createdAt, updatedAt: $updatedAt)';
}

@JsonSerializable()
class CreatePurchaseRequest {
  final int supplierId;
  final List<CreatePurchaseItemRequest> items;
  final String expectedDate;

  const CreatePurchaseRequest({
    required this.supplierId,
    required this.items,
    required this.expectedDate,
  });

  factory CreatePurchaseRequest.fromJson(Map<String, dynamic> json) => _$CreatePurchaseRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CreatePurchaseRequestToJson(this);

  CreatePurchaseRequest copyWith({
    int? supplierId,
    List<CreatePurchaseItemRequest>? items,
    String? expectedDate,
  }) {
    return CreatePurchaseRequest(
      supplierId: supplierId ?? this.supplierId,
      items: items ?? this.items,
      expectedDate: expectedDate ?? this.expectedDate,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreatePurchaseRequest &&
          runtimeType == other.runtimeType &&
          supplierId == other.supplierId &&
          items == other.items &&
          expectedDate == other.expectedDate;

  @override
  int get hashCode => Object.hash(supplierId, items, expectedDate);

  @override
  String toString() => 'CreatePurchaseRequest(supplierId: $supplierId, items: $items, expectedDate: $expectedDate)';
}

@JsonSerializable()
class CreatePurchaseItemRequest {
  final int drugId;
  final int qty;
  final double unitCost;

  const CreatePurchaseItemRequest({
    required this.drugId,
    required this.qty,
    required this.unitCost,
  });

  factory CreatePurchaseItemRequest.fromJson(Map<String, dynamic> json) => _$CreatePurchaseItemRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CreatePurchaseItemRequestToJson(this);

  CreatePurchaseItemRequest copyWith({
    int? drugId,
    int? qty,
    double? unitCost,
  }) {
    return CreatePurchaseItemRequest(
      drugId: drugId ?? this.drugId,
      qty: qty ?? this.qty,
      unitCost: unitCost ?? this.unitCost,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreatePurchaseItemRequest &&
          runtimeType == other.runtimeType &&
          drugId == other.drugId &&
          qty == other.qty &&
          unitCost == other.unitCost;

  @override
  int get hashCode => Object.hash(drugId, qty, unitCost);

  @override
  String toString() => 'CreatePurchaseItemRequest(drugId: $drugId, qty: $qty, unitCost: $unitCost)';
}

@JsonSerializable()
class ReceivePurchaseRequest {
  final List<ReceivePurchaseItemRequest> items;

  const ReceivePurchaseRequest({
    required this.items,
  });

  factory ReceivePurchaseRequest.fromJson(Map<String, dynamic> json) => _$ReceivePurchaseRequestFromJson(json);
  Map<String, dynamic> toJson() => _$ReceivePurchaseRequestToJson(this);

  ReceivePurchaseRequest copyWith({
    List<ReceivePurchaseItemRequest>? items,
  }) {
    return ReceivePurchaseRequest(
      items: items ?? this.items,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceivePurchaseRequest &&
          runtimeType == other.runtimeType &&
          items == other.items;

  @override
  int get hashCode => Object.hash(items);

  @override
  String toString() => 'ReceivePurchaseRequest(items: $items)';
}

@JsonSerializable()
class ReceivePurchaseItemRequest {
  final int drugId;
  final int qtyReceived;
  final String expiryDate;

  const ReceivePurchaseItemRequest({
    required this.drugId,
    required this.qtyReceived,
    required this.expiryDate,
  });

  factory ReceivePurchaseItemRequest.fromJson(Map<String, dynamic> json) => _$ReceivePurchaseItemRequestFromJson(json);
  Map<String, dynamic> toJson() => _$ReceivePurchaseItemRequestToJson(this);

  ReceivePurchaseItemRequest copyWith({
    int? drugId,
    int? qtyReceived,
    String? expiryDate,
  }) {
    return ReceivePurchaseItemRequest(
      drugId: drugId ?? this.drugId,
      qtyReceived: qtyReceived ?? this.qtyReceived,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceivePurchaseItemRequest &&
          runtimeType == other.runtimeType &&
          drugId == other.drugId &&
          qtyReceived == other.qtyReceived &&
          expiryDate == other.expiryDate;

  @override
  int get hashCode => Object.hash(drugId, qtyReceived, expiryDate);

  @override
  String toString() => 'ReceivePurchaseItemRequest(drugId: $drugId, qtyReceived: $qtyReceived, expiryDate: $expiryDate)';
}

@JsonSerializable()
class PaginatedPurchaseResponse {
  final List<Purchase> items;
  final String? nextCursor;
  final bool hasMore;

  const PaginatedPurchaseResponse({
    required this.items,
    this.nextCursor,
    required this.hasMore,
  });

  factory PaginatedPurchaseResponse.fromJson(Map<String, dynamic> json) => _$PaginatedPurchaseResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PaginatedPurchaseResponseToJson(this);

  PaginatedPurchaseResponse copyWith({
    List<Purchase>? items,
    String? nextCursor,
    bool? hasMore,
  }) {
    return PaginatedPurchaseResponse(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginatedPurchaseResponse &&
          runtimeType == other.runtimeType &&
          items == other.items &&
          nextCursor == other.nextCursor &&
          hasMore == other.hasMore;

  @override
  int get hashCode => Object.hash(items, nextCursor, hasMore);

  @override
  String toString() => 'PaginatedPurchaseResponse(items: $items, nextCursor: $nextCursor, hasMore: $hasMore)';
}