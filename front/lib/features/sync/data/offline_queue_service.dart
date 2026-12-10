import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';
import 'models/offline_queue.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class OfflineQueueService {
  static const String _boxName = 'offline_queue';
  static const int _maxRetries = 3;
  static const Duration _retryDelay = Duration(minutes: 5);

  Box<OfflineQueue>? _box;
  final Connectivity _connectivity;

  OfflineQueueService(this._connectivity);

  Future<void> initialize() async {
    await Hive.initFlutter();
    Hive.registerAdapter(OfflineQueueItemAdapter());
    Hive.registerAdapter(OfflineQueueAdapter());
    _box = await Hive.openBox<OfflineQueue>(_boxName);
  }

  Future<void> enqueue(String type, Map<String, dynamic> payload) async {
    final box = _box ?? await Hive.openBox<OfflineQueue>(_boxName);
    
    final item = OfflineQueueItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      payloadJson: jsonEncode(payload),
      createdAt: DateTime.now(),
    );

    final queue = box.get('queue') ?? OfflineQueue();
    final updatedQueue = queue.copyWith(items: [...queue.items, item]);
    await box.put('queue', updatedQueue);
  }

  Future<List<OfflineQueueItem>> getQueue() async {
    final box = _box ?? await Hive.openBox<OfflineQueue>(_boxName);
    return box.get('queue')?.items ?? [];
  }

  Future<void> processQueue(
    Future<void> Function(String type, Map<String, dynamic> payload) processor,
  ) async {
    final box = _box ?? await Hive.openBox<OfflineQueue>(_boxName);
    final queue = box.get('queue') ?? OfflineQueue();
    
    if (queue.items.isEmpty) return;

    final connectivityResult = await _connectivity.checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      return; // No internet, skip processing
    }

    final updatedItems = <OfflineQueueItem>[];
    bool hasChanges = false;

    for (final item in queue.items) {
      try {
        await processor(item.type, item.payload);
        hasChanges = true;
        // Success - don't add back to queue
      } catch (e) {
        final retryCount = item.retryCount + 1;
        if (retryCount >= _maxRetries) {
          // Max retries exceeded, keep in queue but mark as failed
          updatedItems.add(item.copyWith(
            retryCount: retryCount,
            lastError: e.toString(),
          ));
        } else {
          // Retry later
          updatedItems.add(item.copyWith(
            retryCount: retryCount,
            lastError: e.toString(),
          ));
        }
        hasChanges = true;
      }
    }

    if (hasChanges) {
      await box.put('queue', queue.copyWith(items: updatedItems));
    }
  }

  Future<void> clear() async {
    final box = _box ?? await Hive.openBox<OfflineQueue>(_boxName);
    await box.put('queue', OfflineQueue());
  }

  Future<int> getPendingCount() async {
    final box = _box ?? await Hive.openBox<OfflineQueue>(_boxName);
    return box.get('queue')?.items.length ?? 0;
  }
}