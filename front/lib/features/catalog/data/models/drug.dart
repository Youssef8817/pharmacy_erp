import 'package:json_annotation/json_annotation.dart';

part 'drug.g.dart';

@JsonSerializable()
class Drug {
  final int id;
  final String nameAr;
  final String nameEn;
  final String? activeIngredient;
  final String? form;
  final String? strength;
  final List<String> barcodes;
  final bool deleted;
  final String updatedAt;

  const Drug({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    this.activeIngredient,
    this.form,
    this.strength,
    this.barcodes = const [],
    this.deleted = false,
    required this.updatedAt,
  });

  factory Drug.fromJson(Map<String, dynamic> json) => _$DrugFromJson(json);
  Map<String, dynamic> toJson() => _$DrugToJson(this);

  Drug copyWith({
    int? id,
    String? nameAr,
    String? nameEn,
    String? activeIngredient,
    String? form,
    String? strength,
    List<String>? barcodes,
    bool? deleted,
    String? updatedAt,
  }) {
    return Drug(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      activeIngredient: activeIngredient ?? this.activeIngredient,
      form: form ?? this.form,
      strength: strength ?? this.strength,
      barcodes: barcodes ?? this.barcodes,
      deleted: deleted ?? this.deleted,
      updatedAt: updatedAt ?? this.updatedAt,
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
          barcodes == other.barcodes &&
          deleted == other.deleted &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(id, nameAr, nameEn, activeIngredient, form, strength, barcodes, deleted, updatedAt);

  @override
  String toString() => 'Drug(id: $id, nameAr: $nameAr, nameEn: $nameEn, activeIngredient: $activeIngredient, form: $form, strength: $strength, barcodes: $barcodes, deleted: $deleted, updatedAt: $updatedAt)';
}

@JsonSerializable()
class PaginatedDrugResponse {
  final List<Drug> items;
  final String? nextCursor;
  final bool hasMore;

  const PaginatedDrugResponse({
    required this.items,
    this.nextCursor,
    required this.hasMore,
  });

  factory PaginatedDrugResponse.fromJson(Map<String, dynamic> json) => _$PaginatedDrugResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PaginatedDrugResponseToJson(this);

  PaginatedDrugResponse copyWith({
    List<Drug>? items,
    String? nextCursor,
    bool? hasMore,
  }) {
    return PaginatedDrugResponse(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginatedDrugResponse &&
          runtimeType == other.runtimeType &&
          items == other.items &&
          nextCursor == other.nextCursor &&
          hasMore == other.hasMore;

  @override
  int get hashCode => Object.hash(items, nextCursor, hasMore);

  @override
  String toString() => 'PaginatedDrugResponse(items: $items, nextCursor: $nextCursor, hasMore: $hasMore)';
}