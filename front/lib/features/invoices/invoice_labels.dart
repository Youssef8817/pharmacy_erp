import 'package:front/core/utils/invoice_pdf.dart';
import 'package:front/l10n/app_localizations.dart';

InvoicePdfLabels invoicePdfLabels(AppLocalizations l10n) => InvoicePdfLabels(
  title: l10n.appTitle,
  invoiceTitle: l10n.invoice,
  invoiceNo: l10n.invoiceNo,
  date: l10n.invoiceDate,
  cashier: l10n.invoiceCashier,
  paymentMethodLabel: l10n.invoicePayment,
  statusLabel: l10n.invoiceStatus,
  completedStatusLabel: l10n.invoiceStatusCompleted,
  returnedStatusLabel: l10n.invoiceStatusReturned,
  item: l10n.invoiceItem,
  quantity: l10n.quantity,
  unitPrice: l10n.invoiceUnitPrice,
  lineTotal: l10n.invoiceLineTotal,
  subtotal: l10n.invoiceSubtotal,
  discount: l10n.invoiceDiscount,
  tax: l10n.invoiceTax,
  total: l10n.invoiceTotalAmount,
  paid: l10n.invoicePaid,
  cash: l10n.invoiceCash,
  card: l10n.invoiceCard,
  thankYou: l10n.thankYou,
);

String invoicePaymentLabel(AppLocalizations l10n, String method) =>
    switch (method) {
      'card' => l10n.invoiceCard,
      'mixed' => '${l10n.invoiceCash} / ${l10n.invoiceCard}',
      _ => l10n.invoiceCash,
    };

String invoiceStatusLabel(AppLocalizations l10n, String status) =>
    status == 'returned' ? l10n.invoiceStatusReturned : l10n.invoiceStatusCompleted;