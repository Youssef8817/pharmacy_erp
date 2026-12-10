import 'package:json_annotation/json_annotation.dart';

part 'branch.g.dart';

@JsonSerializable()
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

  factory Branch.fromJson(Map<String, dynamic> json) => _$BranchFromJson(json);
  Map<String, dynamic> toJson() => _$BranchToJson(this);

  Branch copyWith({
    int? id,
    int? pharmacyId,
    String? name,
    String? address,
    double? lat,
    double? lng,
    String? phone,
    bool? is24h,
    Map<String, dynamic>? workingHours,
    bool? isPublished,
    String? lastSyncedAt,
    String? createdAt,
    String? updatedAt,
  }) {
    return Branch(
      id: id ?? this.id,
      pharmacyId: pharmacyId ?? this.pharmacyId,
      name: name ?? this.name,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      phone: phone ?? this.phone,
      is24h: is24h ?? this.is24h,
      workingHours: workingHours ?? this.workingHours,
      isPublished: isPublished ?? this.isPublished,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
          workingHours == other.workingHours &&
          isPublished == other.isPublished &&
          lastSyncedAt == other.lastSyncedAt &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(id, pharmacyId, name, address, lat, lng, phone, is24h, workingHours, isPublished, lastSyncedAt, createdAt, updatedAt);

  @override
  String toString() => 'Branch(id: $id, pharmacyId: $pharmacyId, name: $name, address: $address, lat: $lat, lng: $lng, phone: $phone, is24h: $is24h, workingHours: $workingHours, isPublished: $isPublished, lastSyncedAt: $lastSyncedAt, createdAt: $createdAt, updatedAt: $updatedAt)';
}

@JsonSerializable()
class PaginatedBranchResponse {
  final List<Branch> items;
  final String? nextCursor;
  final bool hasMore;

  const PaginatedBranchResponse({
    required this.items,
    this.nextCursor,
    this.hasMore = false,
  });

  factory PaginatedBranchResponse.fromJson(Map<String, dynamic> json) => _$PaginatedBranchResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PaginatedBranchResponseToJson(this);

  PaginatedBranchResponse copyWith({
    List<Branch>? items,
    String? nextCursor,
    bool? hasMore,
  }) {
    return PaginatedBranchResponse(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginatedBranchResponse &&
          runtimeType == other.runtimeType &&
          items == other.items &&
          nextCursor == other.nextCursor &&
          hasMore == other.hasMore;

  @override
  int get hashCode => Object.hash(items, nextCursor, hasMore);

  @override
  String toString() => 'PaginatedBranchResponse(items: $items, nextCursor: $nextCursor, hasMore: $hasMore)';
}

@JsonSerializable()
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
    this.pendingChanges = 0,
    this.isSynced = true,
  });

  factory SyncStatus.fromJson(Map<String, dynamic> json) => _$SyncStatusFromJson(json);
  Map<String, dynamic> toJson() => _$SyncStatusToJson(this);

  SyncStatus copyWith({
    int? branchId,
    String? branchName,
    String? lastSyncedAt,
    int? pendingChanges,
    bool? isSynced,
  }) {
    return SyncStatus(
      branchId: branchId ?? this.branchId,
      branchName: branchName ?? this.branchName,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      pendingChanges: pendingChanges ?? this.pendingChanges,
      isSynced: isSynced ?? this.isSynced,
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
  int get hashCode => Object.hash(branchId, branchName, lastSyncedAt, pendingChanges, isSynced);

  @override
  String toString() => 'SyncStatus(branchId: $branchId, branchName: $branchName, lastSyncedAt: $lastSyncedAt, pendingChanges: $pendingChanges, isSynced: $isSynced)';
}