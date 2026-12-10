import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../api_client.dart';
import '../api_client_interface.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/catalog/data/repositories/drug_repository.dart';
import '../../features/catalog/data/repositories/pharmacy_repository.dart';
import '../../features/catalog/data/repositories/availability_repository.dart';
import '../../features/catalog/data/repositories/branch_repository.dart';
import '../../features/catalog/data/repositories/pharma_finder_repository.dart';
import '../../features/inventory/data/repositories/purchase_repository.dart';
import '../../features/inventory/data/repositories/stock_batch_repository.dart';
import '../../features/inventory/data/repositories/stock_adjustment_repository.dart';
import '../../features/pos/data/repositories/sale_repository.dart';
import '../../features/pos/data/repositories/reservation_repository.dart';
import '../../features/reports/data/repositories/report_repository.dart';
import '../../features/sync/delta_sync.dart';
import '../../features/sync/data/offline_queue_service.dart';
import '../../features/sync/data/models/sync_state_hive.dart';
import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/pos/cubit/sales_cubit.dart';
import '../../features/pos/cubit/cart_cubit.dart';
import '../../features/pos/cubit/reservations_cubit.dart';
import '../../features/inventory/cubit/purchases_cubit.dart';
import '../../features/inventory/cubit/stock_batches_cubit.dart';
import '../../features/inventory/cubit/stock_adjustments_cubit.dart';
import '../../features/reports/cubit/reports_cubit.dart';
import '../../features/catalog/cubit/drugs_cubit.dart';
import '../../features/catalog/cubit/pharmacies_cubit.dart';
import '../../features/catalog/cubit/branches_cubit.dart';
import '../../features/catalog/cubit/availability_cubit.dart';
import '../../features/pharma_finder/cubit/pharma_finder_cubit.dart';
import 'package:hive_flutter/hive_flutter.dart';

final sl = GetIt.instance;

Future<void> init() async {
  await Hive.initFlutter();
  Hive.registerAdapter(SyncStateHiveAdapter());

  await Hive.openBox<SyncStateHive>('sync_state');

  sl.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());
  sl.registerLazySingleton<Connectivity>(() => Connectivity());

  sl.registerLazySingleton<Dio>(() {
    const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://127.0.0.1:8000/api/v1');
    final dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
    ));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (o, h) async {
      final storage = sl<FlutterSecureStorage>();
      final token = await storage.read(key: 'token');
      if (token != null) o.headers['Authorization'] = 'Bearer $token';
      return h.next(o);
    }));
    return dio;
  });

  sl.registerLazySingleton<ApiClientInterface>(() => ApiClient(dio: sl<Dio>(), storage: sl<FlutterSecureStorage>()));

  sl.registerLazySingleton<AuthRepository>(() => AuthRepository(sl<ApiClientInterface>()));
  sl.registerLazySingleton<DrugRepository>(() => DrugRepository(sl<ApiClientInterface>()));
  sl.registerLazySingleton<PharmacyRepository>(() => PharmacyRepository(sl<ApiClientInterface>()));
  sl.registerLazySingleton<AvailabilityRepository>(() => AvailabilityRepository(sl<ApiClientInterface>()));
  sl.registerLazySingleton<BranchRepository>(() => BranchRepository(sl<ApiClientInterface>()));
  sl.registerLazySingleton<PharmaFinderRepository>(() => PharmaFinderRepository(sl<ApiClientInterface>()));
  sl.registerLazySingleton<PurchaseRepository>(() => PurchaseRepository(sl<ApiClientInterface>()));
  sl.registerLazySingleton<StockBatchRepository>(() => StockBatchRepository(sl<ApiClientInterface>()));
  sl.registerLazySingleton<StockAdjustmentRepository>(() => StockAdjustmentRepository(sl<ApiClientInterface>()));
  sl.registerLazySingleton<SaleRepository>(() => SaleRepository(sl<ApiClientInterface>()));
  sl.registerLazySingleton<ReservationRepository>(() => ReservationRepository(sl<ApiClientInterface>()));
  sl.registerLazySingleton<ReportRepository>(() => ReportRepository(sl<ApiClientInterface>()));

  sl.registerLazySingleton<AuthCubit>(() => AuthCubit(sl<AuthRepository>(), sl<FlutterSecureStorage>()));
  sl.registerLazySingleton<SalesCubit>(() => SalesCubit(sl<SaleRepository>()));
  sl.registerFactory<CartCubit>(() => CartCubit());
  sl.registerLazySingleton<ReservationsCubit>(() => ReservationsCubit(sl<ReservationRepository>()));
  sl.registerLazySingleton<PurchasesCubit>(() => PurchasesCubit(sl<PurchaseRepository>()));
  sl.registerLazySingleton<StockBatchesCubit>(() => StockBatchesCubit(sl<StockBatchRepository>()));
  sl.registerLazySingleton<StockAdjustmentsCubit>(() => StockAdjustmentsCubit(sl<StockAdjustmentRepository>()));
  sl.registerLazySingleton<ReportsCubit>(() => ReportsCubit(sl<ReportRepository>()));
  sl.registerLazySingleton<DrugsCubit>(() => DrugsCubit(sl<DrugRepository>()));
  sl.registerLazySingleton<PharmaciesCubit>(() => PharmaciesCubit(sl<PharmacyRepository>()));
  sl.registerLazySingleton<BranchesCubit>(() => BranchesCubit(sl<BranchRepository>()));
  sl.registerLazySingleton<AvailabilityCubit>(() => AvailabilityCubit(sl<AvailabilityRepository>()));
  sl.registerLazySingleton<PharmaFinderCubit>(() => PharmaFinderCubit(sl<PharmaFinderRepository>()));

  sl.registerLazySingleton<OfflineQueueService>(() => OfflineQueueService(sl<Connectivity>()));
  sl.registerLazySingleton<DeltaSync>(() => DeltaSync(
    sl<AvailabilityRepository>(),
    sl<DrugRepository>(),
    sl<PharmacyRepository>(),
    sl<Connectivity>(),
    sl<OfflineQueueService>(),
  ));

  await sl<OfflineQueueService>().initialize();
  await sl<DeltaSync>().initialize();
}