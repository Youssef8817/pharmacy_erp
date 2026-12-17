import 'package:collection/collection.dart';
import 'package:front/core/json_helpers.dart';

class PurchaseItem {
  final int? id;
  final int drugId;
  final int qty;
  final double unitCost;

  const PurchaseItem({
    this.id,
    required this.drugId,
    required this.qty,
    required this.unitCost,
  });

  double get lineTotal => unitCost * qty;

  factory PurchaseItem.fromJson(Map<String, dynamic> json) {
    return PurchaseItem(
      id: asInt(json['id']),
      drugId: asIntOr(json['drug_id'], 0),
      qty: asIntOr(json['qty'], 0),
      unitCost: asDoubleOr(json['unit_cost'], 0),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'drug_id': drugId,
    'qty': qty,
    'unit_cost': unitCost,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PurchaseItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          drugId == other.drugId &&
          qty == other.qty &&
          unitCost == other.unitCost;

  @override
  int get hashCode => Object.hash(id, drugId, qty, unitCost);
}

/// Purchase invoice returned by `POST /v1/purchases` (the backend exposes
/// creation only — there is no list/receive workflow to model).
class Purchase {
  final int id;
  final int? pharmacyId;
  final int? branchId;
  final int? supplierId;
  final double total;
  final String? receivedAt;
  final List<PurchaseItem> items;
  final String? createdAt;
  final String? updatedAt;

  const Purchase({
    required this.id,
    this.pharmacyId,
    this.branchId,
    this.supplierId,
    required this.total,
    this.receivedAt,
    this.items = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory Purchase.fromJson(Map<String, dynamic> json) {
    return Purchase(
      id: asIntOr(json['id'], 0),
      pharmacyId: asInt(json['pharmacy_id']),
      branchId: asInt(json['branch_id']),
      supplierId: asInt(json['supplier_id']),
      total: asDoubleOr(json['total'], 0),
      receivedAt: asString(json['received_at']),
      items: asList(json['items'], PurchaseItem.fromJson),
      createdAt: asString(json['created_at']),
      updatedAt: asString(json['updated_at']),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Purchase &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          pharmacyId == other.pharmacyId &&
          branchId == other.branchId &&
          supplierId == other.supplierId &&
          total == other.total &&
          receivedAt == other.receivedAt &&
          const ListEquality<PurchaseItem>().equals(items, other.items) &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    pharmacyId,
    branchId,
    supplierId,
    total,
    receivedAt,
    Object.hashAll(items),
    createdAt,
    updatedAt,
  );

  @override
  String toString() => 'Purchase(id: $id, total: $total)';
}

class CreatePurchaseItemRequest {
  final int drugId;
  final int qty;
  final double? unitCost;
  final String? batchNo;
  final String expiryDate;

  const CreatePurchaseItemRequest({
    required this.drugId,
    required this.qty,
    this.unitCost,
    this.batchNo,
    required this.expiryDate,
  });

  Map<String, dynamic> toJson() => {
    'drug_id': drugId,
    'qty': qty,
    if (unitCost != null) 'unit_cost': unitCost,
    if (batchNo != null) 'batch_no': batchNo,
    'expiry_date': expiryDate,
  };
}

/// Backend `StorePurchaseRequest`: `{supplier_id?, items:[...]}`.
class CreatePurchaseRequest {
  final int? supplierId;
  final List<CreatePurchaseItemRequest> items;

  const CreatePurchaseRequest({this.supplierId, required this.items});

  Map<String, dynamic> toJson() => {
    if (supplierId != null) 'supplier_id': supplierId,
    'items': items.map((e) => e.toJson()).toList(),
  };
}
