import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../features/catalog/data/repositories/availability_repository.dart';
import '../../../core/providers.dart';

class DeltaSync {
  final AvailabilityRepository repo;
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  DeltaSync(this.repo);
  Future<void> runOnce() async {
    String? cursor = await storage.read(key: 'avail_cursor');
    while (true) {
      final r = await repo.changes(cursor: cursor);
      // apply changes (placeholder)
      cursor = r.nextCursor;
      if (cursor != null) await storage.write(key: 'avail_cursor', value: cursor);
      if (!r.hasMore) break;
    }
  }
}
