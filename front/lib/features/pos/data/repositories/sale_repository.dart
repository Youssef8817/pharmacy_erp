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

  /// `POST /v1/sales/{id}/return` — restocks every line of the sale.
  Future<void> returnSale(int id) async {
    await _api.post('/v1/sales/$id/return');
  }
}
