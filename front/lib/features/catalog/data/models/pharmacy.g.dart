// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pharmacy.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Pharmacy _$PharmacyFromJson(Map<String, dynamic> json) => Pharmacy(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  address: json['address'] as String,
  lat: (json['lat'] as num).toDouble(),
  lng: (json['lng'] as num).toDouble(),
  phone: json['phone'] as String?,
  is24h: json['is24h'] as bool,
  workingHours: (json['workingHours'] as Map<String, dynamic>).map(
    (k, e) =>
        MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
  ),
  isPublished: json['isPublished'] as bool,
  lastActivityAt: json['lastActivityAt'] as String?,
);

Map<String, dynamic> _$PharmacyToJson(Pharmacy instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'address': instance.address,
  'lat': instance.lat,
  'lng': instance.lng,
  'phone': instance.phone,
  'is24h': instance.is24h,
  'workingHours': instance.workingHours,
  'isPublished': instance.isPublished,
  'lastActivityAt': instance.lastActivityAt,
};

PharmacyWorkingHours _$PharmacyWorkingHoursFromJson(
  Map<String, dynamic> json,
) => PharmacyWorkingHours(
  sat: (json['sat'] as List<dynamic>).map((e) => e as String).toList(),
  sun: (json['sun'] as List<dynamic>).map((e) => e as String).toList(),
  mon: (json['mon'] as List<dynamic>).map((e) => e as String).toList(),
  tue: (json['tue'] as List<dynamic>).map((e) => e as String).toList(),
  wed: (json['wed'] as List<dynamic>).map((e) => e as String).toList(),
  thu: (json['thu'] as List<dynamic>).map((e) => e as String).toList(),
  fri: (json['fri'] as List<dynamic>).map((e) => e as String).toList(),
);

Map<String, dynamic> _$PharmacyWorkingHoursToJson(
  PharmacyWorkingHours instance,
) => <String, dynamic>{
  'sat': instance.sat,
  'sun': instance.sun,
  'mon': instance.mon,
  'tue': instance.tue,
  'wed': instance.wed,
  'thu': instance.thu,
  'fri': instance.fri,
};

PaginatedPharmacyResponse _$PaginatedPharmacyResponseFromJson(
  Map<String, dynamic> json,
) => PaginatedPharmacyResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => Pharmacy.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['nextCursor'] as String?,
  hasMore: json['hasMore'] as bool,
);

Map<String, dynamic> _$PaginatedPharmacyResponseToJson(
  PaginatedPharmacyResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'nextCursor': instance.nextCursor,
  'hasMore': instance.hasMore,
};
