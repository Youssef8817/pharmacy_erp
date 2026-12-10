import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../core/providers.dart';
import '../data/models/report.dart';
import '../data/repositories/report_repository.dart';

// ignore_for_file: extends_non_class, undefined_function, undefined_identifier, extra_positional_arguments

class ReportsState {
  final SalesSummary? salesSummary;
  final List<ItemMovement> itemMovement;
  final List<ExpiryReportItem> expiryReport;
  final List<LowStockItem> lowStock;
  final ZReport? zReport;
  final bool isLoading;
  final String? error;

  ReportsState({
    this.salesSummary,
    this.itemMovement = const [],
    this.expiryReport = const [],
    this.lowStock = const [],
    this.zReport,
    this.isLoading = false,
    this.error,
  });

  ReportsState copyWith({
    SalesSummary? salesSummary,
    List<ItemMovement>? itemMovement,
    List<ExpiryReportItem>? expiryReport,
    List<LowStockItem>? lowStock,
    ZReport? zReport,
    bool? isLoading,
    String? error,
  }) {
    return ReportsState(
      salesSummary: salesSummary ?? this.salesSummary,
      itemMovement: itemMovement ?? this.itemMovement,
      expiryReport: expiryReport ?? this.expiryReport,
      lowStock: lowStock ?? this.lowStock,
      zReport: zReport ?? this.zReport,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class ReportsNotifier extends StateNotifier<ReportsState> {
  final ReportRepository _repository;

  ReportsNotifier(this._repository) : super(ReportsState());

  Future<void> loadSalesSummary({required String period, String? startDate, String? endDate}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final summary = await _repository.salesSummary(period: period, startDate: startDate, endDate: endDate);
      state = state.copyWith(salesSummary: summary, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadItemMovement({String? startDate, String? endDate}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final movement = await _repository.itemMovement(startDate: startDate, endDate: endDate);
      state = state.copyWith(itemMovement: movement, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadExpiryReport({int days = 90}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final expiry = await _repository.expiryReport(days: days);
      state = state.copyWith(expiryReport: expiry, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadLowStock() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final lowStock = await _repository.lowStock();
      state = state.copyWith(lowStock: lowStock, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadZReport({required String date}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final zReport = await _repository.zReport(date: date);
      state = state.copyWith(zReport: zReport, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final reportsProvider = StateNotifierProvider<ReportsNotifier, ReportsState>((ref) {
  return ReportsNotifier(ref.watch(reportRepositoryProvider));
});