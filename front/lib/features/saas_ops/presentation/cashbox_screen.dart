import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/features/saas_ops/cubit/shift_cubit.dart';

class CashboxScreen extends StatefulWidget {
  const CashboxScreen({super.key});

  @override
  State<CashboxScreen> createState() => _CashboxScreenState();
}

class _CashboxScreenState extends State<CashboxScreen> {
  final _opening = TextEditingController();
  final _openNotes = TextEditingController();
  final _actual = TextEditingController();
  final _closeNotes = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final c = context.read<ShiftCubit>();
    c.loadCashbox();
    c.loadCurrentShift();
    c.loadShifts();
  }

  Map<String, dynamic> _mapOf(ShiftState s, String key) =>
      asMap(s.section(key));

  List<Map<String, dynamic>> _listOf(ShiftState s, String key) {
    final raw = s.section(key);
    return raw is List ? raw.cast<Map<String, dynamic>>() : const [];
  }

  Future<void> _openShift() async {
    final amount = double.tryParse(_opening.text.trim());
    if (amount == null || amount < 0) {
      snack(context, 'أدخل رصيد بداية صحيحاً', isError: true);
      return;
    }
    try {
      await context.read<ShiftCubit>().openShift(
        amount,
        _openNotes.text.trim(),
      );
      _opening.clear();
      _openNotes.clear();
      if (mounted) snack(context, 'تم فتح الوردية');
    } catch (e) {
      if (mounted) snack(context, userMessageOf(e), isError: true);
    }
  }

  Future<void> _closeShift(Map<String, dynamic> shift) async {
    final actual = double.tryParse(_actual.text.trim());
    if (actual == null || actual < 0) {
      snack(context, 'أدخل الرصيد الفعلي', isError: true);
      return;
    }
    // Server enforces the same rule; catch it early with a clear message.
    final summary = shift['summary'] is Map
        ? (shift['summary'] as Map).cast<String, dynamic>()
        : const <String, dynamic>{};
    final expected = numOf(summary['expected_cash'] ?? shift['expected_cash']);
    if (actual != expected && _closeNotes.text.trim().isEmpty) {
      snack(
        context,
        'يوجد فرق عن المتوقع (${money(expected)}) — اكتب سبب الفرق أولاً',
        isError: true,
      );
      return;
    }
    final ok = await confirmDialog(
      context,
      'إغلاق الوردية',
      'سيتم احتساب الفرق بين المتوقع والفعلي وتسوية الخزينة. تأكد من مراجعة الفرق.',
    );
    if (!ok || !mounted) return;
    try {
      final closed = await context.read<ShiftCubit>().closeShift(
        int.parse('${shift['id']}'),
        actual,
        _closeNotes.text.trim(),
      );
      _actual.clear();
      _closeNotes.clear();
      if (mounted) {
        snack(
          context,
          'تم إغلاق الوردية — الفرق: ${money(closed['difference'])}',
          isError: numOf(closed['difference']) != 0,
        );
      }
    } catch (e) {
      if (mounted) snack(context, userMessageOf(e), isError: true);
    }
  }

  Future<void> _manual(String type) async {
    final amount = TextEditingController();
    final notes = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          type == 'manual_in' ? 'إيراد نقدي يدوي' : 'مصروف نقدي يدوي',
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              formField(
                amount,
                'المبلغ',
                required: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              formField(notes, 'السبب / البيان'),
            ],
          ),
        ),
             actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () async {
                  try {
                    await context.read<ShiftCubit>().manualMovement(
                      type,
                      double.tryParse(amount.text) ?? 0,
                      notes.text.trim(),
                    );
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      snack(ctx, 'تم التسجيل في الخزينة');
                    }
                  } catch (e) {
                    if (ctx.mounted) snack(ctx, userMessageOf(e), isError: true);
                  }
                },
                child: const Text('تسجيل'),
              ),
            ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShiftCubit, ShiftState>(
      buildWhen: (p, c) =>
          p.cashbox != c.cashbox ||
          p.currentShift != c.currentShift ||
          p.shifts != c.shifts ||
          p.loadingKey != c.loadingKey,
      builder: (context, state) {
        final box = _mapOf(state, 'cashbox');
        final current = _mapOf(state, 'currentShift');
        final summary = asMap(current['summary']);
        final shifts = _listOf(state, 'shifts');
        final movements = box['recent_movements'] is List
            ? (box['recent_movements'] as List).cast<Map<String, dynamic>>()
            : const <Map<String, dynamic>>[];
        final hasShift = current.isNotEmpty && current['id'] != null;

        return Scaffold(
          appBar: AppBar(
            title: const Text('الخزينة والورديات'),
            actions: [
              IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
            ],
          ),
          body: state.isLoading('cashbox') && box.isEmpty
              ? const LoadingView()
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: KpiCard(
                            title: 'رصيد الخزينة الحالي',
                            value: money(box['balance']),
                            icon: Icons.account_balance_wallet,
                            subtitle:
                                'إجمالي داخل: ${money(box['total_in'])} · خارج: ${money(box['total_out'])}',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: KpiCard(
                            title: 'عدد الورديات',
                            value: fmtNum(box['shifts_count']),
                            icon: Icons.access_time,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (!hasShift)
                      SectionCard(
                        title: 'فتح وردية جديدة',
                        icon: Icons.play_circle_outline,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            formField(
                              _opening,
                              'رصيد بداية الوردية',
                              required: true,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),
                            formField(_openNotes, 'ملاحظات (اختياري)'),
                            FilledButton.icon(
                              onPressed: _openShift,
                              icon: const Icon(Icons.lock_open),
                              label: const Text('فتح الوردية'),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'لا يمكن إجراء مبيعات نقدية قبل فتح وردية.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      SectionCard(
                        title: 'الوردية الحالية #${current['id']}',
                        icon: Icons.lock_open,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _kv(
                              'رصيد الافتتاح',
                              money(current['opening_balance']),
                            ),
                            _kv('مبيعات نقدية', money(summary['cash_sales'])),
                            _kv('مبيعات بطاقة', money(summary['card_sales'])),
                            _kv('مبالغ مستردة', money(summary['refunds_cash'])),
                            _kv(
                              'مصروفات من الدرج',
                              money(summary['expenses_cash']),
                            ),
                            _kv(
                              'الرصيد المتوقع الآن',
                              money(summary['expected_cash']),
                            ),
                            const Divider(),
                            const Text(
                              'إغلاق الوردية',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            formField(
                              _actual,
                              'الرصيد الفعلي المعدود',
                              required: true,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),
                            formField(
                              _closeNotes,
                              'تفسير العجز أو الزيادة (مطلوب عند الفرق)',
                            ),
                            FilledButton.icon(
                              onPressed: () => _closeShift(current),
                              icon: const Icon(Icons.lock),
                              label: const Text('إغلاق الوردية'),
                            ),
                          ],
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _manual('manual_in'),
                            icon: const Icon(Icons.arrow_downward),
                            label: const Text('إيراد يدوي'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _manual('manual_out'),
                            icon: const Icon(Icons.arrow_upward),
                            label: const Text('صرف يدوي'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'سجل الورديات',
                      icon: Icons.history,
                      child: shifts.isEmpty
                          ? const EmptyView(message: 'لا توجد ورديات سابقة')
                          : Column(
                              children: shifts.map((s) {
                                final user = asMap(s['user']);
                                return ListTile(
                                  dense: true,
                                  title: Text(
                                    '${user['name'] ?? ''} — ${s['status'] ?? ''}',
                                  ),
                                  subtitle: Text(
                                    'افتتاح: ${money(s['opening_balance'])} · متوقع: ${money(s['expected_cash'])} · فعلي: ${money(s['actual_cash'])} · فرق: ${money(s['difference'])}',
                                  ),
                                  trailing: Text(
                                    '${s['closed_at'] ?? s['opened_at'] ?? ''}',
                                  ),
                                );
                              }).toList(),
                            ),
                    ),
                    SectionCard(
                      title: 'آخر حركات الخزينة',
                      icon: Icons.receipt_long_outlined,
                      child: movements.isEmpty
                          ? const EmptyView(message: 'لا توجد حركات بعد')
                          : Column(
                              children: movements.take(20).map((m) {
                                final user = asMap(m['user']);
                                final incoming = m['direction'] == 'in';
                                return ListTile(
                                  dense: true,
                                  leading: Icon(
                                    incoming
                                        ? Icons.arrow_downward
                                        : Icons.arrow_upward,
                                    color: incoming ? Colors.green : Colors.red,
                                  ),
                                  title: Text(
                                    '${m['type'] ?? ''} — ${money(m['amount'])}',
                                  ),
                                  subtitle: Text(
                                    '${m['notes'] ?? ''} · ${user['name'] ?? ''}',
                                  ),
                                  trailing: Text('${m['occurred_at'] ?? ''}'),
                                );
                              }).toList(),
                            ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _kv(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    ),
  );
}
