import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/reports/data/repositories/report_repository.dart';
import 'package:front/features/reports/data/models/report.dart';
import 'reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  final ReportRepository _reportRepository;

  ReportsCubit(this._reportRepository) : super(ReportsInitial());

  Future<void> loadSalesSummary({String period = 'daily', String? startDate, String? endDate}) async {
    emit(ReportsLoading());
    try {
      final summary = await _reportRepository.salesSummary(period: period, startDate: startDate, endDate: endDate);
      final currentState = state;
      if (currentState is ReportsLoaded) {
        emit(ReportsLoaded(
          salesSummary: summary,
          itemMovement: currentState.itemMovement,
          expiryReport: currentState.expiryReport,
          lowStock: currentState.lowStock,
          zReport: currentState.zReport,
        ));
      } else {
        emit(ReportsLoaded(salesSummary: summary));
      }
    } catch (e) {
      emit(ReportsError(e.toString()));
    }
  }

  Future<void> loadItemMovement({String? startDate, String? endDate}) async {
    emit(ReportsLoading());
    try {
      final items = await _reportRepository.itemMovement(startDate: startDate, endDate: endDate);
      final currentState = state;
      if (currentState is ReportsLoaded) {
        emit(ReportsLoaded(
          salesSummary: currentState.salesSummary,
          itemMovement: items,
          expiryReport: currentState.expiryReport,
          lowStock: currentState.lowStock,
          zReport: currentState.zReport,
        ));
      } else {
        emit(ReportsLoaded(itemMovement: items));
      }
    } catch (e) {
      emit(ReportsError(e.toString()));
    }
  }

  Future<void> loadExpiryReport({int days = 90}) async {
    emit(ReportsLoading());
    try {
      final items = await _reportRepository.expiryReport(days: days);
      final currentState = state;
      if (currentState is ReportsLoaded) {
        emit(ReportsLoaded(
          salesSummary: currentState.salesSummary,
          itemMovement: currentState.itemMovement,
          expiryReport: items,
          lowStock: currentState.lowStock,
          zReport: currentState.zReport,
        ));
      } else {
        emit(ReportsLoaded(expiryReport: items));
      }
    } catch (e) {
      emit(ReportsError(e.toString()));
    }
  }

  Future<void> loadLowStock() async {
    emit(ReportsLoading());
    try {
      final items = await _reportRepository.lowStock();
      final currentState = state;
      if (currentState is ReportsLoaded) {
        emit(ReportsLoaded(
          salesSummary: currentState.salesSummary,
          itemMovement: currentState.itemMovement,
          expiryReport: currentState.expiryReport,
          lowStock: items,
          zReport: currentState.zReport,
        ));
      } else {
        emit(ReportsLoaded(lowStock: items));
      }
    } catch (e) {
      emit(ReportsError(e.toString()));
    }
  }

  Future<void> loadZReport({required String date}) async {
    emit(ReportsLoading());
    try {
      final report = await _reportRepository.zReport(date: date);
      final currentState = state;
      if (currentState is ReportsLoaded) {
        emit(ReportsLoaded(
          salesSummary: currentState.salesSummary,
          itemMovement: currentState.itemMovement,
          expiryReport: currentState.expiryReport,
          lowStock: currentState.lowStock,
          zReport: report,
        ));
      } else {
        emit(ReportsLoaded(zReport: report));
      }
    } catch (e) {
      emit(ReportsError(e.toString()));
    }
  }

  Future<void> loadAll() async {
    emit(ReportsLoading());
    try {
      final results = await Future.wait([
        _reportRepository.salesSummary(period: 'daily'),
        _reportRepository.itemMovement(),
        _reportRepository.expiryReport(),
        _reportRepository.lowStock(),
        _reportRepository.zReport(date: DateTime.now().toIso8601String().split('T')[0]),
      ]);
      emit(ReportsLoaded(
        salesSummary: results[0] as SalesSummary?,
        itemMovement: results[1] as List<ItemMovement>,
        expiryReport: results[2] as List<ExpiryReportItem>,
        lowStock: results[3] as List<LowStockItem>,
        zReport: results[4] as ZReport?,
      ));
    } catch (e) {
      emit(ReportsError(e.toString()));
    }
  }
}