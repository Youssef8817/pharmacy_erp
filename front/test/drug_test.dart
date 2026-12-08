import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/catalog/data/models/drug.dart';

void main() {
  test('Drug fromJson', () {
    final d = Drug.fromJson({'id': 1, 'name_ar': 'x', 'name_en': 'y', 'updated_at': '2026-12-08T12:00:00Z'});
    expect(d.id, 1);
    expect(d.nameAr, 'x');
  });
}
