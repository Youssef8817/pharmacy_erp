class AvailabilityState {
  final int pharmacyId;
  final int drugId;
  final String status;
  final double price;
  final DateTime updatedAt;
  AvailabilityState({required this.pharmacyId, required this.drugId, required this.status, required this.price, required this.updatedAt});
  factory AvailabilityState.fromJson(Map<String, dynamic> j) => AvailabilityState(
        pharmacyId: j['pharmacy_id'],
        drugId: j['drug_id'],
        status: j['status'],
        price: (j['price'] as num).toDouble(),
        updatedAt: DateTime.parse(j['updated_at']),
      );
}
