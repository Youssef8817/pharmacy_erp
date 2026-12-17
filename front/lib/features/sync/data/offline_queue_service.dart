import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/offline_queue.dart';

typedef QueueProcessor = Future<void> Function(
  String type,
  Map<String, dynamic> payload,
);

/// Durable FIFO queue for offline writes (sales, stock adjustments).
///
/// Guarantees:
/// - enqueue and processing are serialized (no lost updates),
/// - each item is removed from disk immediately after it succeeds, so a
///   crash mid-batch never replays completed work,
/// - transient failures back off exponentially; permanent rejections
///   (400/409/422) and exhausted retries are dead-lettered — retained
///   and countable, never silently deleted or retried forever.
class OfflineQueueService {
  static const String _boxName = 'offline_queue';
  static const String _queueKey = 'queue';
  static const int _maxRetries = 5;

  final Connectivity _connectivity;
  final DateTime Function() _now;
  final Random _random;

  Box<OfflineQueue>? _box;
  Future<void> _lock = Future<void>.value();

  OfflineQueueService(
    this._connectivity, {
    DateTime Function()? now,
    Random? random,
  }) : _now = now ?? DateTime.now,
       _random = random ?? Random.secure();

  /// Opens the queue box. Adapter registration and `Hive.initFlutter()`
  /// happen once, centrally, in the service locator.
  Future<void> initialize() async {
    _box ??= await Hive.openBox<OfflineQueue>(_boxName);
  }

  Future<Box<OfflineQueue>> _openBox() async {
    if (_box != null && _box!.isOpen) return _box!;
    _box = await Hive.openBox<OfflineQueue>(_boxName);
    return _box!;
  }

  Future<T> _serialized<T>(Future<T> Function() action) {
    final previous = _lock;
    final completer = Completer<T>();
    _lock = previous.then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  String _newId() {
    final micros = _now().microsecondsSinceEpoch;
    final entropy = _random.nextInt(1 << 32).toRadixString(16).padLeft(8, '0');
    return '$micros-$entropy';
  }

  /// Persists [payload] and returns its queue id. For write types the
  /// payload gains a `client_request_id` (the queue id) so server-side
  /// idempotency can be adopted later without a format change.
  Future<String> enqueue(String type, Map<String, dynamic> payload) {
    return _serialized(() async {
      final box = await _openBox();
      final id = _newId();
      final enriched = <String, dynamic>{
        ...payload,
        if ((type == 'sale' || type == 'stock_adjustment') &&
            payload['client_request_id'] == null)
          'client_request_id': id,
      };
      final item = OfflineQueueItem(
        id: id,
        type: type,
        payloadJson: jsonEncode(enriched),
        createdAt: _now(),
      );
      final queue = box.get(_queueKey) ?? const OfflineQueue();
      await box.put(_queueKey, queue.copyWith(items: [...queue.items, item]));
      return id;
    });
  }

  Future<List<OfflineQueueItem>> getQueue() async {
    final box = await _openBox();
    return box.get(_queueKey)?.items ?? const [];
  }

  /// Items awaiting (re)delivery, excluding dead letters.
  Future<int> getPendingCount() async {
    final items = await getQueue();
    return items.where((i) => !i.isDeadLetter).length;
  }

  Future<int> getDeadLetterCount() async {
    final items = await getQueue();
    return items.where((i) => i.isDeadLetter).length;
  }

  Future<void> clear() {
    return _serialized(() async {
      final box = await _openBox();
      await box.put(_queueKey, const OfflineQueue());
    });
  }

  bool _isPermanent(Object error) {
    if (error is ApiException) {
      final code = error.statusCode;
      return code == 400 || code == 409 || code == 422;
    }
    return false;
  }

  int _backoffMillis(int retryCount, String id) {
    final exponent = min(retryCount, 10);
    final base = (1 << exponent) * 30 * 1000;
    final capped = min(base, 30 * 60 * 1000);
    final jitter = (id.hashCode & 0x3FF);
    return capped + jitter;
  }

  /// Delivers every due item in order. Stops early when the session is
  /// gone (401) so remaining items are not burned against a dead token.
  Future<void> processQueue(QueueProcessor processor) {
    return _serialized(() async {
      final connectivity = await _connectivity.checkConnectivity();
      if (connectivity.contains(ConnectivityResult.none)) return;

      final box = await _openBox();
      var queue = box.get(_queueKey) ?? const OfflineQueue();
      final now = _now();

      for (final item in List.of(queue.items)) {
        if (!item.isDue(now)) continue;
        try {
          await processor(item.type, item.payload);
        } catch (error) {
          if (error is AuthException) {
            return;
          }
          final retryCount = item.retryCount + 1;
          final dead = _isPermanent(error) || retryCount >= _maxRetries;
          final updated = item.copyWith(
            retryCount: retryCount,
            lastError: error.toString(),
            nextAttemptAtMillis: dead
                ? 0
                : now.millisecondsSinceEpoch +
                      _backoffMillis(retryCount, item.id),
            isDeadLetter: dead,
          );
          queue = queue.copyWith(
            items: queue.items
                .map((i) => i.id == item.id ? updated : i)
                .toList(),
          );
          await box.put(_queueKey, queue);
          continue;
        }
        // Success: persist removal immediately, before the next item.
        queue = queue.copyWith(
          items: queue.items.where((i) => i.id != item.id).toList(),
        );
        await box.put(_queueKey, queue);
      }
    });
  }
}
