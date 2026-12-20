import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/pos/data/repositories/sale_repository.dart';

enum InvoiceListStatus { initial, loading, loaded, loadingMore, error }

class InvoiceListState extends Equatable {
  final List<Sale> sales;
  final int page;
  final int? lastPage;
  final int? total;
  final InvoiceListStatus status;
  final String? error;
  final String query;
  final bool isLoadingMore;

  const InvoiceListState({
    this.sales = const [],
    this.page = 1,
    this.lastPage,
    this.total,
    this.status = InvoiceListStatus.initial,
    this.error,
    this.query = '',
    this.isLoadingMore = false,
  });

  bool get hasMore => lastPage == null || page < lastPage!;

  InvoiceListState copyWith({
    List<Sale>? sales,
    int? page,
    int? lastPage,
    int? total,
    InvoiceListStatus? status,
    String? error,
    String? query,
    bool? isLoadingMore,
    bool clearError = false,
  }) {
    return InvoiceListState(
      sales: sales ?? this.sales,
      page: page ?? this.page,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      status: status ?? this.status,
      error: clearError ? null : (error ?? this.error),
      query: query ?? this.query,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props =>
      [sales, page, lastPage, total, status, error, query, isLoadingMore];
}

class InvoiceListCubit extends Cubit<InvoiceListState> {
  final SaleRepository _repository;

  InvoiceListCubit(this._repository) : super(const InvoiceListState());

  Future<void> load({String query = ''}) async {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: InvoiceListStatus.loading,
        error: null,
        isLoadingMore: false,
        query: query,
      ),
    );
    try {
      final page = await _repository.list(query: query);
      if (isClosed) return;
      emit(
        InvoiceListState(
          sales: page.items,
          page: page.currentPage,
          lastPage: page.lastPage,
          total: page.total,
          status: InvoiceListStatus.loaded,
          query: query,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: InvoiceListStatus.error,
          error: userMessageOf(e),
          clearError: false,
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (isClosed ||
        state.status == InvoiceListStatus.loading ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true, clearError: true));
    try {
      final next = await _repository.list(
        page: state.page + 1,
        query: state.query,
      );
      if (isClosed) return;
      emit(
        InvoiceListState(
          sales: [...state.sales, ...next.items],
          page: next.currentPage,
          lastPage: next.lastPage,
          total: next.total ?? state.total,
          status: InvoiceListStatus.loaded,
          query: state.query,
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

enum InvoiceDetailsStatus { initial, loading, loaded, error }

class InvoiceDetailsState extends Equatable {
  final InvoiceDetailsStatus status;
  final Sale? sale;
  final String? error;

  const InvoiceDetailsState({
    this.status = InvoiceDetailsStatus.initial,
    this.sale,
    this.error,
  });

  InvoiceDetailsState copyWith({
    InvoiceDetailsStatus? status,
    Sale? sale,
    String? error,
    bool clearError = false,
  }) {
    return InvoiceDetailsState(
      status: status ?? this.status,
      sale: sale ?? this.sale,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [status, sale, error];
}

class InvoiceDetailsCubit extends Cubit<InvoiceDetailsState> {
  final SaleRepository _repository;

  InvoiceDetailsCubit(this._repository) : super(const InvoiceDetailsState());

  Future<void> load(int saleId) async {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: InvoiceDetailsStatus.loading,
        clearError: true,
      ),
    );
    try {
      final sale = await _repository.show(saleId);
      if (isClosed) return;
      emit(
        InvoiceDetailsState(
          status: InvoiceDetailsStatus.loaded,
          sale: sale,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        InvoiceDetailsState(
          status: InvoiceDetailsStatus.error,
          error: userMessageOf(e),
        ),
      );
    }
  }
}