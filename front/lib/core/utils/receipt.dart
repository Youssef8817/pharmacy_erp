import 'dart:typed_data';

import 'package:arabic_reshaper/arabic_reshaper.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReceiptLine {
  final String name;
  final int qty;
  final double unitPrice;
  final double lineTotal;

  const ReceiptLine({
    required this.name,
    required this.qty,
    required this.unitPrice,
    required this.lineTotal,
  });
}

class ReceiptLabels {
  final String title;
  final String receiptTitle;
  final String invoiceNo;
  final String date;
  final String item;
  final String quantity;
  final String price;
  final String total;
  final String subtotal;
  final String discount;
  final String paid;
  final String change;
  final String thankYou;

  const ReceiptLabels({
    required this.title,
    required this.receiptTitle,
    required this.invoiceNo,
    required this.date,
    required this.item,
    required this.quantity,
    required this.price,
    required this.total,
    required this.subtotal,
    required this.discount,
    required this.paid,
    required this.change,
    required this.thankYou,
  });
}

/// Display model for a receipt. Built from the POS cart snapshot (names,
/// prices) merged with the server sale id/totals, because the backend
/// sale payload carries ids and money but no display names.
class ReceiptData {
  final int saleId;
  final String createdAt;
  final List<ReceiptLine> lines;
  final double subtotal;
  final double discount;
  final double total;
  final double amountPaid;
  final double change;
  final ReceiptLabels labels;
  final String Function(double) formatMoney;

  const ReceiptData({
    required this.saleId,
    required this.createdAt,
    required this.lines,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.amountPaid,
    required this.change,
    required this.labels,
    required this.formatMoney,
  });
}

final ArabicReshaper _reshaper = ArabicReshaper();

/// The `pdf` package renders left-to-right without Arabic shaping or
/// bidi reordering, so Arabic text must be reshaped to presentation
/// forms and reversed into visual order before layout.
String pdfText(String text) {
  if (!ArabicReshaper.isArabic(text)) return text;
  final reshaped = _reshaper.reshape(text);
  return reshaped.split('').reversed.join();
}

Future<pw.Font> loadPdfFont(String asset) async {
  final data = await rootBundle.load(asset);
  return pw.Font.ttf(data);
}

pw.TextStyle pdfTextStyle(
  double size, {
  pw.Font? regular,
  pw.Font? bold,
  bool isBold = false,
}) {
  return pw.TextStyle(
    fontSize: size,
    font: isBold ? bold ?? regular : regular,
    fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
  );
}

Future<pw.Document> _buildDocument(ReceiptData data) async {
  pw.Font? regular;
  pw.Font? bold;
  try {
    regular = await loadPdfFont('assets/fonts/Arial.ttf');
    bold = await loadPdfFont('assets/fonts/Arial-Bold.ttf');
  } catch (_) {
    // Fall back to the built-in font; Arabic shaping still applies.
  }

  pw.TextStyle style(double size, {bool isBold = false}) {
    return pdfTextStyle(size, regular: regular, bold: bold, isBold: isBold);
  }

  final labels = data.labels;
  final money = data.formatMoney;

  final doc = pw.Document(
    title: '${labels.receiptTitle} #${data.saleId}',
    author: labels.title,
  );

  doc.addPage(
    pw.MultiPage(
      pageFormat: const PdfPageFormat(
        80 * PdfPageFormat.mm,
        297 * PdfPageFormat.mm,
      ),
      margin: const pw.EdgeInsets.all(8),
      build: (context) => [
        pw.Center(
          child: pw.Text(
            pdfText(labels.title),
            style: style(16, isBold: true),
          ),
        ),
        pw.Center(
          child: pw.Text(pdfText(labels.receiptTitle), style: style(12)),
        ),
        pw.Divider(),
        pw.Text(
          '${pdfText(labels.invoiceNo)} #${data.saleId}',
          style: style(10),
          textAlign: pw.TextAlign.center,
        ),
        pw.Text(
          '${pdfText(labels.date)}: ${data.createdAt}',
          style: style(10),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 6),
        pw.Table(
          border: pw.TableBorder.all(width: 0.5),
          columnWidths: const {
            0: pw.FlexColumnWidth(3),
            1: pw.FlexColumnWidth(1),
            2: pw.FlexColumnWidth(1.2),
            3: pw.FlexColumnWidth(1.2),
          },
          children: [
            pw.TableRow(
              children: [
                pw.Text(pdfText(labels.item), style: style(9, isBold: true)),
                pw.Text(
                  pdfText(labels.quantity),
                  style: style(9, isBold: true),
                ),
                pw.Text(pdfText(labels.price), style: style(9, isBold: true)),
                pw.Text(pdfText(labels.total), style: style(9, isBold: true)),
              ],
            ),
            for (final line in data.lines)
              pw.TableRow(
                children: [
                  pw.Text(pdfText(line.name), style: style(8)),
                  pw.Text('${line.qty}', style: style(8)),
                  pw.Text(money(line.unitPrice), style: style(8)),
                  pw.Text(money(line.lineTotal), style: style(8)),
                ],
              ),
          ],
        ),
        pw.SizedBox(height: 6),
        _row(labels.subtotal, money(data.subtotal), style(10)),
        _row(labels.discount, money(data.discount), style(10)),
        _row(labels.total, money(data.total), style(12, isBold: true)),
        _row(labels.paid, money(data.amountPaid), style(10)),
        _row(labels.change, money(data.change), style(10)),
        pw.SizedBox(height: 10),
        pw.Center(child: pw.Text(pdfText(labels.thankYou), style: style(10))),
      ],
    ),
  );
  return doc;
}

pw.Widget _row(String label, String value, pw.TextStyle textStyle) {
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text(pdfText(label), style: textStyle),
      pw.Text(value, style: textStyle),
    ],
  );
}

Future<void> printReceipt(ReceiptData data) async {
  final doc = await _buildDocument(data);
  await Printing.layoutPdf(
    onLayout: (_) async => doc.save(),
    name: 'receipt_${data.saleId}.pdf',
  );
}

Future<Uint8List> receiptPdfBytes(ReceiptData data) async {
  final doc = await _buildDocument(data);
  return doc.save();
}
