import 'package:front/core/api_client_interface.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/features/inventory/data/models/purchase.dart';

class PurchaseRepository {
  final ApiClientInterface _api;

  PurchaseRepository(this._api);

  /// `POST /v1/purchases` — creates the invoice and its stock batches.
  Future<Purchase> create(CreatePurchaseRequest request) async {
    final res = await _api.post('/v1/purchases', data: request.toJson());
    return Purchase.fromJson(bodyMap(res.data));
  }
}
