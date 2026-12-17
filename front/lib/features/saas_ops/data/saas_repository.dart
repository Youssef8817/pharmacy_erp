import 'package:front/core/api_client_interface.dart';
import 'package:front/core/json_helpers.dart';

/// Map-based repository for the SaaS v2 sections (dashboard, pharmacies,
/// cashbox/shifts, financials, returns, stocktakes, users/settings,
/// reports v2). Responses are returned as decoded maps/lists because
/// these are aggregate read-models owned by the backend; money fields
/// arrive as decimal strings and are parsed at the widget boundary via
/// the shared json helpers.
class SaasRepository {
  final ApiClientInterface _api;

  SaasRepository(this._api);

  Map<String, dynamic> _map(dynamic data) => bodyMap(data);

  List<Map<String, dynamic>> _list(dynamic data) {
    final map = asMap(data);
    final raw = map['data'] is List ? map['data'] : data;
    if (raw is List) {
      return raw.whereType<Map<String, dynamic>>().toList(growable: false);
    }
    return const [];
  }

  Map<String, dynamic> _periodQuery(String period, String? from, String? to) =>
      {'period': period, 'from': ?from, 'to': ?to};

  // ---------- Dashboard / owner workspace ----------
  Future<Map<String, dynamic>> dashboard(
    String period, {
    String? from,
    String? to,
  }) async {
    final res = await _api.get(
      '/v1/dashboard',
      queryParameters: _periodQuery(period, from, to),
    );
    return _map(res.data);
  }

  Future<Map<String, dynamic>> ownerWorkspace(String period) async {
    final res = await _api.get(
      '/v1/owner/workspace',
      queryParameters: {'period': period},
    );
    return _map(res.data);
  }

  // ---------- Pharmacies ----------
  Future<List<Map<String, dynamic>>> pharmacies({
    String? status,
    String? q,
  }) async {
    final res = await _api.get(
      '/v1/pharmacies',
      queryParameters: {'status': ?status, 'q': ?q},
    );
    return _list(res.data);
  }

  Future<Map<String, dynamic>> createPharmacy(Map<String, dynamic> data) async {
    final res = await _api.post('/v1/pharmacies', data: data);
    return _map(res.data);
  }

  Future<Map<String, dynamic>> updatePharmacy(
    int id,
    Map<String, dynamic> data,
  ) async {
    final res = await _api.put('/v1/pharmacies/$id', data: data);
    return _map(res.data);
  }

  Future<Map<String, dynamic>> pharmacyDetail(int id) async {
    final res = await _api.get('/v1/pharmacies/$id');
    return _map(res.data);
  }

