import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/token_storage.dart';
import 'package:front/features/catalog/data/models/availability.dart';
import 'package:front/features/catalog/data/models/drug.dart';
import 'package:front/features/catalog/data/models/pharmacy.dart';
import 'package:front/features/catalog/data/repositories/availability_repository.dart';
import 'package:front/features/catalog/data/repositories/drug_repository.dart';
import 'package:front/features/catalog/data/repositories/pharmacy_repository.dart';
import 'package:front/features/inventory/data/models/stock_adjustment.dart';
import 'package:front/features/inventory/data/repositories/stock_adjustment_repository.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/pos/data/repositories/sale_repository.dart';
import 'package:front/features/sync/data/models/sync_state.dart';
import 'package:front/features/sync/data/models/sync_state_hive.dart';
import 'package:front/features/sync/data/offline_queue_service.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Cursor-based delta sync for the public catalog feeds plus offline
/// queue flushing.
///
/// Lifecycle: [start] begins a 60-second periodic timer with an immediate
/// first run; [syncNow] can be invoked on reconnect (the app subscribes
/// to connectivity changes); [stop] cancels the timer and interrupts any
/// in-flight sync so no requests are made without an authenticated session.
///
/// A sync cycle bails out early when there is no access token (logged out
/// or session expired), so DeltaSync never issues authenticated requests
/// after the user has returned to the login screen.
class DeltaSync {
  final AvailabilityRepository _availabilityRepo;
  final DrugRepository _drugRepo;
  final PharmacyRepository _pharmacyRepo;
  final SaleRepository _saleRepo;
  final StockAdjustmentRepository _stockAdjustmentRepo;
  final Connectivity _connectivity;
  final OfflineQueueService _offlineQueue;
  final TokenStorage _tokenStorage;

  Box<SyncStateHive>? _box;
  Timer? _timer;
  bool _running = false;
  /// Set by [stop] and observed by an in-flight [syncNow] so it aborts
  /// mid-cycle instead of issuing requests after logout / expiry.
  bool _stopRequested = false;
  bool _disposed = false;

  DeltaSync({
    required AvailabilityRepository availabilityRepository,
    required DrugRepository drugRepository,
    required PharmacyRepository pharmacyRepository,
    required SaleRepository saleRepository,
    required StockAdjustmentRepository stockAdjustmentRepository,
    required this._connectivity,
    required this._offlineQueue,
    required this._tokenStorage,
  }) : _availabilityRepo = availabilityRepository,
       _drugRepo = drugRepository,
       _pharmacyRepo = pharmacyRepository,
       _saleRepo = saleRepository,
       _stockAdjustmentRepo = stockAdjustmentRepository;

  static const String _boxName = 'sync_state';
  static const String _stateKey = 'state';
  static const Duration _pollInterval = Duration(seconds: 60);
  static const Duration _fullSyncInterval = Duration(hours: 24);

  /// Opens the state box and clears any stale persisted `isSyncing`.
  /// `Hive.initFlutter()` and adapter registration happen once,
  /// centrally, in the service locator.
  Future<void> initialize() async {
    final box = await _openBox();
    final stored = box.get(_stateKey);
    if (stored != null && stored.isSyncing) {
      await _save(stored.toSyncState().copyWith(isSyncing: false));
    }
  }

  Future<Box<SyncStateHive>> _openBox() async {
    if (_box != null && _box!.isOpen) return _box!;
    _box = await Hive.openBox<SyncStateHive>(_boxName);
    return _box!;
  }

  Future<SyncState> getState() async {
    final box = await _openBox();
    return box.get(_stateKey)?.toSyncState() ?? SyncState();
  }

  Future<void> _save(SyncState state) async {
    final box = await _openBox();
    await box.put(_stateKey, SyncStateHive.fromSyncState(state));
  }

  bool get isRunning => _running;

