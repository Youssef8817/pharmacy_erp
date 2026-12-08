import 'package:dio/dio.dart';
import '../models/availability.dart';

class AvailabilityRepository {
  final Dio dio;
  AvailabilityRepository(this.dio);
  Future<({List<AvailabilityState> items, String? nextCursor, bool hasMore})> changes({String? cursor, int limit = 500}) async {
    final res = await dio.get('/public/v1/availability/changes', queryParameters: {if (cursor != null) 'cursor': cursor, 'limit': limit});
    final data = res.data as Map<String, dynamic>;
    final items = (data['items'] as List).map((e) => AvailabilityState.fromJson(e)).toList();
    return (items: items, nextCursor: data['next_cursor']?.toString(), hasMore: data['has_more'] == true);
  }
}