  // ---------- Users ----------
  Future<List<Map<String, dynamic>>> users() async {
    final res = await _api.get('/v1/users');
    return _list(res.data);
  }

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> data) async {
    final res = await _api.post('/v1/users', data: data);
    return _map(res.data);
  }

  Future<Map<String, dynamic>> updateUser(
    int id,
    Map<String, dynamic> data,
  ) async {
    final res = await _api.put('/v1/users/$id', data: data);
    return _map(res.data);
  }

  Future<void> suspendUser(int id) async {
    await _api.delete('/v1/users/$id');
  }

  // ---------- Cashbox & shifts ----------
  Future<Map<String, dynamic>> cashbox() async {
    final res = await _api.get('/v1/cashbox');
    return _map(res.data);
  }

  Future<Map<String, dynamic>?> currentShift() async {
    final res = await _api.get('/v1/shifts/current');
    final data = res.data;
    if (data == null || (data is Map && data.isEmpty)) return null;
    return _map(data);
  }

  Future<List<Map<String, dynamic>>> shifts() async {
    final res = await _api.get('/v1/shifts');
    return _list(res.data);
  }

  Future<Map<String, dynamic>> openShift(double opening, String? notes) async {
    final res = await _api.post(
      '/v1/shifts/open',
      data: {
        'opening_balance': opening,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
    return _map(res.data);
  }

  Future<Map<String, dynamic>> closeShift(
    int id,
    double actualCash,
    String? notes,
  ) async {
    final res = await _api.post(
      '/v1/shifts/$id/close',
      data: {
        'actual_cash': actualCash,
        if (notes != null && notes.isNotEmpty) 'close_notes': notes,
      },
    );
    return _map(res.data);
  }

  Future<void> manualMovement(String type, double amount, String? notes) async {
    await _api.post(
      '/v1/cashbox/manual-movement',
      data: {
        'type': type,
        'amount': amount,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
  }

  // ---------- Financials ----------
  Future<Map<String, dynamic>> financialSummary(String period) async {
    final res = await _api.get(
      '/v1/financials/summary',
      queryParameters: {'period': period},
    );
    return _map(res.data);
  }

  Future<List<Map<String, dynamic>>> cashStatement(
    String period,
    String? type,
  ) async {
    final res = await _api.get(
      '/v1/financials/statement',
      queryParameters: {
        'period': period,
        if (type != null && type.isNotEmpty) 'type': type,
      },
    );
    return _list(res.data);
  }

  Future<List<Map<String, dynamic>>> expenses() async {
    final res = await _api.get('/v1/expenses');
    return _list(res.data);
  }

  Future<Map<String, dynamic>> createExpense(Map<String, dynamic> data) async {
    final res = await _api.post('/v1/expenses', data: data);
    return _map(res.data);
  }

  // ---------- Suppliers & payments ----------
  Future<List<Map<String, dynamic>>> suppliers() async {
    final res = await _api.get('/v1/suppliers');
    return _list(res.data);
  }

  Future<Map<String, dynamic>> createSupplier(Map<String, dynamic> data) async {
    final res = await _api.post('/v1/suppliers', data: data);
    return _map(res.data);
  }

  Future<Map<String, dynamic>> supplierStatement(int id) async {
    final res = await _api.get('/v1/suppliers/$id/statement');
    return _map(res.data);
  }

  Future<Map<String, dynamic>> createSupplierPayment(
    Map<String, dynamic> data,
  ) async {
    final res = await _api.post('/v1/supplier-payments', data: data);
    return _map(res.data);
  }

  // ---------- Purchases ----------
  Future<List<Map<String, dynamic>>> purchases() async {
    final res = await _api.get('/v1/purchases');
    return _list(res.data);
  }

  Future<Map<String, dynamic>> purchaseDetail(int id) async {
    final res = await _api.get('/v1/purchases/$id');
    return _map(res.data);
  }

  Future<Map<String, dynamic>> createPurchase(Map<String, dynamic> data) async {
    final res = await _api.post('/v1/purchases', data: data);
    return _map(res.data);
  }

  // ---------- Products ----------
  Future<List<Map<String, dynamic>>> products({
    String? q,
    String? category,
    bool? isLocal,
    bool central = false,
  }) async {
    final res = await _api.get(
      central ? '/v1/drugs/central-catalog' : '/v1/drugs',
      queryParameters: {
        if (q != null && q.isNotEmpty) 'q': q,
        if (category != null && category.isNotEmpty) 'category': category,
        if (isLocal != null) 'is_local': isLocal ? '1' : '0',
      },
    );
    return _list(res.data);
  }

  Future<Map<String, dynamic>> drugDetail(int id) async {
    final res = await _api.get('/v1/drugs/$id');
    return _map(res.data);
  }

  Future<Map<String, dynamic>> createDrug(Map<String, dynamic> data) async {
    final res = await _api.post('/v1/drugs', data: data);
    return _map(res.data);
  }

  Future<Map<String, dynamic>> updateDrug(
    int id,
    Map<String, dynamic> data,
  ) async {
    final res = await _api.put('/v1/drugs/$id', data: data);
    return _map(res.data);
  }

  Future<void> deleteDrug(int id) async {
    await _api.delete('/v1/drugs/$id');
  }

  Future<String> exportCsv(String path) async {
    final res = await _api.get(path, headers: {'Accept': 'text/csv'});
    return res.data?.toString() ?? '';
  }

  // ---------- Inventory ----------
  Future<Map<String, dynamic>> stockOverview() async {
    final res = await _api.get('/v1/stock/overview');
    return _map(res.data);
  }

  Future<List<Map<String, dynamic>>> stockBatches() async {
    final res = await _api.get('/v1/stock/batches');
    return _list(res.data);
  }

  Future<List<Map<String, dynamic>>> stockMovements() async {
    final res = await _api.get('/v1/stock/movements');
    return _list(res.data);
  }

  Future<Map<String, dynamic>> receiveStock(Map<String, dynamic> data) async {
    final res = await _api.post('/v1/stock/receive', data: data);
    return _map(res.data);
  }

  Future<void> adjustStock(Map<String, dynamic> data) async {
    await _api.post('/v1/stock/adjust', data: data);
  }

  // ---------- Sales log ----------
  Future<List<Map<String, dynamic>>> sales(String period, {String? q}) async {
    final res = await _api.get(
      '/v1/sales',
      queryParameters: {
        'period': period,
        if (q != null && q.isNotEmpty) 'q': q,
      },
    );
    return _list(res.data);
  }

  Future<Map<String, dynamic>> saleDetail(int id) async {
    final res = await _api.get('/v1/sales/$id');
    return _map(res.data);
  }

  // ---------- Returns ----------
  Future<List<Map<String, dynamic>>> customerReturns() async {
    final res = await _api.get('/v1/returns/customer');
    return _list(res.data);
  }

  Future<Map<String, dynamic>> createCustomerReturn(
    Map<String, dynamic> data,
  ) async {
    final res = await _api.post('/v1/returns/customer', data: data);
    return _map(res.data);
  }

  Future<List<Map<String, dynamic>>> supplierReturns() async {
    final res = await _api.get('/v1/returns/supplier');
    return _list(res.data);
  }

  Future<Map<String, dynamic>> createSupplierReturn(
    Map<String, dynamic> data,
  ) async {
    final res = await _api.post('/v1/returns/supplier', data: data);
    return _map(res.data);
  }

  // ---------- Stocktaking ----------
  Future<List<Map<String, dynamic>>> stocktakes() async {
    final res = await _api.get('/v1/stocktakes');
    return _list(res.data);
  }

  Future<Map<String, dynamic>> createStocktake(
    Map<String, dynamic> data,
  ) async {
    final res = await _api.post('/v1/stocktakes', data: data);
    return _map(res.data);
  }

  Future<Map<String, dynamic>> stocktakeDetail(int id) async {
    final res = await _api.get('/v1/stocktakes/$id');
    return _map(res.data);
  }

  Future<Map<String, dynamic>> recordStocktake(
    int id,
    List<Map<String, dynamic>> items,
  ) async {
    final res = await _api.post(
      '/v1/stocktakes/$id/record',
      data: {'items': items},
    );
    return _map(res.data);
  }

  Future<Map<String, dynamic>> approveStocktake(int id) async {
    final res = await _api.post('/v1/stocktakes/$id/approve', data: {});
    return _map(res.data);
  }

  Future<Map<String, dynamic>> cancelStocktake(int id) async {
    final res = await _api.post('/v1/stocktakes/$id/cancel', data: {});
    return _map(res.data);
  }

  // ---------- Reports v2 ----------
  Future<Map<String, dynamic>> report(
    String kind, {
    String period = '30d',
    int? days,
    String? status,
  }) async {
    final res = await _api.get(
      '/v1/reports/$kind',
      queryParameters: {
        'period': period,
        'days': ?days,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    return _map(res.data);
  }

  // ---------- Settings ----------
  Future<Map<String, dynamic>> settings() async {
    final res = await _api.get('/v1/settings');
    return _map(res.data);
  }

  Future<Map<String, dynamic>> updateSettings(Map<String, dynamic> data) async {
    final res = await _api.put('/v1/settings', data: data);
    return _map(res.data);
  }

  Future<List<Map<String, dynamic>>> activityLogs() async {
    final res = await _api.get('/v1/settings/activity-logs');
    return _list(res.data);
  }
}
