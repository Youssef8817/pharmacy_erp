import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:front/core/api_client.dart';
import 'package:front/core/api_client_interface.dart';
import 'package:front/core/token_storage.dart';
import 'package:front/features/auth/cubit/auth_cubit.dart';
import 'package:front/features/auth/data/repositories/auth_repository.dart';
import 'package:front/features/catalog/cubit/availability_cubit.dart';
import 'package:front/features/catalog/cubit/branches_cubit.dart';
import 'package:front/features/catalog/cubit/drugs_cubit.dart';
import 'package:front/features/catalog/cubit/pharmacies_cubit.dart';
import 'package:front/features/catalog/data/repositories/availability_repository.dart';
import 'package:front/features/catalog/data/repositories/branch_repository.dart';
import 'package:front/features/catalog/data/repositories/drug_repository.dart';
import 'package:front/features/catalog/data/repositories/pharma_finder_repository.dart';
import 'package:front/features/catalog/data/repositories/pharmacy_repository.dart';
import 'package:front/features/inventory/cubit/purchases_cubit.dart';
import 'package:front/features/inventory/cubit/stock_adjustments_cubit.dart';
import 'package:front/features/inventory/cubit/stock_batches_cubit.dart';
import 'package:front/features/inventory/data/repositories/purchase_repository.dart';
import 'package:front/features/inventory/data/repositories/stock_adjustment_repository.dart';
import 'package:front/features/inventory/data/repositories/stock_batch_repository.dart';
import 'package:front/features/pharma_finder/cubit/pharma_finder_cubit.dart';
import 'package:front/features/pos/cubit/cart_cubit.dart';
import 'package:front/features/pos/cubit/reservations_cubit.dart';
import 'package:front/features/pos/cubit/sales_cubit.dart';
import 'package:front/features/pos/data/repositories/reservation_repository.dart';
import 'package:front/features/pos/data/repositories/sale_repository.dart';
import 'package:front/features/reports/cubit/reports_cubit.dart';
import 'package:front/features/reports/data/repositories/report_repository.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';
import 'package:front/features/saas_ops/cubit/shift_cubit.dart';
import 'package:front/features/saas_ops/data/saas_repository.dart';
import 'package:front/features/sync/data/models/offline_queue.dart';
import 'package:front/features/sync/data/models/sync_state_hive.dart';
import 'package:front/features/sync/data/offline_queue_service.dart';
import 'package:front/features/sync/delta_sync.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

final sl = GetIt.instance;

bool _initialized = false;

/// Resolves the API root. The backend serves everything under Laravel's
/// automatic `/api` prefix, so paths in repositories start with
/// `/v1/...` (staff) or `/public/v1/...` (public feeds).
///
/// Override per environment:
/// `flutter run --dart-define=API_BASE_URL=https://staging.example.com/api`
String resolveApiBaseUrl() {
  const defined = String.fromEnvironment('API_BASE_URL');
  if (defined.isNotEmpty) return defined;
  final host = defaultTargetPlatform == TargetPlatform.android
      ? '10.0.2.2'
      : '127.0.0.1';
  return 'http://$host:8003/api';
}

void _assertReleaseUrl(String baseUrl) {
  if (!kReleaseMode) return;
  final uri = Uri.tryParse(baseUrl);
  final isLoopback =
      uri != null &&
      (uri.host == 'localhost' ||
          uri.host == '127.0.0.1' ||
          uri.host == '10.0.2.2');
  if (uri == null || (uri.scheme != 'https' && !isLoopback)) {
    throw StateError(
      'Release builds require an HTTPS API_BASE_URL (got: $baseUrl). '
      'Pass --dart-define=API_BASE_URL=https://…/api',
    );
  }
}

