import 'package:hive_flutter/hive_flutter.dart';
import 'sync_state.dart';

@HiveType(typeId: 0)
class SyncStateHive {
  @HiveField(0)
  String? availabilityCursor;

  @HiveField(1)
  String? drugsCursor;

  @HiveField(2)
  String? pharmaciesCursor;

  @HiveField(3)
  String? availabilityCacheJson;

  @HiveField(4)
  String? drugsCacheJson;

  @HiveField(5)
  String? pharmaciesCacheJson;

  @HiveField(6)
  DateTime lastSyncTime;

  @HiveField(7)
  bool isSyncing;

  SyncStateHive({
    this.availabilityCursor,
    this.drugsCursor,
    this.pharmaciesCursor,
    this.availabilityCacheJson,
    this.drugsCacheJson,
    this.pharmaciesCacheJson,
    DateTime? lastSyncTime,
    this.isSyncing = false,
  }) : lastSyncTime = lastSyncTime ?? DateTime.fromMillisecondsSinceEpoch(0);

  SyncState toSyncState() {
    return SyncState(
      availabilityCursor: availabilityCursor,
      drugsCursor: drugsCursor,
      pharmaciesCursor: pharmaciesCursor,
      availabilityCacheJson: availabilityCacheJson,
      drugsCacheJson: drugsCacheJson,
      pharmaciesCacheJson: pharmaciesCacheJson,
      lastSyncTime: lastSyncTime,
      isSyncing: isSyncing,
    );
  }

  static SyncStateHive fromSyncState(SyncState state) {
    return SyncStateHive(
      availabilityCursor: state.availabilityCursor,
      drugsCursor: state.drugsCursor,
      pharmaciesCursor: state.pharmaciesCursor,
      availabilityCacheJson: state.availabilityCacheJson,
      drugsCacheJson: state.drugsCacheJson,
      pharmaciesCacheJson: state.pharmaciesCacheJson,
      lastSyncTime: state.lastSyncTime,
      isSyncing: state.isSyncing,
    );
  }
}

class SyncStateHiveAdapter extends TypeAdapter<SyncStateHive> {
  @override
  final int typeId = 0;

  @override
  SyncStateHive read(BinaryReader reader) {
    return SyncStateHive(
      availabilityCursor: reader.readString(),
      drugsCursor: reader.readString(),
      pharmaciesCursor: reader.readString(),
      availabilityCacheJson: reader.readString(),
      drugsCacheJson: reader.readString(),
      pharmaciesCacheJson: reader.readString(),
      lastSyncTime: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      isSyncing: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, SyncStateHive obj) {
    writer.writeString(obj.availabilityCursor ?? '');
    writer.writeString(obj.drugsCursor ?? '');
    writer.writeString(obj.pharmaciesCursor ?? '');
    writer.writeString(obj.availabilityCacheJson ?? '');
    writer.writeString(obj.drugsCacheJson ?? '');
    writer.writeString(obj.pharmaciesCacheJson ?? '');
    writer.writeInt(obj.lastSyncTime.millisecondsSinceEpoch);
    writer.writeBool(obj.isSyncing);
  }
}