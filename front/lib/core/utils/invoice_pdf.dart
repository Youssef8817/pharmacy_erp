import 'dart:typed_data';

import 'package:front/core/utils/receipt.dart'
    show loadPdfFont, pdfText, pdfTextStyle;
import 'package:front/features/pos/data/models/sale.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class InvoicePdfLabels {
  final String title;
  final String invoiceTitle;
  final String invoiceNo;
  final String date;
  final String cashier;
  final String paymentMethodLabel;
  final String statusLabel;
  final String completedStatusLabel;
  final String returnedStatusLabel;
  final String item;
  final String quantity;
  final String unitPrice;
  final String lineTotal;
  final String subtotal;
  final String discount;
  final String tax;
  final String total;
  final String paid;
  final String cash;
  final String card;
  final String thankYou;

  const InvoicePdfLabels({
    required this.title,
    required this.invoiceTitle,
    required this.invoiceNo,
    required this.date,
    required this.cashier,
    required this.paymentMethodLabel,
    required this.statusLabel,
    required this.completedStatusLabel,
    required this.returnedStatusLabel,
    required this.item,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,
    required this.paid,
    required this.cash,
    required this.card,
    required this.thankYou,
  });
}

/// Builds an A4 invoice PDF. Arabic text is shaped and reversed because the
/// `pdf` package lays out glyphs left-to-right without bidi support.
Future<pw.Document> buildInvoiceDocument(
  Sale sale,
  InvoicePdfLabels labels,
  String Function(double) formatMoney,
) async {
  pw.Font? regular;
  pw.Font? bold;
  try {
    regular = await loadPdfFont('assets/fonts/Arial.ttf');
    bold = await loadPdfFont('assets/fonts/Arial-Bold.ttf');
  } catch (_) {
    // Fall back to the built-in font; Arabic shaping still applies.
  }

  pw.TextStyle style(double size, {bool isBold = false}) => pdfTextStyle(
    size,
    regular: regular,
    bold: bold,
    isBold: isBold,
  );

  final paid = sale.cashAmount + sale.cardAmount;

  pw.Row metaRow(String label, String value, {pw.TextStyle? valueStyle}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(pdfText(label), style: style(9)),
        pw.Text(pdfText(value), style: valueStyle ?? style(9)),
      ],
    );
  }

  pw.Table moneyRow(
    String label,
    String value, {
    bool bold = false,
    double size = 10,
  }) {
    return pw.Table(
      columnWidths: const {0: pw.FlexColumnWidth(3), 1: pw.FlexColumnWidth(1.4)},
      children: [
        pw.TableRow(
          children: [
            pw.Text(pdfText(label), style: style(size, isBold: bold)),
            pw.Text(
              value,
              style: style(size, isBold: bold),
              textAlign: pw.TextAlign.right,
            ),
          ],
        ),
      ],
    );
  }

  final doc = pw.Document(
    title: '${labels.invoiceTitle} #${sale.id}',
    author: labels.title,
  );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(16),
      build: (context) => [
        pw.Center(
          child: pw.Text(pdfText(labels.title), style: style(18, isBold: true)),
        ),
        pw.Center(
          child: pw.Text(pdfText(labels.invoiceTitle), style: style(13)),
        ),
        pw.Divider(),
        metaRow(
          labels.invoiceNo,
          '#${sale.id}',
          valueStyle: style(11, isBold: true),
        ),
        metaRow(labels.date, sale.createdAt ?? '-'),
        metaRow(labels.cashier, sale.cashierName ?? '-'),
        metaRow(
          labels.paymentMethodLabel,
          _paymentLabel(sale.paymentMethod, labels),
        ),
        metaRow(
          labels.statusLabel,
          sale.status == 'returned'
              ? labels.returnedStatusLabel
              : labels.completedStatusLabel,
          valueStyle: style(11, isBold: true).copyWith(
            color: sale.status == 'returned' ? PdfColors.red800 : null,
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Table(
          border: pw.TableBorder.all(width: 0.5),
          columnWidths: const {
            0: pw.FlexColumnWidth(4),
            1: pw.FlexColumnWidth(1),
            2: pw.FlexColumnWidth(1.4),
            3: pw.FlexColumnWidth(1.4),
          },
          children: [
            pw.TableRow(
              children: [
                pw.Text(pdfText(labels.item), style: style(9, isBold: true)),
                pw.Text(
                  pdfText(labels.quantity),
                  style: style(9, isBold: true),
                  textAlign: pw.TextAlign.right,
                ),
                pw.Text(
                  pdfText(labels.unitPrice),
                  style: style(9, isBold: true),
                  textAlign: pw.TextAlign.right,
                ),
                pw.Text(
                  pdfText(labels.lineTotal),
                  style: style(9, isBold: true),
                  textAlign: pw.TextAlign.right,
                ),
              ],
            ),
            if (sale.items.isEmpty)
              pw.TableRow(
                children: [
                  pw.Text(pdfText(labels.item), style: style(9)),
                  pw.Text('', style: style(9)),
                  pw.Text('', style: style(9)),
                  pw.Text('', style: style(9)),
                ],
              )
            else
              for (final item in sale.items)
                pw.TableRow(
                  children: [
                    pw.Text(
                      pdfText(
                        item.drugNameAr ??
                            item.drugNameEn ??
                            'Drug #${item.drugId}',
                      ),
                      style: style(9),
                    ),
                    pw.Text(
                      '${item.qty}',
                      style: style(9),
                      textAlign: pw.TextAlign.right,
                    ),
                    pw.Text(
                      formatMoney(item.unitPrice),
                      style: style(9),
                      textAlign: pw.TextAlign.right,
                    ),
                    pw.Text(
                      formatMoney(item.lineTotal),
                      style: style(9),
                      textAlign: pw.TextAlign.right,
                    ),
                  ],
                ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Container(
          width: 240,
          alignment: pw.Alignment.centerRight,
          child: pw.Column(
            children: [
              moneyRow(
              labels.subtotal,
              formatMoney(sale.subtotal),
            ),
            moneyRow(
              labels.discount,
              sale.discount > 0
                  ? '-${formatMoney(sale.discount)}'
                  : formatMoney(sale.discount),
            ),
              moneyRow(labels.tax, formatMoney(sale.taxAmount)),
              pw.SizedBox(height: 4),
              moneyRow(
                labels.total,
                formatMoney(sale.total),
                bold: true,
                size: 13,
              ),
              pw.SizedBox(height: 4),
              moneyRow(labels.cash, formatMoney(sale.cashAmount)),
              moneyRow(labels.card, formatMoney(sale.cardAmount)),
              moneyRow(labels.paid, formatMoney(paid), bold: true, size: 11),
            ],
          ),
        ),
        pw.SizedBox(height: 16),
        pw.Center(
          child: pw.Text(pdfText(labels.thankYou), style: style(10)),
        ),
      ],
    ),
  );

  return doc;
}

String _paymentLabel(String method, InvoicePdfLabels labels) {
  return switch (method) {
    'card' => labels.card,
    'mixed' => '${labels.cash} / ${labels.card}',
    _ => labels.cash,
  };
}

Future<void> printInvoice(
  Sale sale,
  InvoicePdfLabels labels,
  String Function(double) formatMoney,
) async {
  final doc = await buildInvoiceDocument(sale, labels, formatMoney);
  await Printing.layoutPdf(
    onLayout: (_) async => doc.save(),
    name: 'invoice_${sale.id}.pdf',
  );
}

Future<Uint8List> invoicePdfBytes(
  Sale sale,
  InvoicePdfLabels labels,
  String Function(double) formatMoney,
) async {
  final doc = await buildInvoiceDocument(sale, labels, formatMoney);
  return doc.save();
}