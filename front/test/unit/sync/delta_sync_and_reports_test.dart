import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/token_storage.dart';
import 'package:front/features/catalog/data/repositories/availability_repository.dart';
import 'package:front/features/catalog/data/repositories/drug_repository.dart';
import 'package:front/features/catalog/data/repositories/pharmacy_repository.dart';
import 'package:front/features/inventory/data/repositories/stock_adjustment_repository.dart';
import 'package:front/features/pos/cubit/pos_state.dart';
import 'package:front/features/pos/cubit/sales_cubit.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/pos/data/repositories/sale_repository.dart';
import 'package:front/features/reports/cubit/reports_cubit.dart';
import 'package:front/features/reports/data/models/report.dart';
import 'package:front/features/reports/data/repositories/report_repository.dart';
import 'package:front/features/sync/data/models/offline_queue.dart';
import 'package:front/features/sync/data/models/sync_state_hive.dart';
import 'package:front/features/sync/data/offline_queue_service.dart';
import 'package:front/features/sync/delta_sync.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_helpers.dart';

class MockTokenStorage extends Mock implements TokenStorage {}

void _registerHiveAdapters() {
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(SyncStateHiveAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(OfflineQueueItemAdapter());
    Hive.registerAdapter(OfflineQueueAdapter());
  }
}

DeltaSync _buildDeltaSync({
  required FakeApiClient api,
  required OfflineQueueService queue,
  TokenStorage? tokenStorage,
}) {
  return DeltaSync(
    availabilityRepository: AvailabilityRepository(api),
    drugRepository: DrugRepository(api),
    pharmacyRepository: PharmacyRepository(api),
    saleRepository: SaleRepository(api),
    stockAdjustmentRepository: StockAdjustmentRepository(api),
    connectivity: FakeConnectivity(),
    offlineQueue: queue,
    tokenStorage: tokenStorage ?? MockTokenStorage(),
  );
}

