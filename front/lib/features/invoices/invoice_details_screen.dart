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
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class InvoiceDetailsScreen extends StatefulWidget {
  final int saleId;

  const InvoiceDetailsScreen({super.key, required this.saleId});

  @override
  State<InvoiceDetailsScreen> createState() => _InvoiceDetailsScreenState();
}

class _InvoiceDetailsScreenState extends State<InvoiceDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          InvoiceDetailsCubit(sl<SaleRepository>())..load(widget.saleId),
      child: _InvoiceDetailsView(saleId: widget.saleId),
    );
  }
}

class _InvoiceDetailsView extends StatelessWidget {
  final int saleId;

  const _InvoiceDetailsView({required this.saleId});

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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.invoice),
        actions: [
          IconButton(
            tooltip: l10n.invoicePreview,
            icon: const Icon(LucideIcons.eye),
            onPressed: () {
              final sale = _loadedSale(context);
              if (sale == null) return;
              context.push('/invoices/${sale.id}/preview');
            },
          ),
          IconButton(
            tooltip: l10n.invoiceShareExport,
            icon: const Icon(LucideIcons.share),
            onPressed: () {
              final sale = _loadedSale(context);
              if (sale == null) return;
              unawaited(_share(context, sale));
            },
          ),
          IconButton(
            tooltip: l10n.invoicePrintOrReprint,
            icon: const Icon(LucideIcons.printer),
            onPressed: () {
              final sale = _loadedSale(context);
              if (sale == null) return;
              unawaited(_print(context, sale));
            },
          ),
        ],
      ),
      body: BlocBuilder<InvoiceDetailsCubit, InvoiceDetailsState>(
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
          return _InvoiceDetailsContent(
            sale: sale,
            onPrint: () => unawaited(_print(context, sale)),
            onShare: () => unawaited(_share(context, sale)),
          );
        },
      ),
    );
  }

  Sale? _loadedSale(BuildContext context) {
    final state = context.read<InvoiceDetailsCubit>().state;
    return state.sale;
  }
}

class _InvoiceDetailsContent extends StatelessWidget {
  final Sale sale;
  final VoidCallback onPrint;
  final VoidCallback onShare;

