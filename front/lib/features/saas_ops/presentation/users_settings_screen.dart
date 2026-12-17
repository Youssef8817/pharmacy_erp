import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/features/auth/cubit/auth_cubit.dart';
import 'package:front/features/auth/cubit/auth_state.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';
import 'package:go_router/go_router.dart';

const _roleLabels = {
  'owner': 'مالك النظام',
  'pharmacist': 'صيدلي',
  'cashier': 'كاشير',
};

const _permissionLabels = {
  'dashboard': 'لوحة التحكم',
  'pharmacies': 'إدارة الصيدليات',
  'pos': 'نقطة البيع',
  'products': 'المنتجات',
  'inventory': 'المخزون',
  'purchases': 'المشتريات',
  'suppliers': 'الموردون',
  'returns': 'المرتجعات',
  'stocktaking': 'الجرد',
  'cashbox': 'الخزينة والورديات',
  'financials': 'الإدارة المالية',
  'reports': 'التقارير',
  'users': 'المستخدمون',
  'settings': 'الإعدادات',
};

class UsersSettingsScreen extends StatefulWidget {
  const UsersSettingsScreen({super.key});

  @override
  State<UsersSettingsScreen> createState() => _UsersSettingsScreenState();
}

class _UsersSettingsScreenState extends State<UsersSettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = context.read<SaasOpsCubit>();
      c.loadUsers();
      c.loadSettings();
      c.loadActivityLogs();
      c.loadPharmacies();
    });
  }

  bool get _isOwner {
    final s = context.read<AuthCubit>().state;
    return s is AuthAuthenticated && s.user.role == 'owner';
  }

  int? get _currentUserId {
    final s = context.read<AuthCubit>().state;
    return s is AuthAuthenticated ? s.user.id : null;
  }

  Future<void> _showUserForm({Map<String, dynamic>? existing}) async {
    final activeState = context.read<ActivePharmacyCubit>().state;
    final pharmacies = activeState.pharmacies;
    final name = TextEditingController(text: '${existing?['name'] ?? ''}');
    final email = TextEditingController(text: '${existing?['email'] ?? ''}');
    final phone = TextEditingController(text: '${existing?['phone'] ?? ''}');
    final password = TextEditingController();
    String role = '${existing?['role'] ?? 'cashier'}';
    int? pharmacyId = existing != null
        ? int.tryParse('${existing['pharmacy_id']}')
        : (activeState.activeId ??
              (pharmacies.isEmpty ? null : pharmacies.first.id));
    final perms = <String, bool>{
      for (final k in _permissionLabels.keys)
        k: existing != null
            ? ((existing['permissions'] as Map?)?[k] == true)
            : false,
    };
    // For new users, empty means "role defaults"; toggles only send deviations
    // the admin explicitly set. We start from role defaults for clarity.
    if (existing == null) {
      perms.addAll({
        'dashboard': true,
        'pos': true,
        'inventory': true,
        'cashbox': true,
      });
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'إضافة مستخدم' : 'تعديل مستخدم'),
          content: SizedBox(
            width: 540,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  formField(name, 'الاسم', required: true),
                  formField(email, 'البريد الإلكتروني', required: true),
                  formField(phone, 'الهاتف'),
                  formField(
                    password,
                    existing == null
                        ? 'كلمة المرور المؤقتة'
                        : 'كلمة مرور جديدة (اختياري)',
                    required: existing == null,
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: role,
                    decoration: const InputDecoration(
                      labelText: 'الدور',
                      border: OutlineInputBorder(),
                    ),
                    items: _roleLabels.entries
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => role = v ?? role),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: pharmacyId,
                    decoration: const InputDecoration(
                      labelText: 'الصيدلية',
                      border: OutlineInputBorder(),
                    ),
                    items: pharmacies
                        .map(
                          (p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(p.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => pharmacyId = v),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'صلاحيات مخصصة (تُلغى الافتراضية عند الحفظ)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ..._permissionLabels.entries.map(
                    (e) => SwitchListTile(
                      dense: true,
                      title: Text(e.value),
                      value: perms[e.key] ?? false,
                      onChanged: (v) => setState(() => perms[e.key] = v),
                    ),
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
                  'name': name.text.trim(),
                  'email': email.text.trim(),
                  if (phone.text.trim().isNotEmpty) 'phone': phone.text.trim(),
                  if (password.text.trim().isNotEmpty)
                    'password': password.text.trim(),
                  'role': role,
                  'pharmacy_id': ?pharmacyId,
                  'permissions': perms,
                };
                try {
                  final cubit = context.read<SaasOpsCubit>();
                  if (existing == null) {
                    await cubit.createUser(data);
                  } else {
                    await cubit.updateUser(
                      int.parse('${existing['id']}'),
                      data,
                    );
                  }
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    snack(ctx, 'تم الحفظ');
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

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المستخدمون والإعدادات'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'المستخدمون'),
              Tab(text: 'الإعدادات'),
            ],
          ),
        ),
        body: TabBarView(children: [_usersTab(), _settingsTab()]),
      ),
    );
  }

  Widget _usersTab() {
    return BlocBuilder<SaasOpsCubit, SaasOpsState>(
      buildWhen: (p, c) => p.section('users') != c.section('users'),
      builder: (context, state) {
        final raw = state.section('users');
        final list = raw is List ? raw.cast<Map<String, dynamic>>() : const [];
        return Scaffold(
          floatingActionButton: _isOwner
              ? FloatingActionButton.extended(
                  heroTag: 'users_settings_fab',
                  onPressed: () => _showUserForm(),
                  icon: const Icon(Icons.person_add_outlined),
                  label: const Text('إضافة مستخدم'),
                )
              : null,
          body: state.isLoading('users') && list.isEmpty
              ? const LoadingView()
              : list.isEmpty
              ? const EmptyView(
                  message: 'لا يوجد مستخدمون (أو صلاحية المالك مطلوبة)',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final u = list[i];
                    final pharmacy = asMap(u['pharmacy']);
                    final suspended = u['status'] == 'suspended';
                    final isSelf = int.tryParse('${u['id']}') == _currentUserId;
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            '${u['name'] ?? 'م'}'.toString().characters.first,
                          ),
                        ),
                        title: Text('${u['name'] ?? ''}'),
                        subtitle: Text(
                          '${u['email'] ?? ''} · ${_roleLabels[u['role']] ?? u['role'] ?? ''} · ${pharmacy['name'] ?? ''} · آخر دخول: ${u['last_login_at'] ?? '—'}${suspended ? ' · موقوف' : ''}',
                        ),
                        trailing: _isOwner
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () => _showUserForm(existing: u),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      suspended ? Icons.lock_open : Icons.block,
                                      color: suspended
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                    tooltip: suspended ? 'تفعيل' : 'إيقاف',
                                    onPressed: isSelf
                                        ? null
                                        : () async {
                                            try {
                                              final cubit = context
                                                  .read<SaasOpsCubit>();
                                              if (suspended) {
                                                await cubit.updateUser(
                                                  int.parse('${u['id']}'),
                                                  {'status': 'active'},
                                                );
                                              } else {
                                                await cubit.suspendUser(
                                                  int.parse('${u['id']}'),
                                                );
                                              }
                                            } catch (e) {
                                              if (context.mounted) {
                                                snack(
                                                  context,
                                                  userMessageOf(e),
                                                  isError: true,
                                                );
                                              }
                                            }
                                          },
                                  ),
                                ],
                              )
                            : null,
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _settingsTab() {
    return BlocBuilder<SaasOpsCubit, SaasOpsState>(
      buildWhen: (p, c) =>
          p.section('settings') != c.section('settings') ||
          p.section('activityLogs') != c.section('activityLogs'),
      builder: (context, state) {
        final data = asMap(state.section('settings'));
        final settings = asMap(data['settings']);
        final pharmacy = asMap(data['pharmacy']);
        final logsRaw = state.section('activityLogs');
        final logs = logsRaw is List
            ? logsRaw.cast<Map<String, dynamic>>()
            : const <Map<String, dynamic>>[];
        final currency = TextEditingController(
          text: '${pharmacy['currency'] ?? 'EGP'}',
        );
        final timezone = TextEditingController(
          text: '${pharmacy['timezone'] ?? 'Africa/Cairo'}',
        );
        final maxDiscount = TextEditingController(
          text: '${settings['max_discount_percent'] ?? 100}',
        );
        final footer = TextEditingController(
          text: '${settings['invoice_footer'] ?? ''}',
        );
        bool requireShift = settings['require_shift_for_pos'] == true;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SectionCard(
              title: 'إعدادات عامة — ${pharmacy['name'] ?? ''}',
              icon: Icons.settings_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  formField(currency, 'العملة', hint: 'EGP'),
                  formField(timezone, 'المنطقة الزمنية', hint: 'Africa/Cairo'),
                  StatefulBuilder(
                    builder: (ctx, setState) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SwitchListTile(
                          title: const Text(
                            'إلزام فتح وردية قبل البيع (لغير الكاشير أيضاً)',
                          ),
                          subtitle: const Text(
                            'الكاشير مُلزم دائماً بالوردية للبيع النقدي',
                          ),
                          value: requireShift,
                          onChanged: _isOwner
                              ? (v) => setState(() => requireShift = v)
                              : null,
                        ),
                        formField(
                          maxDiscount,
                          'الحد الأقصى للخصم (%)',
                          keyboardType: TextInputType.number,
                        ),
                        formField(footer, 'ذيل الفاتورة'),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: _isOwner
                              ? () async {
                                  try {
                                    await context
                                        .read<SaasOpsCubit>()
                                        .updateSettings({
                                          'currency': currency.text.trim(),
                                          'timezone': timezone.text.trim(),
                                          'settings': {
                                            'require_shift_for_pos':
                                                requireShift,
                                            'max_discount_percent':
                                                double.tryParse(
                                                  maxDiscount.text,
                                                ) ??
                                                100,
                                            'invoice_footer': footer.text
                                                .trim(),
                                          },
                                        });
                                    if (context.mounted) {
                                      snack(context, 'تم حفظ الإعدادات');
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      snack(
                                        context,
                                        userMessageOf(e),
                                        isError: true,
                                      );
                                    }
                                  }
                                }
                              : null,
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('حفظ الإعدادات'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SectionCard(
              title: 'الباقة والاشتراك',
              icon: Icons.subscriptions_outlined,
              child: Text(
                'الباقة: ${asMap(data['subscription'])['plan'] ?? ''} · الحالة: ${asMap(data['subscription'])['status'] ?? ''} · التجديد: ${asMap(data['subscription'])['renewal_date'] ?? '—'}',
              ),
            ),
            SectionCard(
              title: 'تكامل Medicine Finder',
              icon: Icons.travel_explore_outlined,
              child: Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.go('/reservations'),
                    icon: const Icon(Icons.bookmark_outline),
                    label: const Text('الحجوزات'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/search-insights'),
                    icon: const Icon(Icons.insights_outlined),
                    label: const Text('رؤى البحث'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/branches'),
                    icon: const Icon(Icons.sync_outlined),
                    label: const Text('مزامنة النشر'),
                  ),
                ],
              ),
            ),
            SectionCard(
              title: 'سجل نشاط المستخدمين',
              icon: Icons.history,
              child: logs.isEmpty
                  ? const EmptyView(message: 'لا توجد أنشطة مسجلة بعد')
                  : Column(
                      children: logs.map((l) {
                        final user = asMap(l['user']);
                        return ListTile(
                          dense: true,
                          title: Text('${l['action'] ?? ''}'),
                          subtitle: Text(
                            '${user['name'] ?? ''} · ${l['created_at'] ?? ''}',
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ],
        );
      },
    );
  }
}
