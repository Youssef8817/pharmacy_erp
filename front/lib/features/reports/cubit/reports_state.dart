import 'package:equatable/equatable.dart';
import 'package:front/features/inventory/data/models/stock_batch.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/reports/data/models/report.dart';

/// Reports state: every section is independent and preserved across
/// loads (loading one section never wipes the others).
class ReportsState extends Equatable {
  final bool isLoading;
  final String? error;
  final List<Sale> salesToday;
  final List<Sale> salesMonth;
  final List<LowStockItem> lowStock;
  final List<StockBatch> nearExpiry;
  final List<TopSellingItem> topSelling;
  final List<StockMovement> movements;

  const ReportsState({
    this.isLoading = false,
    this.error,
    this.salesToday = const [],
    this.salesMonth = const [],
    this.lowStock = const [],
    this.nearExpiry = const [],
    this.topSelling = const [],
    this.movements = const [],
  });

  double get todayRevenue =>
      salesToday.fold(0, (sum, sale) => sum + sale.total);

  double get monthRevenue =>
      salesMonth.fold(0, (sum, sale) => sum + sale.total);

  ReportsState copyWith({
    bool? isLoading,
    Object? error = _unset,
    List<Sale>? salesToday,
    List<Sale>? salesMonth,
    List<LowStockItem>? lowStock,
    List<StockBatch>? nearExpiry,
    List<TopSellingItem>? topSelling,
    List<StockMovement>? movements,
  }) {
    return ReportsState(
      isLoading: isLoading ?? this.isLoading,
      error: identical(error, _unset) ? this.error : error as String?,
      salesToday: salesToday ?? this.salesToday,
      salesMonth: salesMonth ?? this.salesMonth,
      lowStock: lowStock ?? this.lowStock,
      nearExpiry: nearExpiry ?? this.nearExpiry,
      topSelling: topSelling ?? this.topSelling,
      movements: movements ?? this.movements,
    );
  }

  static const Object _unset = Object();

  @override
  List<Object?> get props => [
    isLoading,
    error,
    salesToday,
    salesMonth,
    lowStock,
    nearExpiry,
    topSelling,
    movements,
  ];
}
