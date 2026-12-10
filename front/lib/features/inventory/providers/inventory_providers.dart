import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../core/providers.dart';
import '../data/models/purchase.dart';
import '../data/models/stock_batch.dart';
import '../data/models/stock_adjustment.dart';
import '../data/repositories/purchase_repository.dart';
import '../data/repositories/stock_batch_repository.dart';
import '../data/repositories/stock_adjustment_repository.dart';

// ignore_for_file: extends_non_class, undefined_function, undefined_identifier, extra_positional_arguments

class PurchasesState {
  final List<Purchase> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final String? error;

  PurchasesState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoading = false,
    this.error,
  });

  PurchasesState copyWith({
    List<Purchase>? items,
    String? nextCursor,
    bool? hasMore,
    bool? isLoading,
    String? error,
  }) {
    return PurchasesState(
      items: items ?? this.items,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class StockBatchesState {
  final List<StockBatch> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final String? error;

  StockBatchesState({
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
}

class StockAdjustmentsState {
  final List<StockAdjustment> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final String? error;

  StockAdjustmentsState({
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
}

class PurchasesNotifier extends StateNotifier<PurchasesState> {
  final PurchaseRepository _repository;

  PurchasesNotifier(this._repository) : super(PurchasesState());

  Future<void> load({bool refresh = false, String? status}) async {
    if (refresh) {
      state = state.copyWith(items: [], nextCursor: null, hasMore: true);
    }
    if (!state.hasMore && !refresh) return;
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.list(cursor: refresh ? null : state.nextCursor, status: status);
      state = state.copyWith(
        items: refresh ? response.items : [...state.items, ...response.items],
        nextCursor: response.nextCursor,
        hasMore: response.hasMore,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<Purchase> create(CreatePurchaseRequest request) async {
    return _repository.create(request);
  }

  Future<Purchase> receive(int id, ReceivePurchaseRequest request) async {
    return _repository.receive(id, request);
  }
}

class StockBatchesNotifier extends StateNotifier<StockBatchesState> {
  final StockBatchRepository _repository;

  StockBatchesNotifier(this._repository) : super(StockBatchesState());

  Future<void> load({bool refresh = false, int? drugId}) async {
    if (refresh) {
      state = state.copyWith(items: [], nextCursor: null, hasMore: true);
    }
    if (!state.hasMore && !refresh) return;
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.list(cursor: refresh ? null : state.nextCursor, drugId: drugId);
      state = state.copyWith(
        items: refresh ? response.items : [...state.items, ...response.items],
        nextCursor: response.nextCursor,
        hasMore: response.hasMore,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<FefoPickResponse> fefoPick(int drugId, int qty) async {
    return _repository.fefoPick(FefoPickRequest(drugId: drugId, qty: qty));
  }
}

class StockAdjustmentsNotifier extends StateNotifier<StockAdjustmentsState> {
  final StockAdjustmentRepository _repository;

  StockAdjustmentsNotifier(this._repository) : super(StockAdjustmentsState());

  Future<void> load({bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(items: [], nextCursor: null, hasMore: true);
    }
    if (!state.hasMore && !refresh) return;
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.list(cursor: refresh ? null : state.nextCursor);
      state = state.copyWith(
        items: refresh ? response.items : [...state.items, ...response.items],
        nextCursor: response.nextCursor,
        hasMore: response.hasMore,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<StockAdjustment> create(CreateStockAdjustmentRequest request) async {
    return _repository.create(request);
  }
}

final purchasesProvider = StateNotifierProvider<PurchasesNotifier, PurchasesState>((ref) {
  return PurchasesNotifier(ref.watch(purchaseRepositoryProvider));
});

final stockBatchesProvider = StateNotifierProvider<StockBatchesNotifier, StockBatchesState>((ref) {
  return StockBatchesNotifier(ref.watch(stockBatchRepositoryProvider));
});

final stockAdjustmentsProvider = StateNotifierProvider<StockAdjustmentsNotifier, StockAdjustmentsState>((ref) {
  return StockAdjustmentsNotifier(ref.watch(stockAdjustmentRepositoryProvider));
});