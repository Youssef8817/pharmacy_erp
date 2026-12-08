class Drug {
  final int id;
  final String nameAr;
  final String nameEn;
  final String? activeIngredient;
  final String? form;
  final String? strength;
  final List<String> barcodes;
  final bool deleted;
  final DateTime updatedAt;
  Drug({required this.id, required this.nameAr, required this.nameEn, this.activeIngredient, this.form, this.strength, this.barcodes = const [], this.deleted = false, required this.updatedAt});
  factory Drug.fromJson(Map<String, dynamic> j) => Drug(
        id: j['id'],
        nameAr: j['name_ar'] ?? '',
        nameEn: j['name_en'] ?? '',
        activeIngredient: j['active_ingredient'],
        form: j['form'],
        strength: j['strength'],
        barcodes: (j['barcodes'] as List?)?.cast<String>() ?? [],
        deleted: j['deleted'] == true,
        updatedAt: DateTime.parse(j['updated_at']),
      );
}
