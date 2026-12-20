import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/di/service_locator.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/core/utils/invoice_pdf.dart';
import 'package:front/core/widgets/states.dart';
import 'package:front/features/invoices/invoice_cubit.dart';
import 'package:front/features/invoices/invoice_labels.dart';
import 'package:front/features/invoices/invoice_share.dart';
import 'package:front/features/pos/data/models/sale.dart';
import 'package:front/features/pos/data/repositories/sale_repository.dart';
import 'package:front/l10n/app_localizations.dart';
import 'package:printing/printing.dart';

class InvoicePreviewScreen extends StatefulWidget {
  final int saleId;

  const InvoicePreviewScreen({super.key, required this.saleId});

  @override
  State<InvoicePreviewScreen> createState() => _InvoicePreviewScreenState();
}

class _InvoicePreviewScreenState extends State<InvoicePreviewScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          InvoiceDetailsCubit(sl<SaleRepository>())..load(widget.saleId),
      child: _InvoicePreviewView(saleId: widget.saleId),
    );
  }
}

class _InvoicePreviewView extends StatelessWidget {
  final int saleId;

  const _InvoicePreviewView({required this.saleId});

  Future<void> _print(
    BuildContext context,
    Sale sale,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      await printInvoice(
        sale,
        invoicePdfLabels(l10n),
        (value) => value.toStringAsFixed(2),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.invoicePrintFailed}: $e')),
      );
    }
  }

  Future<void> _share(
    BuildContext context,
    Sale sale,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      await shareInvoicePdf(
        sale,
        labels: invoicePdfLabels(l10n),
        formatMoney: (value) => value.toStringAsFixed(2),
        text: '${l10n.invoice} #${sale.id}',
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.invoiceShareFailed}: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<InvoiceDetailsCubit, InvoiceDetailsState>(
      builder: (context, state) {
        if (state.status == InvoiceDetailsStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == InvoiceDetailsStatus.error ||
            state.sale == null) {
          return ErrorState(
            title: l10n.invoiceLoadError,
            message: state.error ?? l10n.invoiceNotFound,
            onRetry: () => context
                .read<InvoiceDetailsCubit>()
                .load(saleId),
          );
        }
        final sale = state.sale!;
        final labels = invoicePdfLabels(l10n);

        return Scaffold(
          appBar: AppBar(
            title: Text('${l10n.invoice} #${sale.id}'),
            actions: [
              IconButton(
                tooltip: l10n.invoicePrintOrReprint,
                icon: const Icon(Icons.print),
                onPressed: () => unawaited(_print(context, sale)),
              ),
              IconButton(
                tooltip: l10n.invoiceShareExport,
                icon: const Icon(Icons.share),
                onPressed: () => unawaited(_share(context, sale)),
              ),
            ],
          ),
          body: Column(
            children: [
              _InvoicePreviewSummary(sale: sale, labels: labels),
              Expanded(
                child: PdfPreview(
                  build: (_) async => await invoicePdfBytes(
                  sale,
                  labels,
                  (value) => value.toStringAsFixed(2),
                ),
                  canChangePageFormat: false,
                  allowPrinting: false,
                  allowSharing: false,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InvoicePreviewSummary extends StatelessWidget {
  final Sale sale;
  final InvoicePdfLabels labels;

  const _InvoicePreviewSummary({
    required this.sale,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final returned = sale.status == 'returned';
    final statusColor =
        returned ? AppColors.warningAmber : AppColors.successGreen;

    return Card(
      margin: const EdgeInsets.all(DesignTokens.screenPadding),
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.receipt,
                  color: AppColors.electricTeal,
                  size: DesignTokens.iconMd,
                ),
                const SizedBox(width: DesignTokens.space2),
                Expanded(
                  child: Text(
                    '${l10n.invoice} #${sale.id}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: DesignTokens.weightBold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignTokens.space2,
                    vertical: DesignTokens.space1,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(
                      DesignTokens.chipRadius,
                    ),
                  ),
                  child: Text(
                    invoiceStatusLabel(l10n, sale.status),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: DesignTokens.weightSemiBold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.space3),
            Row(
              children: [
                Expanded(
                  child: _PreviewMeta(
                    label: l10n.invoiceDate,
                    value: sale.createdAt ?? l10n.notSpecified,
                  ),
                ),
                const SizedBox(width: DesignTokens.space3),
                Expanded(
                  child: _PreviewMeta(
                    label: l10n.invoiceCashier,
                    value: sale.cashierName ?? l10n.notSpecified,
                  ),
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.space2),
            Row(
              children: [
                Expanded(
                  child: _PreviewMeta(
                    label: l10n.invoicePayment,
                    value: invoicePaymentLabel(l10n, sale.paymentMethod),
                  ),
                ),
                const SizedBox(width: DesignTokens.space3),
                Expanded(
                  child: _PreviewMeta(
                    label: l10n.invoiceStatus,
                    value: invoiceStatusLabel(l10n, sale.status),
                  ),
                ),
              ],
            ),
            const Divider(height: DesignTokens.space4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.invoiceTotalAmount,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: DesignTokens.weightSemiBold,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
                Text(
                  sale.total.toStringAsFixed(2),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: DesignTokens.weightExtraBold,
                    fontFamily: DesignTokens.fontFamilyMono,
                    color: AppColors.electricTeal,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewMeta extends StatelessWidget {
  final String label;
  final String value;

  const _PreviewMeta({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: DesignTokens.space1),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: DesignTokens.weightMedium,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}