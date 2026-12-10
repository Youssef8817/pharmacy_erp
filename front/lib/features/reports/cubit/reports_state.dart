import 'package:equatable/equatable.dart';
import 'package:front/features/reports/data/models/report.dart';

abstract class ReportsState extends Equatable {
  const ReportsState();

  @override
  List<Object?> get props => [];
}

class ReportsInitial extends ReportsState {}

class ReportsLoading extends ReportsState {}

class ReportsLoaded extends ReportsState {
  final SalesSummary? salesSummary;
  final List<ItemMovement> itemMovement;
  final List<ExpiryReportItem> expiryReport;
  final List<LowStockItem> lowStock;
  final ZReport? zReport;

  const ReportsLoaded({
    this.salesSummary,
    this.itemMovement = const [],
    this.expiryReport = const [],
    this.lowStock = const [],
    this.zReport,
  });

  @override
  List<Object?> get props => [salesSummary, itemMovement, expiryReport, lowStock, zReport];
}

class ReportsError extends ReportsState {
  final String message;

  const ReportsError(this.message);

  @override
  List<Object?> get props => [message];
}