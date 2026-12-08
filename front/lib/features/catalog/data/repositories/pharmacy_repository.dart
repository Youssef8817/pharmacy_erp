import 'package:dio/dio.dart';
import '../models/pharmacy.dart';

class PharmacyRepository {
  final Dio dio;
  PharmacyRepository(this.dio);
  Future<({List<Pharmacy> items, String? nextCursor, bool hasMore})> list({String? cursor}) async {
    final res = await dio.get('/public/v1/pharmacies', queryParameters: {if (cursor != null) 'cursor': cursor});
    final data = res.data as Map<String, dynamic>;
    final items = (data['items'] as List).map((e) => Pharmacy.fromJson(e)).toList();
    return (items: items, nextCursor: data['next_cursor']?.toString(), hasMore: data['has_more'] == true);
  }
}
