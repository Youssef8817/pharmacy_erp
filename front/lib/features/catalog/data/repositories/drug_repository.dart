import 'package:dio/dio.dart';
import '../models/drug.dart';

class DrugRepository {
  final Dio dio;
  DrugRepository(this.dio);
  Future<({List<Drug> items, String? nextCursor, bool hasMore})> list({String? cursor}) async {
    final res = await dio.get('/public/v1/drugs', queryParameters: {if (cursor != null) 'cursor': cursor});
    final data = res.data as Map<String, dynamic>;
    final items = (data['items'] as List).map((e) => Drug.fromJson(e)).toList();
    return (items: items, nextCursor: data['next_cursor']?.toString(), hasMore: data['has_more'] == true);
  }
}
