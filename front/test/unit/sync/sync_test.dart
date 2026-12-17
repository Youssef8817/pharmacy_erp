import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/sync/data/models/offline_queue.dart';
import 'package:front/features/sync/data/models/sync_state.dart';
import 'package:front/features/sync/data/models/sync_state_hive.dart';
import 'package:front/features/sync/data/offline_queue_service.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../helpers/test_helpers.dart';

void _registerAdapters() {
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(SyncStateHiveAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(OfflineQueueItemAdapter());
    Hive.registerAdapter(OfflineQueueAdapter());
  }
}

void main() {
  group('SyncStateHive adapter', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('sync_state_test');
      Hive.init(tempDir.path);
      _registerAdapters();
    });

    tearDown(() async {
      await Hive.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'round-trips every field through a close/reopen (read-once regression)',
      () async {
        final box = await Hive.openBox<SyncStateHive>('sync_state');
        await box.put(
          'state',
          SyncStateHive(
            availabilityCursor: 'avail-cursor',
            drugsCursor: 'drugs-cursor',
            pharmaciesCursor: 'pharm-cursor',
            availabilityCacheJson: '{"1":{"drug_id":1}}',
            drugsCacheJson: '{"2":{"id":2}}',
            pharmaciesCacheJson: '{"3":{"id":3}}',
            lastSyncTime: DateTime.utc(2026, 12, 1, 10),
            lastFullDrugsSync: DateTime.utc(2026, 11, 30, 9),
            lastFullPharmaciesSync: DateTime.utc(2026, 11, 29, 8),
            isSyncing: true,
          ),
        );
        await box.close();

        final reopened = await Hive.openBox<SyncStateHive>('sync_state');
        final restored = reopened.get('state')!;
        expect(restored.availabilityCursor, 'avail-cursor');
        expect(restored.drugsCursor, 'drugs-cursor');
        expect(restored.pharmaciesCursor, 'pharm-cursor');
        expect(restored.availabilityCacheJson, '{"1":{"drug_id":1}}');
        expect(restored.drugsCacheJson, '{"2":{"id":2}}');
        expect(restored.pharmaciesCacheJson, '{"3":{"id":3}}');
        expect(
          restored.lastSyncTime.millisecondsSinceEpoch,
          DateTime.utc(2026, 12, 1, 10).millisecondsSinceEpoch,
        );
        expect(
          restored.lastFullDrugsSync?.millisecondsSinceEpoch,
          DateTime.utc(2026, 11, 30, 9).millisecondsSinceEpoch,
        );
        expect(
          restored.lastFullPharmaciesSync?.millisecondsSinceEpoch,
          DateTime.utc(2026, 11, 29, 8).millisecondsSinceEpoch,
        );
        expect(restored.isSyncing, isTrue);
      },
    );

    test('null fields survive the round-trip as null', () async {
      final box = await Hive.openBox<SyncStateHive>('empty_state');
      await box.put('state', SyncStateHive());
      await box.close();

      final reopened = await Hive.openBox<SyncStateHive>('empty_state');
      final restored = reopened.get('state')!;
      expect(restored.availabilityCursor, isNull);
      expect(restored.drugsCursor, isNull);
      expect(restored.lastFullDrugsSync, isNull);
    });
  });

  group('OfflineQueueService', () {
    late Directory tempDir;
    late OfflineQueueService service;
    var now = DateTime.utc(2026, 12, 8, 12);

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('offline_queue_test');
      Hive.init(tempDir.path);
      _registerAdapters();
      now = DateTime.utc(2026, 12, 8, 12);
      service = OfflineQueueService(FakeConnectivity(), now: () => now);
      await service.initialize();
    });

    tearDown(() async {
      await Hive.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('enqueue persists items with a client_request_id', () async {
      final id = await service.enqueue('sale', {
        'items': [
          {'drug_id': 1, 'qty': 2},
        ],
        'discount': 0,
      });

      final items = await service.getQueue();
      expect(items, hasLength(1));
      expect(items.single.id, id);
      expect(items.single.payload['client_request_id'], id);
      expect(await service.getPendingCount(), 1);
    });

    test('processQueue delivers and removes successful items', () async {
      await service.enqueue('sale', {'items': []});
      final delivered = <Map<String, dynamic>>[];

      await service.processQueue((type, payload) async {
        expect(type, 'sale');
        delivered.add(payload);
      });

      expect(delivered, hasLength(1));
      expect(await service.getPendingCount(), 0);
      expect(await service.getQueue(), isEmpty);
    });

    test(
      'transient failure keeps the item with backoff, not deleted',
      () async {
        await service.enqueue('sale', {'items': []});

        await service.processQueue((_, _) async {
          throw const NetworkException('offline');
        });

        final items = await service.getQueue();
        expect(items, hasLength(1));
        expect(items.single.retryCount, 1);
        expect(items.single.isDeadLetter, isFalse);
        expect(
          items.single.nextAttemptAtMillis,
          greaterThan(now.millisecondsSinceEpoch),
        );
        expect(await service.getPendingCount(), 1);
      },
    );

    test(
      'permanent 422 rejection dead-letters instead of retrying forever',
      () async {
        await service.enqueue('sale', {'items': []});

        await service.processQueue((_, _) async {
          throw const ApiException('invalid', statusCode: 422);
        });

        final items = await service.getQueue();
        expect(items, hasLength(1));
        expect(items.single.isDeadLetter, isTrue);
        expect(await service.getPendingCount(), 0);
        expect(await service.getDeadLetterCount(), 1);
      },
    );

    test('items are not delivered before their backoff elapses', () async {
      await service.enqueue('sale', {'items': []});
      await service.processQueue((_, _) async {
        throw const NetworkException('offline');
      });

      var calls = 0;
      await service.processQueue((_, _) async {
        calls++;
      });
      expect(calls, 0);

      now = now.add(const Duration(hours: 2));
      await service.processQueue((_, _) async {
        calls++;
      });
      expect(calls, 1);
    });

    test('unknown queue types are never silently dropped', () async {
      await service.enqueue('mystery_type', {'x': 1});

      await service.processQueue((type, _) async {
        throw StateError('Unknown offline queue type: $type');
      });

      final items = await service.getQueue();
      expect(items, hasLength(1));
      expect(items.single.retryCount, 1);
    });
  });

  group('SyncState cache decoding', () {
    test('corrupt entries are skipped, not fatal', () {
      final state = SyncState(
        drugsCacheJson: '{"1":{"id":1},"bad":"nope","2":{"id":2}}',
      );
      final decoded = state.decodeDrugsCache();
      expect(decoded.keys, containsAll(<int>[1, 2]));
      expect(decoded.keys, hasLength(2));
    });
  });
}
