import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/reports/data/repositories/report_repository.dart';

import 'reports_state.dart';

/// Each loader updates only its own section via [ReportsState.copyWith];
/// no loader emits a bare loading state that would discard other sections.
class ReportsCubit extends Cubit<ReportsState> {
  final ReportRepository _repository;

  ReportsCubit(this._repository) : super(const ReportsState());

  Future<void> _run(Future<ReportsState> Function() task) async {
    if (!isClosed) emit(state.copyWith(isLoading: true, error: null));
    try {
      final next = await task();
      if (!isClosed) emit(next.copyWith(isLoading: false, error: null));
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, error: userMessageOf(e)));
      }
    }
  }

  Future<void> loadSalesToday() => _run(
    () async => state.copyWith(salesToday: await _repository.salesToday()),
  );

  Future<void> loadSalesMonth() => _run(
    () async => state.copyWith(salesMonth: await _repository.salesMonth()),
  );

  Future<void> loadLowStock() =>
      _run(() async => state.copyWith(lowStock: await _repository.lowStock()));

  Future<void> loadNearExpiry() => _run(
    () async => state.copyWith(nearExpiry: await _repository.nearExpiry()),
  );

  Future<void> loadTopSelling() => _run(
    () async => state.copyWith(topSelling: await _repository.topSelling()),
  );

  Future<void> loadItemMovement(int drugId) => _run(
    () async =>
        state.copyWith(movements: await _repository.itemMovement(drugId)),
  );

  Future<void> loadAll() async {
    if (!isClosed) emit(state.copyWith(isLoading: true, error: null));
    try {
      final (today, month, low, near, top) = await (
        _repository.salesToday(),
        _repository.salesMonth(),
        _repository.lowStock(),
        _repository.nearExpiry(),
        _repository.topSelling(),
      ).wait;
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          salesToday: today,
          salesMonth: month,
          lowStock: low,
          nearExpiry: near,
          topSelling: top,
          error: null,
        ),
      );
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, error: userMessageOf(e)));
      }
    }
  }
}
