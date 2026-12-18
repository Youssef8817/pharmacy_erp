import 'package:collection/collection.dart';
import 'package:front/core/json_helpers.dart';

/// Supplier as returned by the backend API.
class Supplier {
  final int id;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final String? taxId;
  final String? contactPerson;
  final double? openingBalance;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;

  const Supplier({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.taxId,
    this.contactPerson,
    this.openingBalance,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: asIntOr(json['id'], 0),
      name: asStringOr(json['name'], ''),
      phone: asString(json['phone']),
      email: asString(json['email']),
      address: asString(json['address']),
      taxId: asString(json['tax_id']),
      contactPerson: asString(json['contact_person']),
      openingBalance: asDouble(json['opening_balance']),
      notes: asString(json['notes']),
      createdAt: asString(json['created_at']),
      updatedAt: asString(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'address': address,
    'tax_id': taxId,
    'contact_person': contactPerson,
    'opening_balance': openingBalance,
    'notes': notes,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  Supplier copyWith({
    int? id,
    String? name,
    String? phone,
    String? email,
    String? address,
    String? taxId,
    String? contactPerson,
    double? openingBalance,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return Supplier(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      taxId: taxId ?? this.taxId,
      contactPerson: contactPerson ?? this.contactPerson,
      openingBalance: openingBalance ?? this.openingBalance,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Supplier &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          phone == other.phone &&
          email == other.email &&
          address == other.address &&
          taxId == other.taxId &&
          contactPerson == other.contactPerson &&
          openingBalance == other.openingBalance &&
          notes == other.notes &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    phone,
    email,
    address,
    taxId,
    contactPerson,
    openingBalance,
    notes,
    createdAt,
    updatedAt,
  );

  @override
  String toString() => 'Supplier(id: $id, name: $name)';
}

/// Cursor envelope of `GET /v1/suppliers`
/// (`{items, next_cursor, has_more}`).
class PaginatedSupplierResponse {
  final List<Supplier> items;
  final String? nextCursor;
  final bool hasMore;

  const PaginatedSupplierResponse({
    required this.items,
    this.nextCursor,
    required this.hasMore,
  });

  factory PaginatedSupplierResponse.fromJson(Map<String, dynamic> json) {
    return PaginatedSupplierResponse(
      items: asList(json['items'], Supplier.fromJson),
      nextCursor: asString(json['next_cursor']),
      hasMore: asBool(json['has_more']),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginatedSupplierResponse &&
          runtimeType == other.runtimeType &&
          const ListEquality<Supplier>().equals(items, other.items) &&
          nextCursor == other.nextCursor &&
          hasMore == other.hasMore;

  @override
  int get hashCode => Object.hash(Object.hashAll(items), nextCursor, hasMore);
}