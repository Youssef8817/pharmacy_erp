import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:front/core/utils/receipt.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Arabic receipt renders to a non-trivial PDF', () async {
    final bytes = await receiptPdfBytes(
      ReceiptData(
        saleId: 42,
        createdAt: '2026-12-08 12:00',
        lines: const [
          ReceiptLine(
            name: 'باراسيتامول ٥٠٠',
            qty: 2,
            unitPrice: 12.50,
            lineTotal: 25.00,
          ),
          ReceiptLine(
            name: 'فيتامين سي',
            qty: 1,
            unitPrice: 30.00,
            lineTotal: 30.00,
          ),
        ],
        subtotal: 55.00,
        discount: 5.00,
        total: 50.00,
        amountPaid: 100.00,
        change: 50.00,
        labels: const ReceiptLabels(
          title: 'نظام إدارة الصيدلية',
          receiptTitle: 'إيصال مبيع',
          invoiceNo: 'رقم الفاتورة',
          date: 'التاريخ',
          item: 'الصنف',
          quantity: 'الكمية',
          price: 'السعر',
          total: 'الإجمالي النهائي',
          subtotal: 'المجموع الفرعي',
          discount: 'الخصم',
          paid: 'المدفوع',
          change: 'الباقي المتبقي',
          thankYou: 'شكرًا لتعاملكم معنا',
        ),
        formatMoney: (v) => v.toStringAsFixed(2),
      ),
    );

    expect(bytes.length, greaterThan(2000));
    expect(utf8.decode(bytes.take(4).toList(), allowMalformed: true), '%PDF');
  });
}
