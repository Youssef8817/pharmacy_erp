import 'package:front/core/api_client_interface.dart';
import '../models/purchase.dart';

class PurchaseRepository {
  final ApiClientInterface apiClient;
  PurchaseRepository(this.apiClient);

  Future<PaginatedPurchaseResponse> list({String? cursor, String? status}) async {
    final res = await apiClient.get('/api/v1/purchases', queryParameters: {if (cursor != null) 'cursor': cursor, if (status != null) 'status': status});
    return PaginatedPurchaseResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Purchase> getById(int id) async {
    final res = await apiClient.get('/api/v1/purchases/$id');
    return Purchase.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Purchase> create(CreatePurchaseRequest request) async {
    final res = await apiClient.post('/api/v1/purchases', data: request.toJson());
    return Purchase.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Purchase> receive(int id, ReceivePurchaseRequest request) async {
    final res = await apiClient.post('/api/v1/purchases/$id/receive', data: request.toJson());
    return Purchase.fromJson(res.data as Map<String, dynamic>);
  }
}