import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/core/widgets/saas_widgets.dart';
import 'package:front/core/widgets/states.dart';
import 'package:front/features/auth/cubit/auth_cubit.dart';
import 'package:front/features/auth/cubit/auth_state.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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

const _permissionKeys = [
  'dashboard',
  'pharmacies',
  'pos',
  'products',
  'inventory',
  'purchases',
  'suppliers',
  'returns',
  'stocktaking',
  'cashbox',
  'financials',
  'reports',
  'users',
  'settings',
];

class UsersSettingsScreen extends StatefulWidget {
  const UsersSettingsScreen({super.key});

  @override
  State<UsersSettingsScreen> createState() => _UsersSettingsScreenState();
}

class _UsersSettingsScreenState extends State<UsersSettingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = context.read<SaasOpsCubit>();
      c.loadUsers();
      c.loadSettings();
      c.loadActivityLogs();
      c.loadPharmacies();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool get _isOwner {
    final s = context.read<AuthCubit>().state;
    return s is AuthAuthenticated && s.user.role == 'owner';
  }

  bool get _canManageUsers {
    final s = context.read<AuthCubit>().state;
    return s is AuthAuthenticated && s.user.hasPermission('users');
  }

  bool get _canManageSettings {
    final s = context.read<AuthCubit>().state;
    return s is AuthAuthenticated && s.user.hasPermission('settings');
  }

  int? get _currentUserId {
    final s = context.read<AuthCubit>().state;
    return s is AuthAuthenticated ? s.user.id : null;
  }

  Future<void> _showUserForm({Map<String, dynamic>? existing}) async {
    if (!_isOwner && !_canManageUsers) {
      if (context.mounted) {
        snack(context, 'ليس لديك صلاحية إدارة المستخدمين', isError: true);
      }
      return;
    }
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
      for (final k in _permissionKeys)
        k: existing != null
            ? ((existing['permissions'] as Map?)?[k] == true)
            : _defaultPermissionForRole(k, role),
    };

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'إضافة مستخدم' : 'تعديل مستخدم'),
          contentPadding: EdgeInsets.zero,
          content: SizedBox(
            width: 600,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(DesignTokens.cardPadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildFormField(
                    name,
                    'الاسم',
                    required: true,
                    icon: LucideIcons.user,
                  ),
                  _buildFormField(
                    email,
                    'البريد الإلكتروني',
                    required: true,
                    icon: LucideIcons.mail,
                  ),
                  _buildFormField(phone, 'الهاتف', icon: LucideIcons.phone),
                  _buildFormField(
                    password,
                    existing == null
                        ? 'كلمة المرور المؤقتة'
                        : 'كلمة مرور جديدة (اختياري)',
                    required: existing == null,
                    obscureText: true,
                    icon: LucideIcons.lock,
                  ),
                  _buildDropdownField<String>(
                    label: 'الدور',
                    value: role,
                    items: _roleLabels.entries
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => role = v ?? role),
                    icon: LucideIcons.badge,
                  ),
                  SizedBox(height: DesignTokens.space3),
                  _buildDropdownField<int>(
                    label: 'الصيدلية',
                    value: pharmacyId,
                    items: pharmacies
                        .map(
                          (p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(p.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => pharmacyId = v),
                    icon: LucideIcons.store,
                  ),
                  SizedBox(height: DesignTokens.space4),
                  Row(
                    children: [
                      Icon(
                        LucideIcons.shield,
                        size: DesignTokens.iconSm,
                        color: AppColors.electricTeal,
                      ),
                      SizedBox(width: DesignTokens.space2),
                      Text(
                        'صلاحيات مخصصة (تُلغى الافتراضية عند الحفظ)',
                        style: TextStyle(
                          fontWeight: DesignTokens.weightBold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: DesignTokens.space2),
                  ..._permissionKeys.map(
                    (key) => SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        _permissionLabels[key]!,
                        style: TextStyle(fontSize: 13),
                      ),
                      value: perms[key] ?? false,
                      onChanged: (v) => setState(() => perms[key] = v),
                      activeThumbColor: AppColors.electricTeal,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('إلغاء'),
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
                  'pharmacy_id': pharmacyId,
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
              child: Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  bool _defaultPermissionForRole(String key, String role) {
    switch (role) {
      case 'owner':
        return true;
      case 'pharmacist':
        return !['pharmacies', 'users', 'settings'].contains(key);
      case 'cashier':
        return ['dashboard', 'pos', 'inventory', 'cashbox'].contains(key);
      default:
        return false;
    }
  }

  Widget _buildFormField(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool obscureText = false,
    IconData? icon,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: DesignTokens.space3),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          prefixIcon: icon != null
              ? Icon(icon, size: DesignTokens.iconMd)
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
          ),
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    IconData? icon,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: DesignTokens.space3),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null
              ? Icon(icon, size: DesignTokens.iconMd)
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
          ),
          isDense: true,
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('المستخدمون والإعدادات'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(
              icon: Icon(LucideIcons.users, size: DesignTokens.iconSm),
              text: 'المستخدمون',
            ),
            Tab(
              icon: Icon(LucideIcons.settings, size: DesignTokens.iconSm),
              text: 'الإعدادات',
            ),
            Tab(
              icon: Icon(LucideIcons.shield, size: DesignTokens.iconSm),
              text: 'مصفوفة الصلاحيات',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_usersTab(), _settingsTab(), _permissionsMatrixTab()],
      ),
      floatingActionButton: _canManageUsers
          ? FloatingActionButton.extended(
              heroTag: 'users_settings_fab',
              onPressed: () => _showUserForm(),
              icon: Icon(LucideIcons.userPlus, size: DesignTokens.iconSm),
              label: Text('إضافة مستخدم'),
            )
          : null,
    );
  }

  Widget _usersTab() {
    return BlocBuilder<SaasOpsCubit, SaasOpsState>(
      buildWhen: (p, c) => p.section('users') != c.section('users'),
      builder: (context, state) {
        final raw = state.section('users');
        final list = raw is List
            ? raw.cast<Map<String, dynamic>>()
            : <Map<String, dynamic>>[];

        if (state.isLoading('users') && list.isEmpty) {
          return LoadingState(message: 'جاري تحميل المستخدمين...');
        }

        if (list.isEmpty) {
          return EmptyState(
            icon: LucideIcons.users,
            title: 'لا يوجد مستخدمون',
            message: 'ابدأ بإضافة أول مستخدم للنظام',
            actionLabel: 'إضافة مستخدم',
            onAction: _canManageUsers ? () => _showUserForm() : null,
          );
        }

        return RefreshIndicator(
          onRefresh: () async => context.read<SaasOpsCubit>().loadUsers(),
          child: ListView.builder(
            padding: EdgeInsets.all(DesignTokens.screenPadding),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final u = list[i];
              final pharmacy = asMap(u['pharmacy']);
              final suspended = u['status'] == 'suspended';
              final isSelf = int.tryParse('${u['id']}') == _currentUserId;
              final lastLogin = u['last_login_at'];

              return _AnimatedUserTile(
                key: ValueKey(u['id']),
                user: u,
                pharmacy: pharmacy,
                suspended: suspended,
                isSelf: isSelf,
                lastLogin: lastLogin,
                canManageUsers: _canManageUsers,
                onEdit: () => _showUserForm(existing: u),
                onToggleStatus: isSelf
                    ? null
                    : () async {
                        try {
                          final cubit = context.read<SaasOpsCubit>();
                          if (suspended) {
                            await cubit.updateUser(int.parse('${u['id']}'), {
                              'status': 'active',
                            });
                          } else {
                            await cubit.suspendUser(int.parse('${u['id']}'));
                          }
                          if (context.mounted)
                            snack(
                              context,
                              suspended
                                  ? 'تم تفعيل المستخدم'
                                  : 'تم إيقاف المستخدم',
                            );
                        } catch (e) {
                          if (context.mounted)
                            snack(context, userMessageOf(e), isError: true);
                        }
                      },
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
            : <Map<String, dynamic>>[];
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

        return RefreshIndicator(
          onRefresh: () async => context.read<SaasOpsCubit>().loadSettings(),
          child: ListView(
            padding: EdgeInsets.all(DesignTokens.screenPadding),
            children: [
              Card(
                child: Padding(
                  padding: EdgeInsets.all(DesignTokens.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.settings,
                            size: DesignTokens.iconMd,
                            color: AppColors.electricTeal,
                          ),
                          SizedBox(width: DesignTokens.space2),
                          Text(
                            'إعدادات عامة — ${pharmacy['name'] ?? ''}',
                            style: TextStyle(
                              fontWeight: DesignTokens.weightBold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: DesignTokens.space4),
                      _buildFormField(
                        currency,
                        'العملة',
                        icon: LucideIcons.dollarSign,
                      ),
                      _buildFormField(
                        timezone,
                        'المنطقة الزمنية',
                        icon: LucideIcons.globe,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'إلزام فتح وردية قبل البيع (لغير الكاشير أيضاً)',
                          style: TextStyle(fontSize: 13),
                        ),
                        subtitle: Text(
                          'الكاشير مُلزم دائماً بالوردية للبيع النقدي',
                          style: TextStyle(fontSize: 11),
                        ),
                        value: requireShift,
                        onChanged: _canManageSettings
                            ? (v) => setState(() => requireShift = v)
                            : null,
                        activeThumbColor: AppColors.electricTeal,
                      ),
                      _buildFormField(
                        maxDiscount,
                        'الحد الأقصى للخصم (%)',
                        icon: LucideIcons.percent,
                        keyboardType: TextInputType.number,
                      ),
                      _buildFormField(
                        footer,
                        'ذيل الفاتورة',
                        icon: LucideIcons.fileText,
                      ),
                      SizedBox(height: DesignTokens.space3),
                      FilledButton.icon(
                        onPressed: _canManageSettings
                            ? () async {
                                try {
                                  await context
                                      .read<SaasOpsCubit>()
                                      .updateSettings({
                                        'currency': currency.text.trim(),
                                        'timezone': timezone.text.trim(),
                                        'settings': {
                                          'require_shift_for_pos': requireShift,
                                          'max_discount_percent':
                                              double.tryParse(
                                                maxDiscount.text,
                                              ) ??
                                              100,
                                          'invoice_footer': footer.text.trim(),
                                        },
                                      });
                                  if (context.mounted)
                                    snack(context, 'تم حفظ الإعدادات');
                                } catch (e) {
                                  if (context.mounted)
                                    snack(
                                      context,
                                      userMessageOf(e),
                                      isError: true,
                                    );
                                }
                              }
                            : null,
                        icon: Icon(LucideIcons.save, size: DesignTokens.iconSm),
                        label: Text('حفظ الإعدادات'),
                        style: FilledButton.styleFrom(
                          minimumSize: Size(double.infinity, 48),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: DesignTokens.space4),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(DesignTokens.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.creditCard,
                            size: DesignTokens.iconMd,
                            color: AppColors.electricTeal,
                          ),
                          SizedBox(width: DesignTokens.space2),
                          Text(
                            'الباقة والاشتراك',
                            style: TextStyle(
                              fontWeight: DesignTokens.weightBold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: DesignTokens.space3),
                      _InfoRow(
                        'الباقة',
                        asMap(data['subscription'])['plan'] ?? '—',
                      ),
                      _InfoRow(
                        'الحالة',
                        asMap(data['subscription'])['status'] ?? '—',
                      ),
                      _InfoRow(
                        'تاريخ التجديد',
                        asMap(data['subscription'])['renewal_date'] ?? '—',
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: DesignTokens.space4),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(DesignTokens.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.mapPin,
                            size: DesignTokens.iconMd,
                            color: AppColors.electricTeal,
                          ),
                          SizedBox(width: DesignTokens.space2),
                          Text(
                            'تكامل Medicine Finder',
                            style: TextStyle(
                              fontWeight: DesignTokens.weightBold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: DesignTokens.space3),
                      Wrap(
                        spacing: DesignTokens.space2,
                        runSpacing: DesignTokens.space2,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => context.go('/reservations'),
                            icon: Icon(
                              LucideIcons.bookmark,
                              size: DesignTokens.iconSm,
                            ),
                            label: Text('الحجوزات'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => context.go('/search-insights'),
                            icon: Icon(
                              LucideIcons.barChart,
                              size: DesignTokens.iconSm,
                            ),
                            label: Text('رؤى البحث'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: DesignTokens.space4),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(DesignTokens.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.history,
                            size: DesignTokens.iconMd,
                            color: AppColors.electricTeal,
                          ),
                          SizedBox(width: DesignTokens.space2),
                          Text(
                            'سجل نشاط المستخدمين',
                            style: TextStyle(
                              fontWeight: DesignTokens.weightBold,
                              fontSize: 16,
                            ),
                          ),
                          Spacer(),
                          if (logs.isNotEmpty)
                            Text(
                              '${logs.length} نشاط',
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: DesignTokens.space3),
                      logs.isEmpty
                          ? EmptyState(
                              icon: LucideIcons.history,
                              title: 'لا توجد أنشطة',
                              message: 'سيظهر هنا سجل نشاط المستخدمين',
                              iconSize: 48,
                            )
                          : Column(
                              children: logs.take(20).map((l) {
                                final user = asMap(l['user']);
                                return ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: Container(
                                    padding: EdgeInsets.all(
                                      DesignTokens.space2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.electricTeal.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        DesignTokens.radiusSm,
                                      ),
                                    ),
                                    child: Icon(
                                      LucideIcons.activity,
                                      size: DesignTokens.iconSm,
                                      color: AppColors.electricTeal,
                                    ),
                                  ),
                                  title: Text(
                                    l['action'] ?? '',
                                    style: TextStyle(
                                      fontWeight: DesignTokens.weightMedium,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${user['name'] ?? ''} · ${l['created_at'] ?? ''}',
                                    style: TextStyle(fontSize: 11),
                                  ),
                                );
                              }).toList(),
                            ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _permissionsMatrixTab() {
    final roles = ['owner', 'pharmacist', 'cashier'];

    return RefreshIndicator(
      onRefresh: () async => context.read<SaasOpsCubit>().loadUsers(),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(DesignTokens.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(DesignTokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          LucideIcons.shield,
                          size: DesignTokens.iconMd,
                          color: AppColors.electricTeal,
                        ),
                        SizedBox(width: DesignTokens.space2),
                        Text(
                          'مصفوفة الصلاحيات حسب الدور',
                          style: TextStyle(
                            fontWeight: DesignTokens.weightBold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: DesignTokens.space3),
                    Text(
                      'الصلاحية الفعلية = افتراضي الدور + تجاوزات المستخدم. المالك يملك جميع الصلاحيات دائماً.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: DesignTokens.space4),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          AppColors.electricTeal.withValues(alpha: 0.1),
                        ),
                        columns: [
                          DataColumn(
                            label: Text(
                              'الصلاحية',
                              style: TextStyle(
                                fontWeight: DesignTokens.weightBold,
                              ),
                            ),
                          ),
                          ...roles.map(
                            (r) => DataColumn(
                              label: Text(
                                _roleLabels[r]!,
                                style: TextStyle(
                                  fontWeight: DesignTokens.weightBold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                        rows: _permissionKeys.map((key) {
                          return DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  _permissionLabels[key]!,
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                              ...roles.map((role) {
                                final enabled = _defaultPermissionForRole(
                                  key,
                                  role,
                                );
                                return DataCell(
                                  Center(
                                    child: Icon(
                                      enabled
                                          ? LucideIcons.checkCircle2
                                          : LucideIcons.xCircle,
                                      size: 20,
                                      color: enabled
                                          ? AppColors.successGreen
                                          : AppColors.errorCoral,
                                    ),
                                  ),
                                );
                              }),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: DesignTokens.space4),
            Card(
              child: Padding(
                padding: EdgeInsets.all(DesignTokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          LucideIcons.info,
                          size: DesignTokens.iconMd,
                          color: AppColors.electricTeal,
                        ),
                        SizedBox(width: DesignTokens.space2),
                        Text(
                          'ملاحظات هامة',
                          style: TextStyle(
                            fontWeight: DesignTokens.weightBold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: DesignTokens.space3),
                    _NoteItem(
                      'الصلاحية ثنائية (مفعلة/معطلة) لكل قسم من 14 قسماً',
                    ),
                    _NoteItem(
                      'الفعلي = افتراضي الدور ثم تجاوزات المستخدم الصريحة',
                    ),
                    _NoteItem(
                      'الكاشير افتراضياً: لوحة التحكم، نقطة البيع، المخزون، الخزينة فقط',
                    ),
                    _NoteItem(
                      'الصيدلي افتراضياً: جميع ما عدا إدارة الصيدليات، المستخدمين، الإعدادات',
                    ),
                    _NoteItem(
                      'المالك يملك جميع الصلاحيات ولا يمكن تعديل صلاحياته',
                    ),
                    _NoteItem(
                      'التعطيل يمنع الجلسات الجديدة ويلغي الحالية فوراً',
                    ),
                    _NoteItem(
                      'لا يمكن للمستخدم تعديل صلاحياته الذاتية نحو الأعلى',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedUserTile extends StatefulWidget {
  final Map<String, dynamic> user;
  final Map<String, dynamic> pharmacy;
  final bool suspended;
  final bool isSelf;
  final String? lastLogin;
  final bool canManageUsers;
  final VoidCallback onEdit;
  final VoidCallback? onToggleStatus;

  const _AnimatedUserTile({
    super.key,
    required this.user,
    required this.pharmacy,
    required this.suspended,
    required this.isSelf,
    this.lastLogin,
    required this.canManageUsers,
    required this.onEdit,
    this.onToggleStatus,
  });

  @override
  State<_AnimatedUserTile> createState() => _AnimatedUserTileState();
}

class _AnimatedUserTileState extends State<_AnimatedUserTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Card(
          margin: EdgeInsets.only(bottom: DesignTokens.space3),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: DesignTokens.cardPadding,
              vertical: DesignTokens.space3,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final leading = CircleAvatar(
                  backgroundColor: AppColors.electricTeal.withValues(
                    alpha: 0.1,
                  ),
                  child: Text(
                    '${widget.user['name'] ?? 'م'}'.toString().characters.first,
                    style: TextStyle(
                      fontWeight: DesignTokens.weightBold,
                      color: AppColors.electricTeal,
                    ),
                  ),
                );
                final details = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${widget.user['name'] ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: DesignTokens.weightSemiBold),
                    ),
                    SizedBox(height: DesignTokens.space1),
                    Text(
                      '${widget.user['email'] ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12),
                    ),
                    SizedBox(height: DesignTokens.space1),
                    Wrap(
                      spacing: DesignTokens.space2,
                      runSpacing: DesignTokens.space1,
                      children: [
                        _RoleChip(role: widget.user['role'] ?? ''),
                        _PharmacyChip(name: widget.pharmacy['name'] ?? ''),
                        if (widget.suspended)
                          _StatusChip(
                            label: 'موقوف',
                            color: AppColors.warningAmber,
                            icon: LucideIcons.lock,
                          )
                        else
                          _StatusChip(
                            label: 'نشط',
                            color: AppColors.successGreen,
                            icon: LucideIcons.checkCircle2,
                          ),
                        if (widget.lastLogin != null)
                          _StatusChip(
                            label: 'آخر دخول: ${widget.lastLogin}',
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                            icon: LucideIcons.clock,
                          ),
                      ],
                    ),
                  ],
                );
                final actions = widget.canManageUsers
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              LucideIcons.edit2,
                              size: DesignTokens.iconMd,
                            ),
                            onPressed: widget.onEdit,
                            tooltip: 'تعديل',
                          ),
                          IconButton(
                            icon: Icon(
                              widget.suspended
                                  ? LucideIcons.lockOpen
                                  : LucideIcons.lock,
                              size: DesignTokens.iconMd,
                              color: widget.suspended
                                  ? AppColors.successGreen
                                  : AppColors.errorCoral,
                            ),
                            onPressed: widget.onToggleStatus,
                            tooltip: widget.suspended ? 'تفعيل' : 'إيقاف',
                          ),
                        ],
                      )
                    : null;

                if (constraints.maxWidth < 420) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          leading,
                          SizedBox(width: DesignTokens.space3),
                          Expanded(child: details),
                        ],
                      ),
                      if (actions != null) ...[
                        SizedBox(height: DesignTokens.space2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [actions],
                        ),
                      ],
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    leading,
                    SizedBox(width: DesignTokens.space3),
                    Expanded(child: details),
                    if (actions != null) ...[
                      SizedBox(width: DesignTokens.space2),
                      actions,
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String role;

  const _RoleChip({required this.role});

  @override
  Widget build(BuildContext context) {
    final labels = {'owner': 'مالك', 'pharmacist': 'صيدلي', 'cashier': 'كاشير'};
    final colors = {
      'owner': AppColors.electricTeal,
      'pharmacist': AppColors.skyBlue,
      'cashier': AppColors.warningAmber,
    };
    final color = colors[role] ?? AppColors.textMuted;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.space2,
        vertical: DesignTokens.space1,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(DesignTokens.chipRadius),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        labels[role] ?? role,
        style: TextStyle(
          fontSize: 10,
          fontWeight: DesignTokens.weightSemiBold,
          color: color,
        ),
      ),
    );
  }
}

class _PharmacyChip extends StatelessWidget {
  final String name;

  const _PharmacyChip({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.space2,
        vertical: DesignTokens.space1,
      ),
      decoration: BoxDecoration(
        color: AppColors.textMuted.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(DesignTokens.chipRadius),
        border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.3)),
      ),
      child: Text(
        name.isEmpty ? '—' : name,
        style: TextStyle(
          fontSize: 10,
          fontWeight: DesignTokens.weightMedium,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _StatusChip({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.space2,
        vertical: DesignTokens.space1,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(DesignTokens.chipRadius),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          SizedBox(width: DesignTokens.space1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: DesignTokens.weightSemiBold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: DesignTokens.space1),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: DesignTokens.weightMedium,
              fontFamily: DesignTokens.fontFamilyMono,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteItem extends StatelessWidget {
  final String text;

  const _NoteItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: DesignTokens.space1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.check, size: 14, color: AppColors.successGreen),
          SizedBox(width: DesignTokens.space2),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
