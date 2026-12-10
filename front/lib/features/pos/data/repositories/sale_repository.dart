import 'package:front/core/api_client_interface.dart';
import '../models/sale.dart';

class SaleRepository {
  final ApiClientInterface apiClient;
  SaleRepository(this.apiClient);

  Future<PaginatedSaleResponse> list({String? cursor, String? startDate, String? endDate}) async {
    final query = <String, dynamic>{if (cursor != null) 'cursor': cursor, if (startDate != null) 'start_date': startDate, if (endDate != null) 'end_date': endDate};
    final res = await apiClient.get('/api/v1/sales', queryParameters: query);
    return PaginatedSaleResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Sale> getById(int id) async {
    final res = await apiClient.get('/api/v1/sales/$id');
    return Sale.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Sale> create(CreateSaleRequest request) async {
    final res = await apiClient.post('/api/v1/sales', data: request.toJson());
    return Sale.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Sale> voidSale(int id) async {
    final res = await apiClient.post('/api/v1/sales/$id/void');
    return Sale.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Sale> refund(int id, {int? qty, String? reason}) async {
    final res = await apiClient.post('/api/v1/sales/$id/refund', data: {if (qty != null) 'qty': qty, if (reason != null) 'reason': reason});
    return Sale.fromJson(res.data as Map<String, dynamic>);
  }
}