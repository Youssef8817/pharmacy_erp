import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:front/core/utils/invoice_pdf.dart';
import 'package:front/features/pos/data/models/sale.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Arabic invoice renders to a non-trivial PDF', () async {
    const labels = InvoicePdfLabels(
      title: 'نظام إدارة الصيدلية',
      invoiceTitle: 'فاتورة',
      invoiceNo: 'رقم الفاتورة',
      date: 'التاريخ',
      cashier: 'الكاشير',
      paymentMethodLabel: 'طريقة الدفع',
      statusLabel: 'الحالة',
      completedStatusLabel: 'مكتملة',
      returnedStatusLabel: 'مُرجَّعة',
      item: 'الصنف',
      quantity: 'الكمية',
      unitPrice: 'سعر الوحدة',
      lineTotal: 'إجمالي السطر',
      subtotal: 'المجموع الفرعي',
      discount: 'الخصم',
      tax: 'الضريبة',
      total: 'الإجمالي',
      paid: 'المدفوع',
      cash: 'النقدي',
      card: 'البطاقة',
      thankYou: 'شكرًا لتعاملكم معنا',
    );

    final sale = const Sale(
      id: 42,
      total: 215.00,
      discount: 20.00,
      subtotal: 220.00,
      taxAmount: 15.00,
      paymentMethod: 'mixed',
      cashAmount: 100.00,
      cardAmount: 115.00,
      status: 'completed',
      createdAt: '2026-12-20 10:00:00',
      cashierName: 'أحمد',
      items: [
        SaleItem(
          drugId: 7,
          qty: 2,
          unitPrice: 100.00,
          drugNameAr: 'باراسيتامول ٥٠٠',
          drugNameEn: 'Paracetamol',
        ),
      ],
    );

    final bytes = await invoicePdfBytes(
      sale,
      labels,
      (value) => value.toStringAsFixed(2),
    );

    expect(bytes.length, greaterThan(2000));
    expect(utf8.decode(bytes.take(4).toList(), allowMalformed: true), '%PDF');
  });
}