  void start() {
    if (_timer != null || _disposed) return;
    _stopRequested = false;
    unawaited(syncNow());
    _timer = Timer.periodic(_pollInterval, (_) {
      unawaited(syncNow());
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _stopRequested = true;
  }

  Future<void> syncNow() async {
    if (_running || _disposed || _stopRequested) return;
    final token = await _tokenStorage.readAccessToken();
    if (token == null) return;
    final connectivity = await _connectivity.checkConnectivity();
    if (connectivity.contains(ConnectivityResult.none)) return;

    _running = true;
    try {
      var state = await getState();
      if (_stopRequested) return;
      await _processOfflineQueue();
      if (_stopRequested) return;
      state = await _syncAvailability(state);
      if (_stopRequested) return;
      state = await _syncDrugsIfNeeded(state);
      if (_stopRequested) return;
      state = await _syncPharmaciesIfNeeded(state);
      if (_stopRequested) return;
      state = state.copyWith(lastSyncTime: DateTime.now(), isSyncing: false);
      await _save(state);
    } on AuthException catch (e) {
      stop();
      debugPrint('DeltaSync session expired: $e');
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        stop();
        debugPrint('DeltaSync session expired: $e');
      } else {
        debugPrint('DeltaSync error: $e');
      }
    } on NetworkException catch (e) {
      debugPrint('DeltaSync connectivity error: $e');
    } catch (error) {
      debugPrint('DeltaSync error: $error');
    } finally {
      _running = false;
      // Do NOT reset _stopRequested here if we're stopping due to auth expiry.
      // It will be cleared by the next start() call.
    }
  }

  Future<void> _processOfflineQueue() async {
    await _offlineQueue.processQueue((type, payload) async {
      switch (type) {
        case 'sale':
          await _saleRepo.create(CreateSaleRequest.fromJson(asMap(payload)));
        case 'stock_adjustment':
          await _stockAdjustmentRepo.create(
            CreateStockAdjustmentRequest.fromJson(asMap(payload)),
          );
        default:
          // Unknown types must not be silently dropped: throwing here
          // parks the item through the retry/dead-letter policy.
          throw StateError('Unknown offline queue type: $type');
      }
    });
  }

  String _encodeCache(Map<int, Map<String, dynamic>> cache) =>
      jsonEncode(cache.map((k, v) => MapEntry(k.toString(), v)));

  Future<SyncState> _syncAvailability(SyncState state) async {
    var cursor = state.availabilityCursor;
    var cache = state.decodeAvailabilityCache();
    var current = state;
    var hasMore = true;
    while (hasMore && !_disposed && !_stopRequested) {
      final response = await _availabilityRepo.changes(cursor: cursor);
      for (final item in response.items) {
        cache[item.drugId] = item.toJson();
      }
      cursor = response.nextCursor;
      hasMore = response.hasMore;
      current = current.copyWith(
        availabilityCacheJson: _encodeCache(cache),
        availabilityCursor: cursor,
      );
      await _save(current);
    }
    return current;
  }

  bool _isFullSyncDue(DateTime? lastFull) =>
      lastFull == null ||
      DateTime.now().difference(lastFull) >= _fullSyncInterval;

  Future<SyncState> _syncDrugsIfNeeded(SyncState state) async {
    if (!_isFullSyncDue(state.lastFullDrugsSync)) return state;
    String? cursor;
    // A full sync restarts from the beginning with a fresh cache so
    // removals and edits converge; incremental saves keep progress.
    var cache = <int, Map<String, dynamic>>{};
    var current = state.copyWith(drugsCursor: null, drugsCacheJson: null);
    var hasMore = true;
    while (hasMore && !_disposed && !_stopRequested) {
      final response = await _drugRepo.list(cursor: cursor);
      for (final item in response.items) {
        if (item.deleted) {
          cache.remove(item.id);
        } else {
          cache[item.id] = item.toJson();
        }
      }
      cursor = response.nextCursor;
      hasMore = response.hasMore;
      current = current.copyWith(
        drugsCacheJson: _encodeCache(cache),
        drugsCursor: cursor,
      );
      await _save(current);
    }
    if (_disposed || _stopRequested) return current;
    current = current.copyWith(
      lastFullDrugsSync: DateTime.now(),
      drugsCursor: null,
    );
    await _save(current);
    return current;
  }

  Future<SyncState> _syncPharmaciesIfNeeded(SyncState state) async {
    if (!_isFullSyncDue(state.lastFullPharmaciesSync)) return state;
    String? cursor;
    var cache = <int, Map<String, dynamic>>{};
    var current = state.copyWith(
      pharmaciesCursor: null,
      pharmaciesCacheJson: null,
    );
    var hasMore = true;
    while (hasMore && !_disposed && !_stopRequested) {
      final response = await _pharmacyRepo.list(cursor: cursor);
      for (final item in response.items) {
        cache[item.id] = item.toJson();
      }
      cursor = response.nextCursor;
      hasMore = response.hasMore;
      current = current.copyWith(
        pharmaciesCacheJson: _encodeCache(cache),
        pharmaciesCursor: cursor,
      );
      await _save(current);
    }
    if (_disposed || _stopRequested) return current;
    current = current.copyWith(
      lastFullPharmaciesSync: DateTime.now(),
      pharmaciesCursor: null,
    );
    await _save(current);
    return current;
  }

  List<AvailabilityState> getCachedAvailability() {
    final box = _box;
    if (box == null || !box.isOpen) return const [];
    final state = box.get(_stateKey)?.toSyncState() ?? SyncState();
    return state
        .decodeAvailabilityCache()
        .values
        .map(AvailabilityState.fromJson)
        .toList(growable: false);
  }

  List<Drug> getCachedDrugs() {
    final box = _box;
    if (box == null || !box.isOpen) return const [];
    final state = box.get(_stateKey)?.toSyncState() ?? SyncState();
    return state
        .decodeDrugsCache()
        .values
        .map(Drug.fromJson)
        .toList(growable: false);
  }

  List<Pharmacy> getCachedPharmacies() {
    final box = _box;
    if (box == null || !box.isOpen) return const [];
    final state = box.get(_stateKey)?.toSyncState() ?? SyncState();
    return state
        .decodePharmaciesCache()
        .values
        .map(Pharmacy.fromJson)
        .toList(growable: false);
  }

  void dispose() {
    _disposed = true;
    stop();
  }

  /// Test seam: current persisted state without opening semantics.
  Future<SyncState> debugState() => getState();
}
