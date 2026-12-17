import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

@HiveType(typeId: 1)
class OfflineQueueItem {
  @HiveField(0)
  final String id;

  /// 'sale' | 'stock_adjustment'
  @HiveField(1)
  final String type;

  @HiveField(2)
  final String payloadJson;

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  final int retryCount;

  @HiveField(5)
  final String? lastError;

  /// Epoch millis of the next allowed attempt (0 = due now).
  /// Added after the original six fields; old records read as 0.
  @HiveField(6)
  final int nextAttemptAtMillis;

  /// Poison items (permanent server rejection or retries exhausted) are
  /// parked here instead of being retried forever or silently deleted.
  @HiveField(7)
  final bool isDeadLetter;

  const OfflineQueueItem({
    required this.id,
    required this.type,
    required this.payloadJson,
    required this.createdAt,
    this.retryCount = 0,
    this.lastError,
    this.nextAttemptAtMillis = 0,
    this.isDeadLetter = false,
  });

  Map<String, dynamic> get payload {
    final decoded = jsonDecode(payloadJson);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) {
      return decoded.map((k, v) => MapEntry(k.toString(), v));
    }
    return const {};
  }

  bool isDue(DateTime now) =>
      !isDeadLetter && nextAttemptAtMillis <= now.millisecondsSinceEpoch;

  OfflineQueueItem copyWith({
    int? retryCount,
    String? lastError,
    int? nextAttemptAtMillis,
    bool? isDeadLetter,
  }) {
    return OfflineQueueItem(
      id: id,
      type: type,
      payloadJson: payloadJson,
      createdAt: createdAt,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
      nextAttemptAtMillis: nextAttemptAtMillis ?? this.nextAttemptAtMillis,
      isDeadLetter: isDeadLetter ?? this.isDeadLetter,
    );
  }
}

class OfflineQueueItemAdapter extends TypeAdapter<OfflineQueueItem> {
  @override
  final int typeId = 1;

  @override
  OfflineQueueItem read(BinaryReader reader) {
    final id = reader.readString();
    final type = reader.readString();
    final payloadJson = reader.readString();
    final createdAt = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final retryCount = reader.readInt();
    final lastErrorRaw = reader.readString();
    var nextAttemptAtMillis = 0;
    var isDeadLetter = false;
    try {
      nextAttemptAtMillis = reader.readInt();
      isDeadLetter = reader.readBool();
    } catch (_) {
      // Records written before fields 6/7 existed.
    }
    return OfflineQueueItem(
      id: id,
      type: type,
      payloadJson: payloadJson,
      createdAt: createdAt,
      retryCount: retryCount,
      lastError: lastErrorRaw.isEmpty ? null : lastErrorRaw,
      nextAttemptAtMillis: nextAttemptAtMillis,
      isDeadLetter: isDeadLetter,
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
    writer.writeInt(obj.nextAttemptAtMillis);
    writer.writeBool(obj.isDeadLetter);
  }
}

@HiveType(typeId: 2)
class OfflineQueue {
  @HiveField(0)
  final List<OfflineQueueItem> items;

  const OfflineQueue({this.items = const []});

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
    for (var i = 0; i < length; i++) {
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
