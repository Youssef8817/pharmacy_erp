import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/inventory/data/models/stock_batch.dart';
import 'package:front/features/inventory/data/repositories/stock_batch_repository.dart';

import 'inventory_state.dart';

class StockBatchesCubit extends Cubit<StockBatchesState> {
  final StockBatchRepository _repository;

  StockBatchesCubit(this._repository) : super(const StockBatchesState());

  int _generation = 0;

  Future<void> load() async {
    final generation = ++_generation;
    if (!isClosed) {
      emit(state.copyWith(status: InventoryStatus.loading, error: null));
    }
    try {
      final (low, near) = await (
        _repository.lowStock(),
        _repository.nearExpiry(),
      ).wait;
      if (isClosed || generation != _generation) return;
      emit(
        state.copyWith(
          status: InventoryStatus.loaded,
          lowStock: low,
          nearExpiry: near,
          error: null,
        ),
      );
    } catch (e) {
      if (isClosed || generation != _generation) return;
      emit(
        state.copyWith(status: InventoryStatus.error, error: userMessageOf(e)),
      );
    }
  }

  Future<StockBatch?> fefoFirstBatch(int drugId) =>
      _repository.fefoFirstBatch(drugId);

  Future<StockBatch> receive(ReceiveStockRequest request) async {
    final batch = await _repository.receive(request);
    await load();
    return batch;
  }
}
