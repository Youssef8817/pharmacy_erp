import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/inventory/data/models/stock_adjustment.dart';
import 'package:front/features/inventory/data/repositories/stock_adjustment_repository.dart';
import 'package:front/features/sync/data/offline_queue_service.dart';

import 'inventory_state.dart';

class StockAdjustmentsCubit extends Cubit<StockAdjustmentsState> {
  final StockAdjustmentRepository _repository;
  final OfflineQueueService _offlineQueue;

  StockAdjustmentsCubit(this._repository, this._offlineQueue)
    : super(const StockAdjustmentsState());

  Future<bool> create(CreateStockAdjustmentRequest request) async {
    if (!isClosed) emit(state.copyWith(isLoading: true, error: null));
    try {
      final result = await _repository.create(request);
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, lastOk: result.ok));
      }
      return result.ok;
    } catch (e) {
      if (e is NetworkException) {
        // Persist first; only report success after the queue write lands.
        await _offlineQueue.enqueue('stock_adjustment', request.toJson());
        if (!isClosed) {
          emit(state.copyWith(isLoading: false, lastOk: true));
        }
        return true;
      }
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, error: userMessageOf(e)));
      }
      rethrow;
    }
  }
}
