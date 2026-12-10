import 'package:hive_flutter/hive_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:convert';
import 'package:front/features/sync/data/models/sync_state.dart';
import 'package:front/features/sync/data/models/sync_state_hive.dart';
import 'package:front/features/catalog/data/repositories/availability_repository.dart';
import 'package:front/features/catalog/data/repositories/drug_repository.dart';
import 'package:front/features/catalog/data/repositories/pharmacy_repository.dart';
import 'package:front/features/catalog/data/models/availability.dart';
import 'package:front/features/catalog/data/models/drug.dart';
import 'package:front/features/catalog/data/models/pharmacy.dart';
import 'package:front/features/sync/data/offline_queue_service.dart';

class DeltaSync {
  final AvailabilityRepository _availabilityRepo;
  final DrugRepository _drugRepo;
  final PharmacyRepository _pharmacyRepo;
  final Connectivity _connectivity;
  final OfflineQueueService _offlineQueue;
  
  Box<SyncStateHive>? _box;

  DeltaSync(
    this._availabilityRepo,
    this._drugRepo,
    this._pharmacyRepo,
    this._connectivity,
    this._offlineQueue,
  );

  static const String _boxName = 'sync_state';
  static const int _pollIntervalSeconds = 60;

  Future<void> initialize() async {
    await Hive.initFlutter();
    Hive.registerAdapter(SyncStateHiveAdapter());
    _box = await Hive.openBox<SyncStateHive>(_boxName);
  }

  Future<SyncState> getState() async {
    final box = _box ?? await Hive.openBox<SyncStateHive>(_boxName);
    final hiveState = box.get('state') ?? SyncStateHive();
    return hiveState.toSyncState();
  }

  Future<void> saveState(SyncState state) async {
    final box = _box ?? await Hive.openBox<SyncStateHive>(_boxName);
    await box.put('state', SyncStateHive.fromSyncState(state));
  }

  Future<void> runOnce() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      return; // No internet, skip sync
    }

    var state = await getState();
    if (state.isSyncing) return;

    state = state.copyWith(isSyncing: true);
    await saveState(state);

    try {
      // Process offline queue first
      await _offlineQueue.processQueue((type, payload) async {
        // This will be implemented by the caller with specific processors
      });

      // Sync availability changes (delta)
      await _syncAvailability(state);

      // Sync drugs (full snapshot periodically)
      await _syncDrugs(state);

      // Sync pharmacies (full snapshot periodically)
      await _syncPharmacies(state);

      state = state.copyWith(
        lastSyncTime: DateTime.now(),
        isSyncing: false,
      );
    } catch (e) {
      state = state.copyWith(isSyncing: false);
      rethrow;
    } finally {
      await saveState(state);
    }
  }

  Future<void> _syncAvailability(SyncState state) async {
    var cursor = state.availabilityCursor;
    var hasMore = true;
    var cache = state.decodeAvailabilityCache();

    while (hasMore) {
      final response = await _availabilityRepo.changes(cursor: cursor);
      
      for (final item in response.items) {
        cache[item.drugId] = item.toJson();
      }

      state = state.copyWith(
        availabilityCacheJson: jsonEncode(cache.map((k, v) => MapEntry(k.toString(), v))),
        availabilityCursor: response.nextCursor,
      );
      await saveState(state);

      cursor = response.nextCursor;
      hasMore = response.hasMore;
    }
  }

  Future<void> _syncDrugs(SyncState state) async {
    if (state.drugsCursor != null && state.decodeDrugsCache().isNotEmpty) return;

    var cursor = state.drugsCursor;
    var hasMore = true;
    var cache = state.decodeDrugsCache();

    while (hasMore) {
      final response = await _drugRepo.list(cursor: cursor);
      
      for (final item in response.items) {
        cache[item.id] = item.toJson();
      }

      state = state.copyWith(
        drugsCacheJson: jsonEncode(cache.map((k, v) => MapEntry(k.toString(), v))),
        drugsCursor: response.nextCursor,
      );
      await saveState(state);

      cursor = response.nextCursor;
      hasMore = response.hasMore;
    }
  }

  Future<void> _syncPharmacies(SyncState state) async {
    if (state.pharmaciesCursor != null && state.decodePharmaciesCache().isNotEmpty) return;

    var cursor = state.pharmaciesCursor;
    var hasMore = true;
    var cache = state.decodePharmaciesCache();

    while (hasMore) {
      final response = await _pharmacyRepo.list(cursor: cursor);
      
      for (final item in response.items) {
        cache[item.id] = item.toJson();
      }

      state = state.copyWith(
        pharmaciesCacheJson: jsonEncode(cache.map((k, v) => MapEntry(k.toString(), v))),
        pharmaciesCursor: response.nextCursor,
      );
      await saveState(state);

      cursor = response.nextCursor;
      hasMore = response.hasMore;
    }
  }

  // Get cached data for offline use
  List<AvailabilityState> getCachedAvailability() {
    final box = _box;
    if (box == null) return [];
    final state = box.get('state')?.toSyncState() ?? SyncState();
    return state.decodeAvailabilityCache().values
        .map((e) => AvailabilityState.fromJson(e))
        .toList();
  }

  List<Drug> getCachedDrugs() {
    final box = _box;
    if (box == null) return [];
    final state = box.get('state')?.toSyncState() ?? SyncState();
    return state.decodeDrugsCache().values
        .map((e) => Drug.fromJson(e))
        .toList();
  }

  List<Pharmacy> getCachedPharmacies() {
    final box = _box;
    if (box == null) return [];
    final state = box.get('state')?.toSyncState() ?? SyncState();
    return state.decodePharmaciesCache().values
        .map((e) => Pharmacy.fromJson(e))
        .toList();
  }

  // Periodic sync
  Stream<void> periodicSync() async* {
    while (true) {
      await Future.delayed(Duration(seconds: _pollIntervalSeconds));
      try {
        await runOnce();
      } catch (e) {
        // Log error but continue polling
        print('DeltaSync error: $e');
      }
      yield null;
    }
  }
}