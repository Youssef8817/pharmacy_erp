/// Tolerant JSON parsing helpers for Laravel API payloads.
///
/// Laravel serializes `decimal:2` casts as strings ("10.50"), ids sometimes
/// arrive as strings after form posts, and nullable columns are frequently
/// absent. Every model parses through these helpers instead of raw casts so
/// a shape drift degrades to a default/null rather than a TypeError.
library;

int? asInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) {
    return int.tryParse(value) ?? double.tryParse(value)?.round();
  }
  return null;
}

int asIntOr(dynamic value, int fallback) => asInt(value) ?? fallback;

double? asDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

double asDoubleOr(dynamic value, double fallback) =>
    asDouble(value) ?? fallback;

String? asString(dynamic value) {
  if (value == null) return null;
  final text = value.toString();
  return text.isEmpty ? null : text;
}

String asStringOr(dynamic value, String fallback) =>
    asString(value) ?? fallback;

bool asBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) return value == 'true' || value == '1';
  return false;
}

List<T> asList<T>(dynamic value, T Function(Map<String, dynamic>) parse) {
  if (value is! List) return const [];
  return value
      .whereType<Map<String, dynamic>>()
      .map(parse)
      .toList(growable: false);
}

List<String> asStringList(dynamic value) {
  if (value is! List) return const [];
  return value.map((e) => e.toString()).toList(growable: false);
}

Map<String, dynamic> asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return value.map((k, v) => MapEntry(k.toString(), v));
  return const {};
}

/// Coerces a response body to a map; anything else becomes {}.
Map<String, dynamic> bodyMap(dynamic data) => asMap(data);
