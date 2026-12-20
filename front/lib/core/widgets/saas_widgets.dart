import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/l10n/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

double numOf(dynamic v) => asDouble(v) ?? 0;
int intOf(dynamic v) => asInt(v) ?? 0;

String money(dynamic v) => '${numOf(v).toStringAsFixed(2)} ج.م';

String fmtNum(dynamic v) {
  final n = numOf(v);
  return n == n.roundToDouble() ? n.toInt().toString() : n.toStringAsFixed(2);
}

String formatCurrency(dynamic v) => money(v);

String formatNumber(dynamic v) => fmtNum(v);

String formatShortCurrency(dynamic v) {
  final n = numOf(v);
  if (n >= 1000000) {
    return '${(n / 1000000).toStringAsFixed(1)}M';
  } else if (n >= 1000) {
    return '${(n / 1000).toStringAsFixed(1)}K';
  }
  return n.toInt().toString();
}

void snack(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      ),
    ),
  );
}

Future<bool> confirmDialog(
  BuildContext context,
  String title,
  String message,
) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.save),
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<void> showCsvDialog(
  BuildContext context,
  String title,
  String content,
) async {
  final l10n = AppLocalizations.of(context);
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: SelectableText(
            content.isEmpty ? l10n.noData : content,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: content));
            if (ctx.mounted) snack(ctx, l10n.copiedClipboard);
          },
          child: Text(l10n.copyCsv),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.close),
        ),
      ],
    ),
  );
}

class KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final String? subtitle;
  final Color? color;

  const KpiCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.subtitle,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(icon, color: c),
                SizedBox(width: DesignTokens.space2),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: DesignTokens.weightSemiBold,
                      fontSize: 13,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: DesignTokens.space2),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: DesignTokens.weightExtraBold,
                color: c,
              ),
            ),
            if (subtitle != null) ...[
              SizedBox(height: DesignTokens.space1),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Widget child;

  const SectionCard({
    super.key,
    required this.title,
    this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: EdgeInsets.only(bottom: DesignTokens.cardGap),
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: DesignTokens.iconSm),
                  SizedBox(width: DesignTokens.space2),
                ],
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: DesignTokens.weightBold,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            SizedBox(height: DesignTokens.space3),
            child,
          ],
        ),
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class EmptyView extends StatelessWidget {
  final String message;
  const EmptyView({super.key, this.message = 'لا توجد بيانات'});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.all(DesignTokens.space6),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            color: isDark ? AppColors.darkTextSecondary : AppColors.textMuted,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const ErrorView({super.key, required this.message, this.onRetry});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.all(DesignTokens.space6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            LucideIcons.triangleAlert,
            color: AppColors.errorCoral,
            size: 40,
          ),
          SizedBox(height: DesignTokens.space2),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
          if (onRetry != null) ...[
            SizedBox(height: DesignTokens.space3),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(LucideIcons.refreshCw),
              label: Text(AppLocalizations.of(context).retry),
            ),
          ],
        ],
      ),
    );
  }
}

/// Shared period presets: today / yesterday / 7d / 30d / month / custom.
class PeriodChips extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback? onCustom;

  const PeriodChips({
    super.key,
    required this.value,
    required this.onChanged,
    this.onCustom,
  });

  static const presets = {
    'today': 'اليوم',
    'yesterday': 'أمس',
    '7d': 'آخر 7 أيام',
    '30d': 'آخر 30 يوماً',
    'month': 'هذا الشهر',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: DesignTokens.space2,
      children: [
        for (final e in presets.entries)
          ChoiceChip(
            label: Text(e.value),
            selected: value == e.key,
            onSelected: (_) => onChanged(e.key),
          ),
        ActionChip(
          label: Text(l10n.refresh), // 'فترة مخصصة' handled by localization
          avatar: const Icon(LucideIcons.calendar, size: 16),
          onPressed: onCustom,
        ),
      ],
    );
  }
}

Future<({String from, String to})?> pickCustomPeriod(
  BuildContext context,
) async {
  final now = DateTime.now();
  final range = await showDateRangePicker(
    context: context,
    firstDate: now.subtract(const Duration(days: 365)),
    lastDate: now,
    initialDateRange: DateTimeRange(start: now, end: now),
  );
  if (range == null) return null;
  String fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  return (from: fmt(range.start), to: fmt(range.end));
}

Future<String?> pickDate(BuildContext context, {DateTime? initial}) async {
  final now = DateTime.now();
  final picked = await showDatePicker(
    context: context,
    firstDate: DateTime(now.year - 5),
    lastDate: DateTime(now.year + 10),
    initialDate: initial ?? now,
  );
  if (picked == null) return null;
  return '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
}

Widget formField(
  TextEditingController controller,
  String label, {
  TextInputType keyboardType = TextInputType.text,
  bool required = false,
  String? hint,
}) {
  return Padding(
    padding: EdgeInsets.only(bottom: DesignTokens.space3),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: required ? '$label *' : label,
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
        ),
        isDense: true,
      ),
    ),
  );
}

/// Accessible icon button: minimum 48x48 touch target + semantics label.
class AccessibleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String semanticsLabel;
  final Color? color;
  final double size;

  const AccessibleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticsLabel,
    this.color,
    this.size = DesignTokens.iconMd,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: SizedBox(
        width: DesignTokens.touchTargetMin,
        height: DesignTokens.touchTargetMin,
        child: IconButton(
          onPressed: onPressed,
          icon: Icon(icon, size: size, color: color),
          constraints: const BoxConstraints(),
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

/// Status indicator: color chip + text label (color alone is not accessible).
class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool filled;

  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.space2,
        vertical: DesignTokens.space1,
      ),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
        border: filled
            ? null
            : Border.all(color: color.withValues(alpha: 0.4), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: DesignTokens.weightSemiBold,
          color: filled ? Colors.white : color,
        ),
      ),
    );
  }
}

