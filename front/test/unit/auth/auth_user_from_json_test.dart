import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/auth/data/models/auth.dart';

void main() {
  test('User.fromJson parses snake_case backend keys', () {
    final user = User.fromJson({
      'id': 1,
      'name': 'المدير صيدلية الشفاء',
      'email': 'al-shifa-owner@pharmacy.test',
      'role': 'owner',
      'pharmacy_id': 1,
      'branch_id': null,
      'created_at': '2026-12-13T20:00:00.000000Z',
    });

    expect(user.email, 'al-shifa-owner@pharmacy.test');
    expect(user.role, 'owner');
    expect(user.pharmacyId, 1);
    expect(user.branchId, isNull);
    expect(user.createdAt, '2026-12-13T20:00:00.000000Z');
  });

  test('LoginResponse.fromJson parses token and user', () {
    final response = LoginResponse.fromJson({
      'token': 'test-token',
      'user': {
        'id': 2,
        'name': 'الصيدلي صيدلية الشفاء',
        'email': 'al-shifa-pharmacist@pharmacy.test',
        'role': 'pharmacist',
        'pharmacy_id': 1,
        'branch_id': 3,
      },
    });

    expect(response.token, 'test-token');
    expect(response.user.branchId, 3);
  });
}
