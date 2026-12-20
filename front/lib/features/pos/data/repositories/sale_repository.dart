import 'package:front/core/api_client_interface.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/features/pos/data/models/sale.dart';

class SaleRepository {
  final ApiClientInterface _api;

  SaleRepository(this._api);

  /// `POST /v1/sales` — server picks FEFO batches and prices from the
  /// drug catalog; insufficient stock surfaces as a 422 validation error.
  Future<Sale> create(CreateSaleRequest request) async {
    final res = await _api.post('/v1/sales', data: request.toJson());
    return Sale.fromJson(bodyMap(res.data));
  }

  /// `GET /v1/sales/{id}/return` — restocks every line of the sale.
  Future<void> returnSale(int id) async {
    await _api.post('/v1/sales/$id/return');
  }

  /// `GET /v1/sales?page=` — sales registry. Items are eager-loaded with
  /// their drug names, so an invoice preview needs no second request.
  /// Supports `q` (search by invoice id), `from`/`to` (date range, ISO
  /// dates), and `payment_method` filters.
  Future<SalePage> list({
    int page = 1,
    String? query,
    String? from,
    String? to,
    String? paymentMethod,
  }) async {
    final res = await _api.get(
      '/v1/sales',
      queryParameters: {
        'page': page,
        'period': 'custom',
        if (query != null && query.isNotEmpty) 'q': query,
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
        if (paymentMethod != null && paymentMethod.isNotEmpty)
          'payment_method': paymentMethod,
      },
    );
    return SalePage.fromJson(bodyMap(res.data));
  }

  /// `GET /v1/sales/{id}` — single invoice with items and drug names.
  Future<Sale> show(int id) async {
    final res = await _api.get('/v1/sales/$id');
    return Sale.fromJson(bodyMap(res.data));
  }
}