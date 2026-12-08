class Pharmacy {
  final int id;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final String? phone;
  final bool is24h;
  final bool isPublished;
  final DateTime? lastActivityAt;
  Pharmacy({required this.id, required this.name, required this.address, required this.lat, required this.lng, this.phone, this.is24h = false, this.isPublished = true, this.lastActivityAt});
  factory Pharmacy.fromJson(Map<String, dynamic> j) => Pharmacy(
        id: j['id'],
        name: j['name'] ?? '',
        address: j['address'] ?? '',
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        phone: j['phone'],
        is24h: j['is_24h'] == true,
        isPublished: j['is_published'] != false,
        lastActivityAt: j['last_activity_at'] != null ? DateTime.parse(j['last_activity_at']) : null,
      );
}
