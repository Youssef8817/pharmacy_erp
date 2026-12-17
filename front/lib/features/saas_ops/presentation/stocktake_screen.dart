import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';

class StocktakeScreen extends StatefulWidget {
  const StocktakeScreen({super.key});

  @override
  State<StocktakeScreen> createState() => _StocktakeScreenState();
}

class _StocktakeScreenState extends State<StocktakeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<SaasOpsCubit>().loadStocktakes(),
    );
  }

  Future<void> _create() async {
    String type = 'full';
    final drugId = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('إنشاء جرد جديد'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(
                    labelText: 'نوع الجرد',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'full', child: Text('جرد كامل')),
                    DropdownMenuItem(value: 'partial', child: Text('جرد جزئي')),
                  ],
                  onChanged: (v) => setState(() => type = v ?? type),
                ),
                if (type == 'partial') ...[
                  const SizedBox(height: 12),
                  formField(
                    drugId,
                    'معرّف المنتج (لجرد جزئي)',
                    keyboardType: TextInputType.number,
                  ),
                ],
                const SizedBox(height: 8),
                const Text(
                  'سيتم التقاط كميات النظام الحالية لكل تشغيلة. لا يتغير المخزون إلا بعد اعتماد الفروقات.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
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
                  final created = await context
                      .read<SaasOpsCubit>()
                      .createStocktake({
                        'type': type,
                        if (type == 'partial' &&
                            int.tryParse(drugId.text.trim()) != null)
                          'drug_ids': [int.parse(drugId.text.trim())],
                      });
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    final id = int.tryParse('${created['id']}');
                    if (id != null) await _open(id);
                  }
                } catch (e) {
                  if (ctx.mounted) snack(ctx, userMessageOf(e), isError: true);
                }
              },
              child: const Text('إنشاء'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _open(int id) async {
    await context.read<SaasOpsCubit>().loadStocktakeDetail(id);
    if (!mounted) return;
    final controllers = <int, TextEditingController>{};
    final reasons = <int, TextEditingController>{};
    await showDialog<void>(
      context: context,
      builder: (ctx) => BlocBuilder<SaasOpsCubit, SaasOpsState>(
        bloc: context.read<SaasOpsCubit>(),
        buildWhen: (p, c) =>
            p.section('stocktake:$id') != c.section('stocktake:$id'),
        builder: (ctx, state) {
          final detail = asMap(state.section('stocktake:$id'));
          final items = asList(detail['items'], (m) => m);
          final status = '${detail['status'] ?? ''}';
          final approved = status == 'approved';
          return AlertDialog(
            title: Text('جرد #${detail['id'] ?? id} — $status'),
            content: SizedBox(
              width: 760,
              height: 520,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: items.isEmpty
                        ? const EmptyView(message: 'لا توجد أصناف في هذا الجرد')
                        : ListView.builder(
                            itemCount: items.length,
                            itemBuilder: (_, i) {
                              final item = items[i];
                              final itemId = int.parse('${item['id']}');
                              final drug = asMap(item['drug']);
                              final batch = asMap(item['batch']);
                              controllers.putIfAbsent(
                                itemId,
                                () => TextEditingController(
                                  text: item['actual_qty']?.toString() ?? '',
                                ),
                              );
                              reasons.putIfAbsent(
                                itemId,
                                () => TextEditingController(
                                  text: '${item['reason'] ?? ''}',
                                ),
                              );
                              final diff = item['difference'];
                              return ListTile(
                                title: Text(
                                  '${drug['name_ar'] ?? item['drug_id']} · ${batch['batch_no'] ?? ''}',
                                ),
                                subtitle: Text(
                                  'النظام: ${item['system_qty']} · الفرق: ${diff ?? '—'} · قيمة الفرق: ${money(item['cost_value'])}',
                                ),
                                trailing: SizedBox(
                                  width: 220,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: controllers[itemId],
                                          enabled: !approved,
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(
                                            labelText: 'الفعلي',
                                            isDense: true,
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: TextField(
                                          controller: reasons[itemId],
                                          enabled: !approved,
                                          decoration: const InputDecoration(
                                            labelText: 'سبب الفرق',
                                            isDense: true,
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            actions: [
              if (!approved && status != 'cancelled') ...[
                TextButton(
                  onPressed: () async {
                    try {
                      await context.read<SaasOpsCubit>().cancelStocktake(id);
                      if (ctx.mounted) Navigator.pop(ctx);
                    } catch (e) {
                      if (ctx.mounted) {
                        snack(ctx, userMessageOf(e), isError: true);
                      }
                    }
                  },
                  child: const Text('إلغاء الجرد'),
                ),
                OutlinedButton(
                  onPressed: () async {
                    final payload = <Map<String, dynamic>>[];
                    controllers.forEach((itemId, c) {
                      final actual = int.tryParse(c.text.trim());
                      if (actual != null) {
                        payload.add({
                          'stocktake_item_id': itemId,
                          'actual_qty': actual,
                          if (reasons[itemId]!.text.trim().isNotEmpty)
                            'reason': reasons[itemId]!.text.trim(),
                        });
                      }
                    });
                    try {
                      await context.read<SaasOpsCubit>().recordStocktake(
                        id,
                        payload,
                      );
                      if (ctx.mounted) {
                        snack(ctx, 'تم حفظ العدّ — راجع الفروقات ثم اعتمد');
                      }
                    } catch (e) {
                      if (ctx.mounted) {
                        snack(ctx, userMessageOf(e), isError: true);
                      }
                    }
                  },
                  child: const Text('حفظ العدّ'),
                ),
                FilledButton(
                  onPressed: () async {
                    final ok = await confirmDialog(
                      context,
                      'اعتماد الجرد',
                      'سيتم تطبيق الفروقات على المخزون فوراً وتسجيل حركات مخزنية. لا يمكن التراجع.',
                    );
                    if (!ok || !mounted) return;
                    try {
                      await context.read<SaasOpsCubit>().approveStocktake(id);
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                        snack(ctx, 'تم اعتماد الجرد وتعديل المخزون');
                      }
                    } catch (e) {
                      if (ctx.mounted) {
                        snack(ctx, userMessageOf(e), isError: true);
                      }
                    }
                  },
                  child: const Text('اعتماد الجرد'),
                ),
              ] else
                FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إغلاق'),
                ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaasOpsCubit, SaasOpsState>(
      buildWhen: (p, c) =>
          p.section('stocktakes') != c.section('stocktakes') ||
          p.loadingKey != c.loadingKey,
      builder: (context, state) {
        final raw = state.section('stocktakes');
        final list = raw is List ? raw.cast<Map<String, dynamic>>() : const [];
        return Scaffold(
          appBar: AppBar(
            title: const Text('الجرد'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => context.read<SaasOpsCubit>().loadStocktakes(),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'stocktake_fab',
            onPressed: _create,
            icon: const Icon(Icons.add),
            label: const Text('جرد جديد'),
          ),
          body: state.isLoading('stocktakes') && list.isEmpty
              ? const LoadingView()
              : list.isEmpty
              ? const EmptyView(message: 'لا توجد عمليات جرد')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final t = list[i];
                    final user = asMap(t['user']);
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.fact_check_outlined),
                        title: Text('جرد #${t['id']} — ${t['type'] ?? ''}'),
                        subtitle: Text(
                          'المسؤول: ${user['name'] ?? ''} · الأصناف: ${t['items_count'] ?? ''} · الحالة: ${t['status'] ?? ''} · ${t['created_at'] ?? ''}',
                        ),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () => _open(int.parse('${t['id']}')),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