  const _InvoiceDetailsContent({
    required this.sale,
    required this.onPrint,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final returned = sale.status == 'returned';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(DesignTokens.screenPadding),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (returned)
              Container(
                margin: const EdgeInsets.only(bottom: DesignTokens.space3),
                padding: const EdgeInsets.all(DesignTokens.space3),
                decoration: BoxDecoration(
                  color: AppColors.warningAmber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  border: Border.all(
                    color: AppColors.warningAmber.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      LucideIcons.alertTriangle,
                      color: AppColors.warningAmber,
                    ),
                    const SizedBox(width: DesignTokens.space2),
                    Expanded(
                      child: Text(
                        l10n.invoiceStatusReturned,
                        style: const TextStyle(
                          color: AppColors.warningAmber,
                          fontWeight: DesignTokens.weightSemiBold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            _InvoiceHeaderCard(sale: sale),
            const SizedBox(height: DesignTokens.space4),
            _InvoiceItemsCard(sale: sale),
            const SizedBox(height: DesignTokens.space4),
            _InvoiceTotalsCard(sale: sale),
            const SizedBox(height: DesignTokens.space4),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onPrint,
                    icon: const Icon(LucideIcons.printer,
                        size: DesignTokens.iconSm),
                    label: Text(l10n.invoicePrintOrReprint),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: DesignTokens.space3,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: DesignTokens.space3),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onShare,
                    icon: const Icon(LucideIcons.share,
                        size: DesignTokens.iconSm),
                    label: Text(l10n.invoiceShareExport),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: DesignTokens.space3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.space3),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.go('/pos'),
                    icon: const Icon(LucideIcons.shoppingCart,
                        size: DesignTokens.iconSm),
                    label: Text(l10n.invoiceOpenPos),
                  ),
                ),
                const SizedBox(width: DesignTokens.space3),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.go('/reports'),
                    icon: const Icon(LucideIcons.chartColumn,
                        size: DesignTokens.iconSm),
                    label: Text(l10n.invoiceOpenRegistry),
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

class _InvoiceHeaderCard extends StatelessWidget {
  final Sale sale;

  const _InvoiceHeaderCard({required this.sale});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final returned = sale.status == 'returned';
    final statusColor =
        returned ? AppColors.warningAmber : AppColors.successGreen;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  LucideIcons.receipt,
                  color: AppColors.electricTeal,
                  size: DesignTokens.iconXl,
                ),
                const SizedBox(width: DesignTokens.space3),
                Expanded(
                  child: Text(
                    '${l10n.invoice} #${sale.id}',
                    style: const TextStyle(
                      fontSize: 22,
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
            const SizedBox(height: DesignTokens.space4),
            Row(
              children: [
                Expanded(
                  child: _MetaTile(
                    icon: LucideIcons.calendar,
                    label: l10n.invoiceDate,
                    value: sale.createdAt ?? l10n.notSpecified,
                  ),
                ),
                const SizedBox(width: DesignTokens.space3),
                Expanded(
                  child: _MetaTile(
                    icon: LucideIcons.user,
                    label: l10n.invoiceCashier,
                    value: sale.cashierName ?? l10n.notSpecified,
                  ),
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.space3),
            Row(
              children: [
                Expanded(
                  child: _MetaTile(
                    icon: LucideIcons.creditCard,
                    label: l10n.invoicePayment,
                    value: invoicePaymentLabel(l10n, sale.paymentMethod),
                  ),
                ),
                const SizedBox(width: DesignTokens.space3),
                Expanded(
                  child: _MetaTile(
                    icon: LucideIcons.hash,
                    label: l10n.invoiceStatus,
                    value: invoiceStatusLabel(l10n, sale.status),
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

class _MetaTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetaTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: DesignTokens.iconSm,
          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        ),
        const SizedBox(width: DesignTokens.space2),
        Expanded(
          child: Column(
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
          ),
        ),
      ],
    );
  }
}

class _InvoiceItemsCard extends StatelessWidget {
  final Sale sale;

  const _InvoiceItemsCard({required this.sale});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.invoiceItems,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: DesignTokens.weightBold,
              ),
            ),
            const SizedBox(height: DesignTokens.space3),
            if (sale.items.isEmpty)
              Text(
                l10n.invoiceItemsEmpty,
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              )
            else
              Table(
                columnWidths: const {
                  0: FlexColumnWidth(4),
                  1: FlexColumnWidth(1),
                  2: FlexColumnWidth(1.2),
                  3: FlexColumnWidth(1.2),
                },
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    children: [
                      _TableHeader(l10n.invoiceItem),
                      _TableHeader(l10n.invoiceQty, alignRight: true),
                      _TableHeader(l10n.invoiceUnitPrice, alignRight: true),
                      _TableHeader(l10n.invoiceLineTotal, alignRight: true),
                    ],
                  ),
                  for (final item in sale.items)
                    TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: DesignTokens.space2,
                          ),
                          child: Text(
                            item.drugNameAr ??
                                item.drugNameEn ??
                                'Drug #${item.drugId}',
                            style: const TextStyle(
                              fontWeight: DesignTokens.weightMedium,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _TableCell(
                          '${item.qty}',
                          alignRight: true,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                        ),
                        _TableCell(
                          item.unitPrice.toStringAsFixed(2),
                          alignRight: true,
                          mono: true,
                        ),
                        _TableCell(
                          item.lineTotal.toStringAsFixed(2),
                          alignRight: true,
                          mono: true,
                          bold: true,
                        ),
                      ],
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceTotalsCard extends StatelessWidget {
  final Sale sale;

  const _InvoiceTotalsCard({required this.sale});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final paid = sale.cashAmount + sale.cardAmount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.totals,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: DesignTokens.weightBold,
              ),
            ),
            const SizedBox(height: DesignTokens.space3),
            _TotalsRow(l10n.invoiceSubtotal, sale.subtotal.toStringAsFixed(2)),
            _TotalsRow(
              l10n.invoiceDiscount,
              '-${sale.discount.toStringAsFixed(2)}',
              color: AppColors.errorCoral,
            ),
            _TotalsRow(l10n.invoiceTax, sale.taxAmount.toStringAsFixed(2)),
            const Divider(height: DesignTokens.space4),
            _TotalsRow(
              l10n.invoiceTotalAmount,
              sale.total.toStringAsFixed(2),
              bold: true,
              large: true,
            ),
            const SizedBox(height: DesignTokens.space2),
            _TotalsRow(
              l10n.invoiceCash,
              sale.cashAmount.toStringAsFixed(2),
            ),
            _TotalsRow(
              l10n.invoiceCard,
              sale.cardAmount.toStringAsFixed(2),
            ),
            const Divider(height: DesignTokens.space2),
            _TotalsRow(
              l10n.invoicePaid,
              paid.toStringAsFixed(2),
              bold: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalsRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final bool large;
  final Color? color;

  const _TotalsRow(
    this.label,
    this.value, {
    this.bold = false,
    this.large = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = this.color ??
        (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DesignTokens.space1),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: large ? 16 : 14,
                fontWeight: bold ? DesignTokens.weightBold : DesignTokens.weightRegular,
                color: color,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: large ? 18 : 14,
              fontWeight: bold ? DesignTokens.weightExtraBold : DesignTokens.weightMedium,
              fontFamily: DesignTokens.fontFamilyMono,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  final String label;
  final bool alignRight;

  const _TableHeader(this.label, {this.alignRight = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: DesignTokens.space2),
      alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: DesignTokens.weightSemiBold,
          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  final String value;
  final bool alignRight;
  final bool mono;
  final bool bold;
  final Color? color;

  const _TableCell(
    this.value, {
    this.alignRight = false,
    this.mono = false,
    this.bold = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: DesignTokens.space2),
      alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft,
      child: Text(
        value,
        style: TextStyle(
          fontFamily: mono ? DesignTokens.fontFamilyMono : null,
          fontWeight: bold ? DesignTokens.weightBold : null,
          color: color ??
              (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
        ),
      ),
    );
  }
}