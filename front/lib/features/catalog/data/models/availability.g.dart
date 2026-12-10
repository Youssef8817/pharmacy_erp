// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'availability.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AvailabilityState _$AvailabilityStateFromJson(Map<String, dynamic> json) =>
    AvailabilityState(
      pharmacyId: (json['pharmacyId'] as num).toInt(),
      drugId: (json['drugId'] as num).toInt(),
      status: json['status'] as String,
      price: (json['price'] as num).toDouble(),
      updatedAt: json['updatedAt'] as String,
    );

Map<String, dynamic> _$AvailabilityStateToJson(AvailabilityState instance) =>
    <String, dynamic>{
      'pharmacyId': instance.pharmacyId,
      'drugId': instance.drugId,
      'status': instance.status,
      'price': instance.price,
      'updatedAt': instance.updatedAt,
    };

PaginatedAvailabilityResponse _$PaginatedAvailabilityResponseFromJson(
  Map<String, dynamic> json,
) => PaginatedAvailabilityResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => AvailabilityState.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['nextCursor'] as String?,
  hasMore: json['hasMore'] as bool,
);

Map<String, dynamic> _$PaginatedAvailabilityResponseToJson(
  PaginatedAvailabilityResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'nextCursor': instance.nextCursor,
  'hasMore': instance.hasMore,
};
