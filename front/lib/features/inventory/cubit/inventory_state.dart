import 'package:equatable/equatable.dart';
import 'package:front/features/inventory/data/models/purchase.dart';
import 'package:front/features/inventory/data/models/stock_batch.dart';
import 'package:front/features/inventory/data/models/stock_adjustment.dart';

abstract class PurchasesState extends Equatable {
  const PurchasesState();

  @override
  List<Object?> get props => [];
}

class PurchasesInitial extends PurchasesState {}

class PurchasesLoading extends PurchasesState {}

class PurchasesLoaded extends PurchasesState {
  final List<Purchase> items;
  final String? nextCursor;
  final bool hasMore;

  const PurchasesLoaded({
    required this.items,
    this.nextCursor,
    this.hasMore = false,
  });

  @override
  List<Object?> get props => [items, nextCursor, hasMore];
}

class PurchasesError extends PurchasesState {
  final String message;

  const PurchasesError(this.message);

  @override
  List<Object?> get props => [message];
}

class StockBatchesState extends Equatable {
  final List<StockBatch> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final String? error;

  const StockBatchesState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoading = false,
    this.error,
  });

  StockBatchesState copyWith({
    List<StockBatch>? items,
    String? nextCursor,
    bool? hasMore,
    bool? isLoading,
    String? error,
  }) {
    return StockBatchesState(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [items, nextCursor, hasMore, isLoading, error];
}

class StockBatchesInitial extends StockBatchesState {}

class StockAdjustmentsState extends Equatable {
  final List<StockAdjustment> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final String? error;

  const StockAdjustmentsState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoading = false,
    this.error,
  });

  StockAdjustmentsState copyWith({
    List<StockAdjustment>? items,
    String? nextCursor,
    bool? hasMore,
    bool? isLoading,
    String? error,
  }) {
    return StockAdjustmentsState(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [items, nextCursor, hasMore, isLoading, error];
}

class StockAdjustmentsInitial extends StockAdjustmentsState {}