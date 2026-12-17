import 'package:front/core/api_client_interface.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/features/inventory/data/models/stock_batch.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/reports/data/models/report.dart';

/// Report endpoints return bare collections (no envelope) scoped to the
/// caller's pharmacy. There is no Z-report/sales-summary endpoint.
class ReportRepository {
  final ApiClientInterface _api;

  ReportRepository(this._api);

  Future<List<Sale>> salesToday() async {
    final res = await _api.get('/v1/reports/sales-today');
    return asList(res.data, Sale.fromJson);
  }

  Future<List<Sale>> salesMonth() async {
    final res = await _api.get('/v1/reports/sales-month');
    return asList(res.data, Sale.fromJson);
  }

  Future<List<LowStockItem>> lowStock() async {
    final res = await _api.get('/v1/reports/low-stock');
    return asList(res.data, LowStockItem.fromJson);
  }

  Future<List<StockBatch>> nearExpiry() async {
    final res = await _api.get('/v1/reports/near-expiry');
    return asList(res.data, StockBatch.fromJson);
  }

  Future<List<TopSellingItem>> topSelling() async {
    final res = await _api.get('/v1/reports/top-selling');
    return asList(res.data, TopSellingItem.fromJson);
  }

  Future<List<StockMovement>> itemMovement(int drugId) async {
    final res = await _api.get('/v1/reports/item-movement/$drugId');
    return asList(res.data, StockMovement.fromJson);
  }
}
