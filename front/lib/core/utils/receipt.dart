import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> printReceipt(Map<String, dynamic> sale) async {
  final doc = pw.Document();
  doc.addPage(pw.Page(build: (ctx) => pw.Column(children: [
    pw.Text('Pharmacy ERP Receipt', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
    pw.SizedBox(height: 8),
    pw.Text('Total: ${sale['total']}'),
  ])));
  await Printing.layoutPdf(onLayout: (_) async => doc.save());
}
