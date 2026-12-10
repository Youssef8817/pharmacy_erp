// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Branch _$BranchFromJson(Map<String, dynamic> json) => Branch(
  id: (json['id'] as num).toInt(),
  pharmacyId: (json['pharmacyId'] as num).toInt(),
  name: json['name'] as String,
  address: json['address'] as String?,
  lat: (json['lat'] as num?)?.toDouble(),
  lng: (json['lng'] as num?)?.toDouble(),
  phone: json['phone'] as String?,
  is24h: json['is24h'] as bool? ?? false,
  workingHours: json['workingHours'] as Map<String, dynamic>?,
  isPublished: json['isPublished'] as bool? ?? false,
  lastSyncedAt: json['lastSyncedAt'] as String?,
  createdAt: json['createdAt'] as String?,
  updatedAt: json['updatedAt'] as String?,
);

Map<String, dynamic> _$BranchToJson(Branch instance) => <String, dynamic>{
  'id': instance.id,
  'pharmacyId': instance.pharmacyId,
  'name': instance.name,
  'address': instance.address,
  'lat': instance.lat,
  'lng': instance.lng,
  'phone': instance.phone,
  'is24h': instance.is24h,
  'workingHours': instance.workingHours,
  'isPublished': instance.isPublished,
  'lastSyncedAt': instance.lastSyncedAt,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
};

PaginatedBranchResponse _$PaginatedBranchResponseFromJson(
  Map<String, dynamic> json,
) => PaginatedBranchResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => Branch.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['nextCursor'] as String?,
  hasMore: json['hasMore'] as bool? ?? false,
);

Map<String, dynamic> _$PaginatedBranchResponseToJson(
  PaginatedBranchResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'nextCursor': instance.nextCursor,
  'hasMore': instance.hasMore,
};

SyncStatus _$SyncStatusFromJson(Map<String, dynamic> json) => SyncStatus(
  branchId: (json['branchId'] as num).toInt(),
  branchName: json['branchName'] as String,
  lastSyncedAt: json['lastSyncedAt'] as String?,
  pendingChanges: (json['pendingChanges'] as num?)?.toInt() ?? 0,
  isSynced: json['isSynced'] as bool? ?? true,
);

Map<String, dynamic> _$SyncStatusToJson(SyncStatus instance) =>
    <String, dynamic>{
      'branchId': instance.branchId,
      'branchName': instance.branchName,
      'lastSyncedAt': instance.lastSyncedAt,
      'pendingChanges': instance.pendingChanges,
      'isSynced': instance.isSynced,
    };
