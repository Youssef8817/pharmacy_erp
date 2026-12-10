// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drug.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Drug _$DrugFromJson(Map<String, dynamic> json) => Drug(
  id: (json['id'] as num).toInt(),
  nameAr: json['nameAr'] as String,
  nameEn: json['nameEn'] as String,
  activeIngredient: json['activeIngredient'] as String?,
  form: json['form'] as String?,
  strength: json['strength'] as String?,
  barcodes:
      (json['barcodes'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  deleted: json['deleted'] as bool? ?? false,
  updatedAt: json['updatedAt'] as String,
);

Map<String, dynamic> _$DrugToJson(Drug instance) => <String, dynamic>{
  'id': instance.id,
  'nameAr': instance.nameAr,
  'nameEn': instance.nameEn,
  'activeIngredient': instance.activeIngredient,
  'form': instance.form,
  'strength': instance.strength,
  'barcodes': instance.barcodes,
  'deleted': instance.deleted,
  'updatedAt': instance.updatedAt,
};

PaginatedDrugResponse _$PaginatedDrugResponseFromJson(
  Map<String, dynamic> json,
) => PaginatedDrugResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => Drug.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['nextCursor'] as String?,
  hasMore: json['hasMore'] as bool,
);

Map<String, dynamic> _$PaginatedDrugResponseToJson(
  PaginatedDrugResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'nextCursor': instance.nextCursor,
  'hasMore': instance.hasMore,
};
