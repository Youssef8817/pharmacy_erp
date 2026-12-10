import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';

@HiveType(typeId: 1)
class OfflineQueueItem {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String type; // 'sale', 'return', 'stock_receive', 'stock_adjust'

  @HiveField(2)
  final String payloadJson;

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  int retryCount;

  @HiveField(5)
  String? lastError;

  OfflineQueueItem({
    required this.id,
    required this.type,
    required this.payloadJson,
    required this.createdAt,
    this.retryCount = 0,
    this.lastError,
  });

  Map<String, dynamic> get payload => jsonDecode(payloadJson) as Map<String, dynamic>;

  OfflineQueueItem copyWith({
    String? id,
    String? type,
    String? payloadJson,
    DateTime? createdAt,
    int? retryCount,
    String? lastError,
  }) {
    return OfflineQueueItem(
      id: id ?? this.id,
      type: type ?? this.type,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
    );
  }
}

class OfflineQueueItemAdapter extends TypeAdapter<OfflineQueueItem> {
  @override
  final int typeId = 1;

  @override
  OfflineQueueItem read(BinaryReader reader) {
    return OfflineQueueItem(
      id: reader.readString(),
      type: reader.readString(),
      payloadJson: reader.readString(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      retryCount: reader.readInt(),
      lastError: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, OfflineQueueItem obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.type);
    writer.writeString(obj.payloadJson);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.retryCount);
    writer.writeString(obj.lastError ?? '');
  }
}

@HiveType(typeId: 2)
class OfflineQueue {
  @HiveField(0)
  final List<OfflineQueueItem> items;

  OfflineQueue({this.items = const []});

  OfflineQueue copyWith({List<OfflineQueueItem>? items}) {
    return OfflineQueue(items: items ?? this.items);
  }
}

class OfflineQueueAdapter extends TypeAdapter<OfflineQueue> {
  @override
  final int typeId = 2;

  @override
  OfflineQueue read(BinaryReader reader) {
    final length = reader.readInt();
    final items = <OfflineQueueItem>[];
    for (int i = 0; i < length; i++) {
      items.add(reader.read() as OfflineQueueItem);
    }
    return OfflineQueue(items: items);
  }

  @override
  void write(BinaryWriter writer, OfflineQueue obj) {
    writer.writeInt(obj.items.length);
    for (final item in obj.items) {
      writer.write(item);
    }
  }
}