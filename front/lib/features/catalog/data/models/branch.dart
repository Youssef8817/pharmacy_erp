import 'package:collection/collection.dart';
import 'package:front/core/json_helpers.dart';

/// Pharmacy branch (`pharmacy_branches`): staff CRUD under `/v1/branches`.
class Branch {
  final int id;
  final int pharmacyId;
  final String name;
  final String? address;
  final double? lat;
  final double? lng;
  final String? phone;
  final bool is24h;
  final Map<String, dynamic>? workingHours;
  final bool isPublished;
  final String? lastSyncedAt;
  final String? createdAt;
  final String? updatedAt;

  const Branch({
    required this.id,
    required this.pharmacyId,
    required this.name,
    this.address,
    this.lat,
    this.lng,
    this.phone,
    this.is24h = false,
    this.workingHours,
    this.isPublished = false,
    this.lastSyncedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory Branch.fromJson(Map<String, dynamic> json) {
    final hours = json['working_hours'];
    return Branch(
      id: asIntOr(json['id'], 0),
      pharmacyId: asIntOr(json['pharmacy_id'], 0),
      name: asStringOr(json['name'], ''),
      address: asString(json['address']),
      lat: asDouble(json['lat']),
      lng: asDouble(json['lng']),
      phone: asString(json['phone']),
      is24h: asBool(json['is_24h']),
      workingHours: hours is Map
          ? hours.map((k, v) => MapEntry(k.toString(), v))
          : null,
      isPublished: asBool(json['is_published']),
      lastSyncedAt: asString(json['last_synced_at']),
      createdAt: asString(json['created_at']),
      updatedAt: asString(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'address': address,
    'lat': lat,
    'lng': lng,
    'phone': phone,
    'is_24h': is24h,
    'working_hours': workingHours,
    'is_published': isPublished,
  };

  Branch copyWith({
    String? name,
    String? address,
    double? lat,
    double? lng,
    String? phone,
    bool? is24h,
    Map<String, dynamic>? workingHours,
    bool? isPublished,
    String? lastSyncedAt,
  }) {
    return Branch(
      id: id,
      pharmacyId: pharmacyId,
      name: name ?? this.name,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      phone: phone ?? this.phone,
      is24h: is24h ?? this.is24h,
      workingHours: workingHours ?? this.workingHours,
      isPublished: isPublished ?? this.isPublished,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Branch &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          pharmacyId == other.pharmacyId &&
          name == other.name &&
          address == other.address &&
          lat == other.lat &&
          lng == other.lng &&
          phone == other.phone &&
          is24h == other.is24h &&
          const DeepCollectionEquality().equals(
            workingHours,
            other.workingHours,
          ) &&
          isPublished == other.isPublished &&
          lastSyncedAt == other.lastSyncedAt &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    pharmacyId,
    name,
    address,
    lat,
    lng,
    phone,
    is24h,
    workingHours?.length ?? 0,
    isPublished,
    lastSyncedAt,
    createdAt,
    updatedAt,
  );

  @override
  String toString() => 'Branch(id: $id, name: $name)';
}

/// Sync status of a branch (`GET /v1/branches/{id}/sync-status`).
class SyncStatus {
  final int branchId;
  final String branchName;
  final String? lastSyncedAt;
  final int pendingChanges;
  final bool isSynced;

  const SyncStatus({
    required this.branchId,
    required this.branchName,
    this.lastSyncedAt,
    required this.pendingChanges,
    required this.isSynced,
  });

  factory SyncStatus.fromJson(Map<String, dynamic> json) {
    return SyncStatus(
      branchId: asIntOr(json['branch_id'], 0),
      branchName: asStringOr(json['branch_name'], ''),
      lastSyncedAt: asString(json['last_synced_at']),
      pendingChanges: asIntOr(json['pending_changes'], 0),
      isSynced: asBool(json['is_synced']),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncStatus &&
          runtimeType == other.runtimeType &&
          branchId == other.branchId &&
          branchName == other.branchName &&
          lastSyncedAt == other.lastSyncedAt &&
          pendingChanges == other.pendingChanges &&
          isSynced == other.isSynced;

  @override
  int get hashCode =>
      Object.hash(branchId, branchName, lastSyncedAt, pendingChanges, isSynced);
}