void main() {
  group('DeltaSync', () {
    late Directory tempDir;
    late OfflineQueueService queue;
    late MockTokenStorage tokenStorage;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('delta_sync_test');
      Hive.init(tempDir.path);
      _registerHiveAdapters();
      queue = OfflineQueueService(FakeConnectivity());
      await queue.initialize();
      tokenStorage = MockTokenStorage();
      when(() => tokenStorage.readAccessToken())
          .thenAnswer((_) async => 'test-token');
    });

    tearDown(() async {
      await Hive.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'full drug sync paginates, drops tombstones, and persists progress',
      () async {
        final api = FakeApiClient((method, path, query, data) async {
          if (path == '/public/v1/drugs') {
            final cursor = query?['cursor'];
            if (cursor == null) {
              return apiOk(path, {
                'items': [
                  {'id': 1, 'name_ar': 'a', 'price': '1.00'},
                  {'id': 2, 'name_ar': 'b', 'price': '2.00'},
                ],
                'next_cursor': 'c1',
                'has_more': true,
              });
            }
            return apiOk(path, {
              'items': [
                {'id': 2, 'name_ar': 'b', 'price': '2.00', 'deleted': true},
                {'id': 3, 'name_ar': 'c', 'price': '3.00'},
              ],
              'next_cursor': null,
              'has_more': false,
            });
          }
          if (path == '/public/v1/availability/changes') {
            return apiOk(path, {
              'items': [],
              'next_cursor': null,
              'has_more': false,
            });
          }
          if (path == '/public/v1/pharmacies') {
            return apiOk(path, {
              'items': [
                {'id': 7, 'name': 'Pharmacy 7'},
              ],
              'next_cursor': null,
              'has_more': false,
            });
          }
          throw StateError('unexpected $path');
        });

        final sync = _buildDeltaSync(api: api, queue: queue, tokenStorage: tokenStorage);
        await sync.initialize();
        await sync.syncNow();

        final cached = sync.getCachedDrugs();
        expect(cached.map((d) => d.id), containsAll(<int>[1, 3]));
        expect(cached.map((d) => d.id), isNot(contains(2)));

        final state = await sync.debugState();
        expect(state.drugsCacheJson, contains('"1"'));
        expect(state.drugsCacheJson, isNot(contains('"2"')));
        expect(state.lastFullDrugsSync, isNotNull);
        expect(state.isSyncing, isFalse);
      },
    );

    test('queued sale is flushed through the real sale endpoint', () async {
      await queue.enqueue('sale', {
        'items': [
          {'drug_id': 9, 'qty': 2},
        ],
        'discount': 0,
      });

      final posted = <dynamic>[];
      final api = FakeApiClient((method, path, query, data) async {
        if (method == 'POST' && path == '/v1/sales') {
          posted.add(data);
          return apiOk(path, {
            'id': 55,
            'total': '20.00',
            'discount': '0.00',
            'items': [],
          });
        }
        if (path == '/public/v1/availability/changes' ||
            path == '/public/v1/pharmacies' ||
            path == '/public/v1/drugs') {
          return apiOk(path, {
            'items': [],
            'next_cursor': null,
            'has_more': false,
          });
        }
        throw StateError('unexpected $method $path');
      });

      final sync = _buildDeltaSync(api: api, queue: queue, tokenStorage: tokenStorage);
      await sync.initialize();
      await sync.syncNow();

      expect(posted, hasLength(1));
      expect((posted.single as Map)['items'], [
        {'drug_id': 9, 'qty': 2},
      ]);
      expect(await queue.getPendingCount(), 0);
    });

    test('bails out immediately when there is no access token', () async {
      final tokenStorage = MockTokenStorage();
      when(() => tokenStorage.readAccessToken())
          .thenAnswer((_) async => null);
      final api = FakeApiClient((_, _, _, _) async {
        throw StateError('must not be called without a token');
      });

      final sync = _buildDeltaSync(
        api: api,
        queue: queue,
        tokenStorage: tokenStorage,
      );
      await sync.initialize();
      await sync.syncNow();

      // No request should have been made: DeltaSync bails before touching
      // the network when there is no authenticated session.
      expect(api.requestedPaths, isEmpty);
    });
  });

  group('SalesCubit offline behavior', () {
    late Directory tempDir;
    late OfflineQueueService queue;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('sales_offline_test');
      Hive.init(tempDir.path);
      _registerHiveAdapters();
      queue = OfflineQueueService(FakeConnectivity());
      await queue.initialize();
    });

    tearDown(() async {
      await Hive.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('network failure queues the sale and reports queuedOffline', () async {
      final offlineApi = FakeApiClient((_, _, _, _) async {
        throw const NetworkException('No internet connection');
      });
      final cubit = SalesCubit(SaleRepository(offlineApi), queue);

      final result = await cubit.create(
        const CreateSaleRequest(
          items: [CreateSaleItemRequest(drugId: 9, qty: 1)],
          discount: 0,
        ),
      );

      expect(result.status, SalesStatus.queuedOffline);
      expect(await queue.getPendingCount(), 1);
      await cubit.close();
    });

    test('validation failure does NOT queue the sale', () async {
      final api = FakeApiClient((_, _, _, _) async {
        throw const ApiException('invalid', statusCode: 422);
      });
      final cubit = SalesCubit(SaleRepository(api), queue);

      final result = await cubit.create(
        const CreateSaleRequest(
          items: [CreateSaleItemRequest(drugId: 9, qty: 1)],
        ),
      );

      expect(result.status, SalesStatus.error);
      expect(await queue.getPendingCount(), 0);
      await cubit.close();
    });
  });

  group('ReportsCubit section preservation', () {
    test('loading one section preserves the others (regression)', () async {
      final api = FakeApiClient((method, path, query, data) async {
        switch (path) {
          case '/v1/reports/sales-today':
            return apiOk(path, [
              {'id': 1, 'total': '10.00', 'discount': '0.00', 'items': []},
            ]);
          case '/v1/reports/sales-month':
            return apiOk(path, []);
          case '/v1/reports/low-stock':
            return apiOk(path, [
              {'drug_id': 9, 'total': 3},
            ]);
          case '/v1/reports/near-expiry':
            return apiOk(path, []);
          case '/v1/reports/top-selling':
            return apiOk(path, [
              {'drug_id': 9, 'total': 42},
            ]);
          default:
            throw StateError('unexpected $path');
        }
      });

      final cubit = ReportsCubit(ReportRepository(api));
      await cubit.loadSalesToday();
      expect(cubit.state.salesToday.single.id, 1);

      await cubit.loadLowStock();
      // The bug: this used to wipe salesToday.
      expect(cubit.state.salesToday.single.id, 1);
      expect(
        cubit.state.lowStock.single,
        const LowStockItem(drugId: 9, totalQty: 3),
      );
      expect(cubit.state.error, isNull);

      await cubit.loadTopSelling();
      expect(cubit.state.salesToday, hasLength(1));
      expect(cubit.state.topSelling.single.totalQty, 42);

      await cubit.close();
    });
  });
}

Response<dynamic> apiOk(String path, Object? data) {
  return Response<dynamic>(
    data: data,
    statusCode: 200,
    requestOptions: RequestOptions(path: path),
  );
}
