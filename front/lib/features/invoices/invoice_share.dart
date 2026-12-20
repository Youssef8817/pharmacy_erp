import 'package:front/core/utils/invoice_pdf.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:share_plus/share_plus.dart';

/// Renders the invoice to PDF and opens the system share sheet. The share
/// sheet also offers "save/export" on every platform, so one action covers
/// both sharing and exporting. On web the PDF is downloaded when the web
/// share API is unavailable.
Future<void> shareInvoicePdf(
  Sale sale, {
  required InvoicePdfLabels labels,
  required String Function(double) formatMoney,
  required String text,
}) async {
  final bytes = await invoicePdfBytes(sale, labels, formatMoney);
  final file = XFile.fromData(
    bytes,
    mimeType: 'application/pdf',
    name: 'invoice_${sale.id}.pdf',
  );

  await SharePlus.instance.share(
    ShareParams(
      files: [file],
      fileNameOverrides: ['invoice_${sale.id}.pdf'],
      text: text,
      title: 'Invoice #${sale.id}',
      downloadFallbackEnabled: true,
    ),
  );
}