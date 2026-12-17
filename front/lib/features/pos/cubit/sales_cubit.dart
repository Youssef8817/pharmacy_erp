import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/pos/data/repositories/sale_repository.dart';
import 'package:front/features/sync/data/offline_queue_service.dart';

import 'pos_state.dart';

/// Creates sales online, or queues them for delta sync when the device
/// is offline. The offline queue write is awaited and its result is
/// reported through [SalesStatus.queuedOffline] — a sale is only ever
/// reported as queued after it is durably persisted.
class SalesCubit extends Cubit<SalesState> {
  final SaleRepository _saleRepository;
  final OfflineQueueService _offlineQueue;

  SalesCubit(this._saleRepository, this._offlineQueue)
    : super(const SalesState());

  Future<SalesState> create(CreateSaleRequest request) async {
    if (!isClosed) {
      emit(const SalesState(status: SalesStatus.loading));
    }
    try {
      final sale = await _saleRepository.create(request);
      if (!isClosed) {
        emit(SalesState(status: SalesStatus.loaded, sale: sale));
      }
      return state;
    } catch (e) {
      if (e is NetworkException) {
        try {
          await _offlineQueue.enqueue('sale', request.toJson());
          if (!isClosed) {
            emit(SalesState(status: SalesStatus.queuedOffline, error: e));
          }
          return state;
        } catch (queueError) {
          if (!isClosed) {
            emit(
              SalesState(
                status: SalesStatus.error,
                error: queueError,
                errorMessage: userMessageOf(queueError),
              ),
            );
          }
          return state;
        }
      }
      if (!isClosed) {
        emit(
          SalesState(
            status: SalesStatus.error,
            error: e,
            errorMessage: userMessageOf(e),
          ),
        );
      }
      return state;
    }
  }

  Future<void> returnSale(int saleId) async {
    await _saleRepository.returnSale(saleId);
  }
}
