import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/features/auth/cubit/auth_cubit.dart';
import 'package:front/features/auth/cubit/auth_state.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';

class PharmaciesScreen extends StatefulWidget {
  const PharmaciesScreen({super.key});

  @override
  State<PharmaciesScreen> createState() => _PharmaciesScreenState();
}

class _PharmaciesScreenState extends State<PharmaciesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<SaasOpsCubit>().loadPharmacies(),
    );
  }

  bool get _isOwner {
    final s = context.read<AuthCubit>().state;
    return s is AuthAuthenticated && s.user.role == 'owner';
  }

  Future<void> _showForm({Map<String, dynamic>? existing}) async {
    final controllers = <String, TextEditingController>{
      for (final k in [
        'name',
        'trade_name',
        'code',
        'phone',
        'email',
        'country',
        'governorate',
        'city',
        'address',
        'tax_id',
        'license_no',
        'currency',
        'language',
        'timezone',
      ])
        k: TextEditingController(text: '${existing?[k] ?? ''}'),
    };
    String status = '${existing?['status'] ?? 'active'}';
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'إضافة صيدلية' : 'تعديل صيدلية'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'البيانات الأساسية',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  formField(
                    controllers['name']!,
                    'اسم الصيدلية',
                    required: true,
                  ),
                  formField(controllers['trade_name']!, 'الاسم التجاري'),
                  formField(
                    controllers['code']!,
                    'الكود',
                    hint: 'يُولَّد تلقائياً إن ترك فارغاً',
                  ),
                  formField(controllers['phone']!, 'الهاتف'),
                  formField(controllers['email']!, 'البريد الإلكتروني'),
                  const SizedBox(height: 8),
                  const Text(
                    'بيانات العنوان',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  formField(controllers['country']!, 'الدولة'),
                  formField(controllers['governorate']!, 'المحافظة'),
                  formField(controllers['city']!, 'المدينة'),
                  formField(controllers['address']!, 'العنوان التفصيلي'),
                  const SizedBox(height: 8),
                  const Text(
                    'البيانات التجارية والإعدادات',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  formField(controllers['tax_id']!, 'الرقم الضريبي'),
                  formField(controllers['license_no']!, 'رقم الترخيص'),
                  formField(controllers['currency']!, 'العملة', hint: 'EGP'),
                  formField(controllers['language']!, 'اللغة', hint: 'ar'),
                  formField(
                    controllers['timezone']!,
                    'المنطقة الزمنية',
                    hint: 'Africa/Cairo',
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(
                      labelText: 'الحالة',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'active', child: Text('نشطة')),
                      DropdownMenuItem(
                        value: 'suspended',
                        child: Text('موقوفة'),
                      ),
                    ],
                    onChanged: (v) =>
                        setDialogState(() => status = v ?? status),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () async {
                final data = <String, dynamic>{
                  for (final e in controllers.entries)
                    if (e.value.text.trim().isNotEmpty)
                      e.key: e.value.text.trim(),
                  'status': status,
                };
                try {
                  final cubit = context.read<SaasOpsCubit>();
                  if (existing == null) {
                    await cubit.createPharmacy(data);
                  } else {
                    await cubit.updatePharmacy(
                      int.parse('${existing['id']}'),
                      data,
                    );
                  }
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    snack(ctx, 'تم الحفظ بنجاح');
                  }
                } catch (e) {
                  if (ctx.mounted) snack(ctx, userMessageOf(e), isError: true);
                }
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _detail(Map<String, dynamic> p) async {
    final id = int.parse('${p['id']}');
    await context.read<SaasOpsCubit>().loadPharmacyDetail(id);
    if (!mounted) return;
    final detail = asMapSafe(
      context.read<SaasOpsCubit>().state.section('pharmacy:$id'),
    );
    final users = detail['users'] is List ? detail['users'] as List : const [];
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${p['name'] ?? 'صيدلية'}'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('الكود: ${p['code'] ?? ''}'),
                Text('الهاتف: ${p['phone'] ?? ''}'),
                Text('المدينة: ${p['city'] ?? ''}'),
                Text('الحالة: ${p['status'] ?? 'active'}'),
                Text('الموظفون: ${p['users_count'] ?? users.length}'),
                Text('المبيعات المسجلة: ${p['sales_count'] ?? ''}'),
                const Divider(),
                const Text(
                  'الموظفون',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                ...users.map((u) {
                  final user = (u as Map).cast<String, dynamic>();
                  return ListTile(
                    dense: true,
                    title: Text('${user['name'] ?? ''}'),
                    subtitle: Text(
                      '${user['email'] ?? ''} · ${user['role'] ?? ''}',
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> asMapSafe(dynamic v) =>
      v is Map<String, dynamic> ? v : const {};

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaasOpsCubit, SaasOpsState>(
      buildWhen: (p, c) =>
          p.section('pharmacies') != c.section('pharmacies') ||
          p.loadingKey != c.loadingKey ||
          p.errorKey != c.errorKey,
      builder: (context, state) {
        final raw = state.section('pharmacies');
        final list = raw is List ? raw.cast<Map<String, dynamic>>() : const [];
        return Scaffold(
          appBar: AppBar(
            title: const Text('إدارة الصيدليات'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => context.read<SaasOpsCubit>().loadPharmacies(),
              ),
            ],
          ),
          floatingActionButton: _isOwner
              ? FloatingActionButton.extended(
                  heroTag: 'pharmacies_fab',
                  onPressed: () => _showForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة صيدلية'),
                )
              : null,
          body: state.isLoading('pharmacies') && list.isEmpty
              ? const LoadingView()
              : list.isEmpty
              ? const EmptyView(message: 'لا توجد صيدليات بعد')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final p = list[i];
                    final suspended = p['status'] == 'suspended';
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            '${p['name'] ?? 'ص'}'.toString().characters.first,
                          ),
                        ),
                        title: Text(
                          '${p['name'] ?? ''}${p['trade_name'] != null ? ' — ${p['trade_name']}' : ''}',
                        ),
                        subtitle: Text(
                          'الكود: ${p['code'] ?? ''} · ${p['city'] ?? ''} · الموظفون: ${p['users_count'] ?? 0} · ${suspended ? 'موقوفة' : 'نشطة'}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.open_in_new),
                              tooltip: 'فتح',
                              onPressed: () => _detail(p),
                            ),
                            if (_isOwner)
                              IconButton(
                                icon: const Icon(Icons.edit_outlined),
                                tooltip: 'تعديل',
                                onPressed: () => _showForm(existing: p),
                              ),
                            IconButton(
                              icon: const Icon(Icons.swap_horiz),
                              tooltip: 'تعيين كصيدلية نشطة',
                              onPressed: () async {
                                await context
                                    .read<ActivePharmacyCubit>()
                                    .setActive(int.parse('${p['id']}'));
                                if (context.mounted) {
                                  snack(context, 'تم التبديل إلى ${p['name']}');
                                }
                              },
                            ),
                          ],
                        ),
                        onTap: () => _detail(p),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
