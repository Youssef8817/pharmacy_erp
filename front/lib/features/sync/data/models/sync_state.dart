import 'dart:convert';

class SyncState {
  final String? availabilityCursor;
  final String? drugsCursor;
  final String? pharmaciesCursor;
  final String? availabilityCacheJson;
  final String? drugsCacheJson;
  final String? pharmaciesCacheJson;
  final DateTime lastSyncTime;
  final bool isSyncing;

  SyncState({
    this.availabilityCursor,
    this.drugsCursor,
    this.pharmaciesCursor,
    this.availabilityCacheJson,
    this.drugsCacheJson,
    this.pharmaciesCacheJson,
    DateTime? lastSyncTime,
    this.isSyncing = false,
  }) : lastSyncTime = lastSyncTime ?? DateTime.fromMillisecondsSinceEpoch(0);

  SyncState copyWith({
    String? availabilityCursor,
    String? drugsCursor,
    String? pharmaciesCursor,
    String? availabilityCacheJson,
    String? drugsCacheJson,
    String? pharmaciesCacheJson,
    DateTime? lastSyncTime,
    bool? isSyncing,
  }) {
    return SyncState(
      availabilityCursor: availabilityCursor ?? this.availabilityCursor,
      drugsCursor: drugsCursor ?? this.drugsCursor,
      pharmaciesCursor: pharmaciesCursor ?? this.pharmaciesCursor,
      availabilityCacheJson: availabilityCacheJson ?? this.availabilityCacheJson,
      drugsCacheJson: drugsCacheJson ?? this.drugsCacheJson,
      pharmaciesCacheJson: pharmaciesCacheJson ?? this.pharmaciesCacheJson,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'availabilityCursor': availabilityCursor,
      'drugsCursor': drugsCursor,
      'pharmaciesCursor': pharmaciesCursor,
      'availabilityCacheJson': availabilityCacheJson,
      'drugsCacheJson': drugsCacheJson,
      'pharmaciesCacheJson': pharmaciesCacheJson,
      'lastSyncTime': lastSyncTime.toIso8601String(),
      'isSyncing': isSyncing,
    };
  }

  factory SyncState.fromJson(Map<String, dynamic> json) {
    return SyncState(
      availabilityCursor: json['availabilityCursor'] as String?,
      drugsCursor: json['drugsCursor'] as String?,
      pharmaciesCursor: json['pharmaciesCursor'] as String?,
      availabilityCacheJson: json['availabilityCacheJson'] as String?,
      drugsCacheJson: json['drugsCacheJson'] as String?,
      pharmaciesCacheJson: json['pharmaciesCacheJson'] as String?,
      lastSyncTime: json['lastSyncTime'] != null 
          ? DateTime.parse(json['lastSyncTime'] as String)
          : DateTime.fromMillisecondsSinceEpoch(0),
      isSyncing: json['isSyncing'] as bool? ?? false,
    );
  }

  Map<int, Map<String, dynamic>> decodeAvailabilityCache() {
    if (availabilityCacheJson == null || availabilityCacheJson!.isEmpty) return {};
    try {
      final decoded = jsonDecode(availabilityCacheJson!) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(int.parse(k), Map<String, dynamic>.from(v as Map)));
    } catch (_) {
      return {};
    }
  }

  Map<int, Map<String, dynamic>> decodeDrugsCache() {
    if (drugsCacheJson == null || drugsCacheJson!.isEmpty) return {};
    try {
      final decoded = jsonDecode(drugsCacheJson!) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(int.parse(k), Map<String, dynamic>.from(v as Map)));
    } catch (_) {
      return {};
    }
  }

  Map<int, Map<String, dynamic>> decodePharmaciesCache() {
    if (pharmaciesCacheJson == null || pharmaciesCacheJson!.isEmpty) return {};
    try {
      final decoded = jsonDecode(pharmaciesCacheJson!) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(int.parse(k), Map<String, dynamic>.from(v as Map)));
    } catch (_) {
      return {};
    }
  }
}