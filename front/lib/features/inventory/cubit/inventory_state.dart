import 'package:equatable/equatable.dart';
import 'package:front/features/inventory/data/models/purchase.dart';
import 'package:front/features/inventory/data/models/stock_batch.dart';
import 'package:front/features/reports/data/models/report.dart';

enum InventoryStatus { initial, loading, loaded, error }

class StockBatchesState extends Equatable {
  final InventoryStatus status;
  final List<LowStockItem> lowStock;
  final List<StockBatch> nearExpiry;
  final String? error;

  const StockBatchesState({
    this.status = InventoryStatus.initial,
    this.lowStock = const [],
    this.nearExpiry = const [],
    this.error,
  });

  StockBatchesState copyWith({
    InventoryStatus? status,
    List<LowStockItem>? lowStock,
    List<StockBatch>? nearExpiry,
    Object? error = _unset,
  }) {
    return StockBatchesState(
      status: status ?? this.status,
      lowStock: lowStock ?? this.lowStock,
      nearExpiry: nearExpiry ?? this.nearExpiry,
      error: identical(error, _unset) ? this.error : error as String?,
    );
  }

  static const Object _unset = Object();

  @override
  List<Object?> get props => [status, lowStock, nearExpiry, error];
}

class PurchasesState extends Equatable {
  final bool isLoading;
  final String? error;
  final Purchase? lastCreated;

  const PurchasesState({this.isLoading = false, this.error, this.lastCreated});

  PurchasesState copyWith({
    bool? isLoading,
    Object? error = _unset,
    Purchase? lastCreated,
  }) {
    return PurchasesState(
      isLoading: isLoading ?? this.isLoading,
      error: identical(error, _unset) ? this.error : error as String?,
      lastCreated: lastCreated ?? this.lastCreated,
    );
  }

  static const Object _unset = Object();

  @override
  List<Object?> get props => [isLoading, error, lastCreated];
}

class StockAdjustmentsState extends Equatable {
  final bool isLoading;
  final String? error;
  final bool lastOk;

  const StockAdjustmentsState({
    this.isLoading = false,
    this.error,
    this.lastOk = false,
  });

  StockAdjustmentsState copyWith({
    bool? isLoading,
    Object? error = _unset,
    bool? lastOk,
  }) {
    return StockAdjustmentsState(
      isLoading: isLoading ?? this.isLoading,
      error: identical(error, _unset) ? this.error : error as String?,
      lastOk: lastOk ?? this.lastOk,
    );
  }

  static const Object _unset = Object();

  @override
  List<Object?> get props => [isLoading, error, lastOk];
}
