import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../core/api_client_interface.dart';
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

export '../../features/auth/providers/auth_provider.dart' show currentUserProvider, isAuthenticatedProvider, authProvider;

final apiClientProvider = Provider<ApiClientInterface>((ref) => ApiClient());
final dioProvider = Provider<Dio>((ref) => ref.watch(apiClientProvider).dio);

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(ref.watch(apiClientProvider)));
final drugRepositoryProvider = Provider<DrugRepository>((ref) => DrugRepository(ref.watch(apiClientProvider)));
final pharmacyRepositoryProvider = Provider<PharmacyRepository>((ref) => PharmacyRepository(ref.watch(apiClientProvider)));
final branchRepositoryProvider = Provider<BranchRepository>((ref) => BranchRepository(ref.watch(apiClientProvider)));
final pharmaFinderRepositoryProvider = Provider<PharmaFinderRepository>((ref) => PharmaFinderRepository(ref.watch(apiClientProvider)));
final availabilityRepositoryProvider = Provider<AvailabilityRepository>((ref) => AvailabilityRepository(ref.watch(apiClientProvider)));
final purchaseRepositoryProvider = Provider<PurchaseRepository>((ref) => PurchaseRepository(ref.watch(apiClientProvider)));
final stockBatchRepositoryProvider = Provider<StockBatchRepository>((ref) => StockBatchRepository(ref.watch(apiClientProvider)));
final stockAdjustmentRepositoryProvider = Provider<StockAdjustmentRepository>((ref) => StockAdjustmentRepository(ref.watch(apiClientProvider)));
final saleRepositoryProvider = Provider<SaleRepository>((ref) => SaleRepository(ref.watch(apiClientProvider)));
final reservationRepositoryProvider = Provider<ReservationRepository>((ref) => ReservationRepository(ref.watch(apiClientProvider)));
final reportRepositoryProvider = Provider<ReportRepository>((ref) => ReportRepository(ref.watch(apiClientProvider)));