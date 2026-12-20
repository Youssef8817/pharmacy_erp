import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/catalog/data/models/availability.dart';
import 'package:front/features/catalog/data/models/drug.dart';
import 'package:front/features/pos/data/models/reservation.dart';
import 'package:front/features/pos/data/models/sale.dart';

void main() {
  group('backend contract parsing (Laravel wire shapes)', () {
    test('Drug parses decimal-string price and snake_case fields', () {
      final d = Drug.fromJson({
        'id': 1,
        'name_ar': 'باراسيتامول',
        'name_en': 'Paracetamol',
        'active_ingredient': 'paracetamol',
        'form': 'tablet',
        'strength': '500mg',
        'price': '12.50',
        'barcodes': ['622123'],
        'deleted': false,
        'updated_at': '2026-12-08T12:00:00Z',
      });
      expect(d.id, 1);
      expect(d.nameAr, 'باراسيتامول');
      expect(d.price, 12.50);
      expect(d.priceCents, 1250);
      expect(d.barcodes, ['622123']);
    });

    test('Drug tolerates numeric price and missing optionals', () {
      final d = Drug.fromJson({'id': 2, 'name_ar': 'x', 'price': 3});
      expect(d.price, 3);
      expect(d.nameEn, isNull);
      expect(d.deleted, isFalse);
    });

    test('PaginatedDrugResponse parses the public cursor envelope', () {
      final page = PaginatedDrugResponse.fromJson({
        'items': [
          {'id': 1, 'name_ar': 'a', 'price': '1.00'},
          {'id': 2, 'name_ar': 'b', 'price': '2.00', 'deleted': true},
        ],
        'next_cursor': 'abc',
        'has_more': true,
      });
      expect(page.items.length, 2);
      expect(page.items[1].deleted, isTrue);
      expect(page.nextCursor, 'abc');
      expect(page.hasMore, isTrue);
    });

    test('AvailabilityState parses public delta rows', () {
      final a = AvailabilityState.fromJson({
        'pharmacy_id': 7,
        'drug_id': 9,
        'status': 'available',
        'price': '9.99',
        'updated_at': '2026-12-08T12:00:00Z',
        'is_published': true,
      });
      expect(a.price, 9.99);
      expect(a.isPublished, isTrue);
    });

    test('Sale parses server totals and nested items', () {
      final sale = Sale.fromJson({
        'id': 42,
        'pharmacy_id': 1,
        'branch_id': 2,
        'user_id': 5,
        'total': '88.00',
        'discount': '12.00',
        'tax_amount': '15.00',
        'created_at': '2026-12-08T12:00:00Z',
        'items': [
          {
            'id': 1,
            'drug_id': 9,
            'stock_batch_id': 4,
            'qty': 2,
            'unit_price': '50.00',
            'drug': {
              'name_ar': 'باراسيتامول ٥٠٠',
              'name_en': 'Paracetamol',
            },
          },
        ],
      });
      expect(sale.total, 88.00);
      expect(sale.discount, 12.00);
      expect(sale.subtotal, 100.00);
      expect(sale.taxAmount, 15.00);
      expect(sale.items.single.stockBatchId, 4);
      expect(sale.items.single.drugNameAr, 'باراسيتامول ٥٠٠');
      expect(sale.items.single.drugNameEn, 'Paracetamol');
    });

    test('CreateSaleRequest serializes exactly the backend contract', () {
      const request = CreateSaleRequest(
        items: [CreateSaleItemRequest(drugId: 9, qty: 2)],
        discount: 5.0,
      );
      expect(request.toJson(), {
        'items': [
          {'drug_id': 9, 'qty': 2},
        ],
        'discount': 5.0,
        'payment_method': 'cash',
      });
    });

    test('Reservation parses staff and public shapes', () {
      final staff = Reservation.fromJson({
        'id': 3,
        'pharmacy_id': 1,
        'branch_id': 2,
        'drug_id': 9,
        'qty': 1,
        'patient_name': 'Ahmed',
        'phone': '0100',
        'status': 'pending',
        'expires_at': '2026-12-08T14:00:00Z',
      });
      expect(staff.status, ReservationStatus.pending);
      expect(staff.patientName, 'Ahmed');

      final pub = Reservation.fromJson({
        'id': 3,
        'drug_id': 9,
        'qty': 1,
        'status': 'accepted',
      });
      expect(pub.status, ReservationStatus.accepted);
      expect(pub.patientName, isNull);
    });
  });
}