/// Single, idempotent bootstrap: Hive init + adapter registration happen
/// exactly once here; services only open their boxes.
Future<void> init() async {
  if (_initialized) return;
  _initialized = true;

  final appDir = await getApplicationSupportDirectory();
  await Hive.initFlutter(appDir.path);
  if (!Hive.isAdapterRegistered(SyncStateHiveAdapter().typeId)) {
    Hive.registerAdapter(SyncStateHiveAdapter());
  }
  if (!Hive.isAdapterRegistered(OfflineQueueItemAdapter().typeId)) {
    Hive.registerAdapter(OfflineQueueItemAdapter());
    Hive.registerAdapter(OfflineQueueAdapter());
  }

  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  sl.registerLazySingleton<TokenStorage>(
    () => TokenStorage(sl<FlutterSecureStorage>()),
  );
  sl.registerLazySingleton<Connectivity>(Connectivity.new);

  sl.registerLazySingleton<Dio>(() {
    final baseUrl = resolveApiBaseUrl();
    _assertReleaseUrl(baseUrl);
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: const {'Accept': 'application/json'},
      ),
    );
  });

  sl.registerLazySingleton<ApiClientInterface>(
    () => ApiClient(
      dio: sl<Dio>(),
      tokenStorage: sl<TokenStorage>(),
      onSessionExpired: () {
        if (sl.isRegistered<AuthCubit>()) {
          sl<AuthCubit>().handleSessionExpired();
        }
      },
    ),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepository(sl<ApiClientInterface>()),
  );
  sl.registerLazySingleton<DrugRepository>(
    () => DrugRepository(sl<ApiClientInterface>()),
  );
  sl.registerLazySingleton<PharmacyRepository>(
    () => PharmacyRepository(sl<ApiClientInterface>()),
  );
  sl.registerLazySingleton<AvailabilityRepository>(
    () => AvailabilityRepository(sl<ApiClientInterface>()),
  );
  sl.registerLazySingleton<BranchRepository>(
    () => BranchRepository(sl<ApiClientInterface>()),
  );
  sl.registerLazySingleton<PharmaFinderRepository>(
    () => PharmaFinderRepository(sl<ApiClientInterface>()),
  );
  sl.registerLazySingleton<PurchaseRepository>(
    () => PurchaseRepository(sl<ApiClientInterface>()),
  );
  sl.registerLazySingleton<StockBatchRepository>(
    () => StockBatchRepository(sl<ApiClientInterface>()),
  );
  sl.registerLazySingleton<StockAdjustmentRepository>(
    () => StockAdjustmentRepository(sl<ApiClientInterface>()),
  );
  sl.registerLazySingleton<SaleRepository>(
    () => SaleRepository(sl<ApiClientInterface>()),
  );
  sl.registerLazySingleton<ReservationRepository>(
    () => ReservationRepository(sl<ApiClientInterface>()),
  );
  sl.registerLazySingleton<ReportRepository>(
    () => ReportRepository(sl<ApiClientInterface>()),
  );
  sl.registerLazySingleton<SaasRepository>(
    () => SaasRepository(sl<ApiClientInterface>()),
  );

  sl.registerLazySingleton<OfflineQueueService>(
    () => OfflineQueueService(sl<Connectivity>()),
  );
  sl.registerLazySingleton<DeltaSync>(
    () => DeltaSync(
      availabilityRepository: sl<AvailabilityRepository>(),
      drugRepository: sl<DrugRepository>(),
      pharmacyRepository: sl<PharmacyRepository>(),
      saleRepository: sl<SaleRepository>(),
      stockAdjustmentRepository: sl<StockAdjustmentRepository>(),
      connectivity: sl<Connectivity>(),
      offlineQueue: sl<OfflineQueueService>(),
      tokenStorage: sl<TokenStorage>(),
    ),
  );

  // AuthCubit is application-lifetime: the router listens to it for the
  // whole app. Everything else is a factory so BlocProvider ownership
  // (close on dispose) matches GetIt lifetime exactly.
  sl.registerLazySingleton<AuthCubit>(
    () => AuthCubit(sl<AuthRepository>(), sl<TokenStorage>()),
  );
  sl.registerLazySingleton<ActivePharmacyCubit>(
    () => ActivePharmacyCubit(sl<TokenStorage>()),
  );
  sl.registerFactory<SaasOpsCubit>(() => SaasOpsCubit(sl<SaasRepository>()));
  sl.registerFactory<SalesCubit>(
    () => SalesCubit(sl<SaleRepository>(), sl<OfflineQueueService>()),
  );
  sl.registerFactory<CartCubit>(CartCubit.new);
  sl.registerFactory<ReservationsCubit>(
    () => ReservationsCubit(sl<ReservationRepository>()),
  );
  sl.registerFactory<PurchasesCubit>(
    () => PurchasesCubit(sl<PurchaseRepository>()),
  );
  sl.registerFactory<StockBatchesCubit>(
    () => StockBatchesCubit(sl<StockBatchRepository>()),
  );
  sl.registerFactory<StockAdjustmentsCubit>(
    () => StockAdjustmentsCubit(
      sl<StockAdjustmentRepository>(),
      sl<OfflineQueueService>(),
    ),
  );
  sl.registerFactory<ReportsCubit>(() => ReportsCubit(sl<ReportRepository>()));
  sl.registerFactory<DrugsCubit>(() => DrugsCubit(sl<DrugRepository>()));
  sl.registerFactory<ShiftCubit>(() => ShiftCubit(sl<SaasRepository>()));
  sl.registerFactory<PharmaciesCubit>(
    () => PharmaciesCubit(sl<PharmacyRepository>()),
  );
  sl.registerFactory<BranchesCubit>(
    () => BranchesCubit(sl<BranchRepository>()),
  );
  sl.registerFactory<AvailabilityCubit>(
    () => AvailabilityCubit(sl<AvailabilityRepository>()),
  );
  sl.registerFactory<PharmaFinderCubit>(
    () => PharmaFinderCubit(sl<PharmaFinderRepository>()),
  );

  await sl<OfflineQueueService>().initialize();
  await sl<DeltaSync>().initialize();
}

/// Test/host shutdown: releases singletons and Hive so a second
/// bootstrap in the same process starts cleanly instead of throwing.
Future<void> resetServiceLocator() async {
  // Close application-lifetime cubits explicitly: GetIt's dispose only
  // calls `dispose()`, but Cubit exposes `close()`. Stream subscriptions
  // (e.g. _AuthRefreshListenable in app.dart) leak otherwise.
  if (sl.isRegistered<AuthCubit>()) {
    await sl<AuthCubit>().close();
  }
  if (sl.isRegistered<ActivePharmacyCubit>()) {
    await sl<ActivePharmacyCubit>().close();
  }
  if (sl.isRegistered<DeltaSync>()) {
    sl<DeltaSync>().dispose();
  }
  await sl.reset(dispose: true);
  await Hive.close();
  _initialized = false;
}
