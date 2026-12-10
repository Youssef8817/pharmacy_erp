import 'package:front/core/api_client_interface.dart';
import '../models/report.dart';

class ReportRepository {
  final ApiClientInterface apiClient;
  ReportRepository(this.apiClient);

  Future<SalesSummary> salesSummary({required String period, String? startDate, String? endDate}) async {
    final query = <String, dynamic>{'period': period, if (startDate != null) 'start_date': startDate, if (endDate != null) 'end_date': endDate};
    final res = await apiClient.get('/api/v1/reports/sales-summary', queryParameters: query);
    return SalesSummary.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<ItemMovement>> itemMovement({String? startDate, String? endDate}) async {
    final query = <String, dynamic>{if (startDate != null) 'start_date': startDate, if (endDate != null) 'end_date': endDate};
    final res = await apiClient.get('/api/v1/reports/item-movement', queryParameters: query);
    return (res.data as List).map((e) => ItemMovement.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<ExpiryReportItem>> expiryReport({int days = 90}) async {
    final res = await apiClient.get('/api/v1/reports/expiry', queryParameters: {'days': days});
    return (res.data as List).map((e) => ExpiryReportItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<LowStockItem>> lowStock() async {
    final res = await apiClient.get('/api/v1/reports/low-stock');
    return (res.data as List).map((e) => LowStockItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ZReport> zReport({required String date}) async {
    final res = await apiClient.get('/api/v1/reports/z-report', queryParameters: {'date': date});
    return ZReport.fromJson(res.data as Map<String, dynamic>);
  }
}