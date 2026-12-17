import 'dart:convert';

/// Delta-sync cursors + cached catalog snapshots. Caches are JSON maps
/// keyed by entity id (drugId for availability rows). Decoding is
/// per-entry tolerant: one corrupt entry is skipped, never wiping the
/// whole cache.
class SyncState {
  final String? availabilityCursor;
  final String? drugsCursor;
  final String? pharmaciesCursor;
  final String? availabilityCacheJson;
  final String? drugsCacheJson;
  final String? pharmaciesCacheJson;
  final DateTime lastSyncTime;
  final DateTime? lastFullDrugsSync;
  final DateTime? lastFullPharmaciesSync;

  /// Legacy persisted flag kept for schema compatibility. The running
  /// guard is in-memory ([DeltaSync._running]); this field is reset on
  /// initialize and must never wedge sync after a crash.
  final bool isSyncing;

  SyncState({
    this.availabilityCursor,
    this.drugsCursor,
    this.pharmaciesCursor,
    this.availabilityCacheJson,
    this.drugsCacheJson,
    this.pharmaciesCacheJson,
    DateTime? lastSyncTime,
    this.lastFullDrugsSync,
    this.lastFullPharmaciesSync,
    this.isSyncing = false,
  }) : lastSyncTime = lastSyncTime ?? DateTime.fromMillisecondsSinceEpoch(0);

  static const Object _unset = Object();

  SyncState copyWith({
    Object? availabilityCursor = _unset,
    Object? drugsCursor = _unset,
    Object? pharmaciesCursor = _unset,
    Object? availabilityCacheJson = _unset,
    Object? drugsCacheJson = _unset,
    Object? pharmaciesCacheJson = _unset,
    DateTime? lastSyncTime,
    Object? lastFullDrugsSync = _unset,
    Object? lastFullPharmaciesSync = _unset,
    bool? isSyncing,
  }) {
    return SyncState(
      availabilityCursor: identical(availabilityCursor, _unset)
          ? this.availabilityCursor
          : availabilityCursor as String?,
      drugsCursor: identical(drugsCursor, _unset)
          ? this.drugsCursor
          : drugsCursor as String?,
      pharmaciesCursor: identical(pharmaciesCursor, _unset)
          ? this.pharmaciesCursor
          : pharmaciesCursor as String?,
      availabilityCacheJson: identical(availabilityCacheJson, _unset)
          ? this.availabilityCacheJson
          : availabilityCacheJson as String?,
      drugsCacheJson: identical(drugsCacheJson, _unset)
          ? this.drugsCacheJson
          : drugsCacheJson as String?,
      pharmaciesCacheJson: identical(pharmaciesCacheJson, _unset)
          ? this.pharmaciesCacheJson
          : pharmaciesCacheJson as String?,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      lastFullDrugsSync: identical(lastFullDrugsSync, _unset)
          ? this.lastFullDrugsSync
          : lastFullDrugsSync as DateTime?,
      lastFullPharmaciesSync: identical(lastFullPharmaciesSync, _unset)
          ? this.lastFullPharmaciesSync
          : lastFullPharmaciesSync as DateTime?,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }

  Map<int, Map<String, dynamic>> _decodeCache(String? json) {
    if (json == null || json.isEmpty) return {};
    final dynamic decoded;
    try {
      decoded = jsonDecode(json);
    } catch (_) {
      return {};
    }
    if (decoded is! Map) return {};
    final result = <int, Map<String, dynamic>>{};
    decoded.forEach((key, value) {
      final id = int.tryParse(key.toString());
      if (id == null || value is! Map) return;
      result[id] = value.map((k, v) => MapEntry(k.toString(), v));
    });
    return result;
  }

  Map<int, Map<String, dynamic>> decodeAvailabilityCache() =>
      _decodeCache(availabilityCacheJson);

  Map<int, Map<String, dynamic>> decodeDrugsCache() =>
      _decodeCache(drugsCacheJson);

  Map<int, Map<String, dynamic>> decodePharmaciesCache() =>
      _decodeCache(pharmaciesCacheJson);
}
