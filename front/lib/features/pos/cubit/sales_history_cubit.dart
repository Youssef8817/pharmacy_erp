import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/pos/data/repositories/sale_repository.dart';

enum SalesHistoryStatus { initial, loading, loaded, loadingMore, error }

class SalesHistoryState extends Equatable {
  final List<Sale> sales;
  final int page;
  final int? lastPage;
  final int? total;
  final SalesHistoryStatus status;
  final String? error;
  final String query;
  final String? from;
  final String? to;
  final String? paymentMethod;
  final bool isLoadingMore;

  const SalesHistoryState({
    this.sales = const [],
    this.page = 1,
    this.lastPage,
    this.total,
    this.status = SalesHistoryStatus.initial,
    this.error,
    this.query = '',
    this.from,
    this.to,
    this.paymentMethod,
    this.isLoadingMore = false,
  });

  bool get hasMore => lastPage == null || page < lastPage!;

  bool get hasFilters =>
      query.isNotEmpty ||
      (from != null && from!.isNotEmpty) ||
      (to != null && to!.isNotEmpty) ||
      (paymentMethod != null && paymentMethod!.isNotEmpty);

  SalesHistoryState copyWith({
    List<Sale>? sales,
    int? page,
    int? lastPage,
    int? total,
    SalesHistoryStatus? status,
    String? error,
    String? query,
    String? from,
    String? to,
    String? paymentMethod,
    bool? isLoadingMore,
    bool clearError = false,
  }) {
    return SalesHistoryState(
      sales: sales ?? this.sales,
      page: page ?? this.page,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      status: status ?? this.status,
      error: clearError ? null : (error ?? this.error),
      query: query ?? this.query,
      from: from ?? this.from,
      to: to ?? this.to,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props =>
      [sales, page, lastPage, total, status, error, query, from, to, paymentMethod, isLoadingMore];
}

class SalesHistoryCubit extends Cubit<SalesHistoryState> {
  final SaleRepository _repository;

  SalesHistoryCubit(this._repository) : super(const SalesHistoryState());

  Future<void> load({
    String query = '',
    String? from,
    String? to,
    String? paymentMethod,
  }) async {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: SalesHistoryStatus.loading,
        error: null,
        isLoadingMore: false,
        query: query,
        from: from,
        to: to,
        paymentMethod: paymentMethod,
      ),
    );
    try {
      final page = await _repository.list(
        page: 1,
        query: query,
        from: from,
        to: to,
        paymentMethod: paymentMethod,
      );
      if (isClosed) return;
      emit(
        SalesHistoryState(
          sales: page.items,
          page: page.currentPage,
          lastPage: page.lastPage,
          total: page.total,
          status: SalesHistoryStatus.loaded,
          query: query,
          from: from,
          to: to,
          paymentMethod: paymentMethod,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SalesHistoryStatus.error,
          error: userMessageOf(e),
          clearError: false,
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (isClosed ||
        state.status == SalesHistoryStatus.loading ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true, clearError: true));
    try {
      final next = await _repository.list(
        page: state.page + 1,
        query: state.query,
        from: state.from,
        to: state.to,
        paymentMethod: state.paymentMethod,
      );
      if (isClosed) return;
      emit(
        SalesHistoryState(
          sales: [...state.sales, ...next.items],
          page: next.currentPage,
          lastPage: next.lastPage,
          total: next.total ?? state.total,
          status: SalesHistoryStatus.loaded,
          query: state.query,
          from: state.from,
          to: state.to,
          paymentMethod: state.paymentMethod,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoadingMore: false,
          error: userMessageOf(e),
        ),
      );
    }
  }
}
