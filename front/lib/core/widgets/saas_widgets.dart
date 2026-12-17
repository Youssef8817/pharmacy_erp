import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:front/core/json_helpers.dart';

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
    ),
  );
}

Future<bool> confirmDialog(
  BuildContext context,
  String title,
  String message,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('تأكيد'),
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
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: SelectableText(
            content.isEmpty ? 'لا توجد بيانات للتصدير' : content,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: content));
            if (ctx.mounted) snack(ctx, 'تم نسخ البيانات (CSV)');
          },
          child: const Text('نسخ CSV'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('إغلاق'),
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
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(icon, color: c),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: c,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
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
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                ],
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Center(
      child: Text(message, style: const TextStyle(color: Colors.grey)),
    ),
  );
}

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const ErrorView({super.key, required this.message, this.onRetry});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.error_outline, color: Colors.red, size: 40),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        if (onRetry != null) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة المحاولة'),
          ),
        ],
      ],
    ),
  );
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
    return Wrap(
      spacing: 8,
      children: [
        for (final e in presets.entries)
          ChoiceChip(
            label: Text(e.value),
            selected: value == e.key,
            onSelected: (_) => onChanged(e.key),
          ),
        ActionChip(
          label: const Text('فترة مخصصة'),
          avatar: const Icon(Icons.calendar_month, size: 18),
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
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: required ? '$label *' : label,
        hintText: hint,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    ),
  );
}
