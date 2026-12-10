import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../features/pos/data/models/sale.dart';

Future<void> printReceipt(Sale sale) async {
  final doc = pw.Document();

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat(80 * PdfPageFormat.mm, PdfPageFormat.mm * 250),
      margin: const pw.EdgeInsets.all(8),
      build: (ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(
            'نظام إدارة الصيدلية',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            textAlign: pw.TextAlign.center,
          ),
          pw.Text('إيصال مبيع', style: pw.TextStyle(fontSize: 12), textAlign: pw.TextAlign.center),
          pw.Divider(),
          pw.Text('التاريخ: ${sale.createdAt}', textAlign: pw.TextAlign.center),
          pw.Text('رقم الفاتورة: #${sale.id}', textAlign: pw.TextAlign.center),
          pw.SizedBox(height: 6),
          pw.Table(
            border: pw.TableBorder.all(width: 0.5),
            columnWidths: {
              0: pw.FractionColumnWidth(0.45),
              1: pw.FractionColumnWidth(0.15),
              2: pw.FractionColumnWidth(0.20),
              3: pw.FractionColumnWidth(0.20),
            },
            children: [
              pw.TableRow(
                children: [
                  pw.Text('الصنف', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                  pw.Text('الكمية', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                  pw.Text('السعر', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                  pw.Text('الإجمالي', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                ],
              ),
              ...sale.items.map(
                (item) => pw.TableRow(
                  children: [
                    pw.Text(item.drugNameAr, style: pw.TextStyle(fontSize: 8)),
                    pw.Text(item.qty.toString(), style: pw.TextStyle(fontSize: 8)),
                    pw.Text(item.unitPrice.toStringAsFixed(2), style: pw.TextStyle(fontSize: 8)),
                    pw.Text(item.lineTotal.toStringAsFixed(2), style: pw.TextStyle(fontSize: 8)),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [pw.Text('المجموع الفرعي: ${sale.subtotal.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10))],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [pw.Text('الخصم: ${sale.discount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10))],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Text('الإجمالي: ${sale.total.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
            ],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [pw.Text('المدفوع: ${sale.amountPaid.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10))],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [pw.Text('الباقي: ${sale.changeAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10))],
          ),
          pw.SizedBox(height: 10),
          pw.Center(
            child: pw.Text(
              'شكرًا لتعاملكم معنا',
              style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic),
            ),
          ),
        ],
      ),
    ),
  );

  await Printing.layoutPdf(
    onLayout: (_) async => doc.save(),
    name: 'receipt_${sale.id}.pdf',
  );
}

Future<Uint8List> receiptPdfBytes(Sale sale) async {
  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat(80 * PdfPageFormat.mm, PdfPageFormat.mm * 250),
      margin: const pw.EdgeInsets.all(8),
      build: (ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text('نظام إدارة الصيدلية', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.center),
          pw.Text('إيصال مبيع #${sale.id}', style: pw.TextStyle(fontSize: 12), textAlign: pw.TextAlign.center),
          pw.Divider(),
          pw.Text('التاريخ: ${sale.createdAt}', textAlign: pw.TextAlign.center),
          pw.SizedBox(height: 6),
          pw.Table(
            border: pw.TableBorder.all(width: 0.5),
            columnWidths: {
              0: pw.FractionColumnWidth(0.45),
              1: pw.FractionColumnWidth(0.15),
              2: pw.FractionColumnWidth(0.20),
              3: pw.FractionColumnWidth(0.20),
            },
            children: [
              pw.TableRow(
                children: [
                  pw.Text('الصنف', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                  pw.Text('الكمية', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                  pw.Text('السعر', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                  pw.Text('الإجمالي', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                ],
              ),
              ...sale.items.map(
                (item) => pw.TableRow(
                  children: [
                    pw.Text(item.drugNameAr, style: pw.TextStyle(fontSize: 8)),
                    pw.Text(item.qty.toString(), style: pw.TextStyle(fontSize: 8)),
                    pw.Text(item.unitPrice.toStringAsFixed(2), style: pw.TextStyle(fontSize: 8)),
                    pw.Text(item.lineTotal.toStringAsFixed(2), style: pw.TextStyle(fontSize: 8)),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [pw.Text('الإجمالي: ${sale.total.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold))],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [pw.Text('المدفوع: ${sale.amountPaid.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10))],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [pw.Text('الباقي: ${sale.changeAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 10))],
          ),
          pw.SizedBox(height: 10),
          pw.Center(child: pw.Text('شكرًا لتعاملكم معنا', style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic))),
        ],
      ),
    ),
  );
  return doc.save();
}
