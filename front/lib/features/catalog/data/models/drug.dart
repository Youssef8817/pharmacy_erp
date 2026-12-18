import 'package:collection/collection.dart';
import 'package:front/core/json_helpers.dart';

/// Drug catalog entry. `price` is the selling price in major units,
/// parsed tolerantly from Laravel's `decimal:2` string serialization.
class Drug {
  final int id;
  final String nameAr;
  final String? nameEn;
  final String? activeIngredient;
  final String? form;
  final String? strength;
  final double price;
  final List<String> barcodes;
  final bool deleted;
  final String? updatedAt;
  final int? availableQty;
  final String? company;

  const Drug({
    required this.id,
    required this.nameAr,
    this.nameEn,
    this.activeIngredient,
    this.form,
    this.strength,
    this.price = 0,
    this.barcodes = const [],
    this.deleted = false,
    this.updatedAt,
    this.availableQty,
    this.company,
  });

  /// Selling price in minor units (piasters/cents) for cart arithmetic.
  int get priceCents => (price * 100).round();

  factory Drug.fromJson(Map<String, dynamic> json) {
    return Drug(
      id: asIntOr(json['id'], 0),
      nameAr: asStringOr(json['name_ar'], ''),
      nameEn: asString(json['name_en']),
      activeIngredient: asString(json['active_ingredient']),
      form: asString(json['form']),
      strength: asString(json['strength']),
      price: asDoubleOr(json['price'], 0),
      barcodes: asStringList(json['barcodes']),
      deleted: asBool(json['deleted']),
      updatedAt: asString(json['updated_at']),
      availableQty: asInt(json['available_qty']),
      company: asString(json['company']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name_ar': nameAr,
    'name_en': nameEn,
    'active_ingredient': activeIngredient,
    'form': form,
    'strength': strength,
    'price': price,
    'barcodes': barcodes,
    'deleted': deleted,
    'updated_at': updatedAt,
    'available_qty': availableQty,
    'company': company,
  };

  Drug copyWith({
    String? nameAr,
    String? nameEn,
    String? activeIngredient,
    String? form,
    String? strength,
    double? price,
    List<String>? barcodes,
    bool? deleted,
    String? updatedAt,
    int? availableQty,
    String? company,
  }) {
    return Drug(
      id: id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      activeIngredient: activeIngredient ?? this.activeIngredient,
      form: form ?? this.form,
      strength: strength ?? this.strength,
      price: price ?? this.price,
      barcodes: barcodes ?? this.barcodes,
      deleted: deleted ?? this.deleted,
      updatedAt: updatedAt ?? this.updatedAt,
      availableQty: availableQty ?? this.availableQty,
      company: company ?? this.company,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Drug &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nameAr == other.nameAr &&
          nameEn == other.nameEn &&
          activeIngredient == other.activeIngredient &&
          form == other.form &&
          strength == other.strength &&
          price == other.price &&
          const ListEquality<String>().equals(barcodes, other.barcodes) &&
          deleted == other.deleted &&
          updatedAt == other.updatedAt &&
          availableQty == other.availableQty &&
          company == other.company;

  @override
  int get hashCode => Object.hash(
    id,
    nameAr,
    nameEn,
    activeIngredient,
    form,
    strength,
    price,
    Object.hashAll(barcodes),
    deleted,
    updatedAt,
    availableQty,
    company,
  );

  @override
  String toString() => 'Drug(id: $id, nameAr: $nameAr, price: $price)';
}

/// Cursor envelope of `GET /public/v1/drugs`
/// (`{items, next_cursor, has_more}`).
class PaginatedDrugResponse {
  final List<Drug> items;
  final String? nextCursor;
  final bool hasMore;

  const PaginatedDrugResponse({
    required this.items,
    this.nextCursor,
    required this.hasMore,
  });

  factory PaginatedDrugResponse.fromJson(Map<String, dynamic> json) {
    return PaginatedDrugResponse(
      items: asList(json['items'], Drug.fromJson),
      nextCursor: asString(json['next_cursor']),
      hasMore: asBool(json['has_more']),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginatedDrugResponse &&
          runtimeType == other.runtimeType &&
          const ListEquality<Drug>().equals(items, other.items) &&
          nextCursor == other.nextCursor &&
          hasMore == other.hasMore;

  @override
  int get hashCode => Object.hash(Object.hashAll(items), nextCursor, hasMore);
}
