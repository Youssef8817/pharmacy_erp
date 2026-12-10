import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../core/providers.dart';
import '../catalog/data/models/branch.dart';
import '../catalog/data/repositories/branch_repository.dart';
import '../catalog/data/repositories/pharma_finder_repository.dart';
import '../pos/data/repositories/reservation_repository.dart';
import '../pos/data/models/reservation.dart';
import '../pharma_finder/data/models/pharma_finder_models.dart';

final selectedBranchIdProvider = StateProvider<int?>((ref) => null);

final branchesProvider = FutureProvider<PaginatedBranchResponse>((ref) {
  return ref.read(branchRepositoryProvider).list();
});

final syncStatusProvider = FutureProvider.family<SyncStatus, int>((ref, branchId) {
  return ref.read(branchRepositoryProvider).getSyncStatus(branchId);
});

final reservationsProvider = FutureProvider.family<PaginatedReservationResponse, (int?, String?)>((ref, params) {
  final (branchId, cursor) = params;
  return ref.read(reservationRepositoryProvider).list(branchId: branchId, cursor: cursor);
});

final searchInsightsProvider = FutureProvider.family<SearchInsightsResponse, (int?, int)>((ref, params) {
  final (branchId, days) = params;
  return ref.read(pharmaFinderRepositoryProvider).getSearchInsights(branchId: branchId, days: days);
});