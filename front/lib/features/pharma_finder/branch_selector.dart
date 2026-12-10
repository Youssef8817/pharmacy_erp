import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:front/core/cubits.dart';
import 'package:front/features/catalog/data/models/branch.dart';
import 'package:front/features/auth/providers/auth_provider.dart';

class BranchSelectorScreen extends StatelessWidget {
  const BranchSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BranchesCubit, BranchesState>(
      builder: (context, branchesState) {
        return Consumer(
          builder: (context, ref, _) {
            final authState = ref.watch(authProvider);
            final isOwner = authState.isAuthenticated && authState.user?.role == 'owner';
            return Scaffold(
              appBar: AppBar(
                title: const Text('اختر الفرع'),
                actions: [
                  if (isOwner)
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => _showCreateBranchDialog(context),
                    ),
                ],
              ),
              body: _buildBody(context, branchesState),
            );
          },
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, BranchesState branchesState) {
    if (branchesState.isLoading && branchesState.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    } else if (branchesState.error != null && branchesState.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('خطأ: ${branchesState.error}'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<BranchesCubit>().load(),
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    } else {
      final branches = branchesState.items;
      if (branches.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.store_outlined, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('لا توجد فروع متاحة'),
              SizedBox(height: 8),
              Text('قم بإنشاء فرع جديد للبدء'),
            ],
          ),
        );
      }
      return Consumer(
        builder: (context, ref, _) {
          final authState = ref.watch(authProvider);
          final selectedBranchId = authState.isAuthenticated ? authState.user?.branchId : null;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: branches.length,
            itemBuilder: (context, index) {
              final branch = branches[index];
              final isSelected = selectedBranchId == branch.id;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: isSelected ? Theme.of(context).colorScheme.primaryContainer : null,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Icon(
                      branch.is24h ? Icons.schedule : Icons.store,
                      color: isSelected
                          ? Theme.of(context).colorScheme.onPrimary
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  title: Text(branch.name, style: Theme.of(context).textTheme.titleMedium),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (branch.address != null)
                        Text(branch.address!, style: Theme.of(context).textTheme.bodySmall),
                      Text(
                        branch.is24h ? 'مفتوح 24 ساعة' : 'ساعات عمل محددة',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: branch.is24h ? Colors.green : Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
                      : const Icon(Icons.chevron_left),
                  onTap: () {
                    context.read<AuthNotifier>().setBranch(branch);
                    context.go('/');
                  },
                  onLongPress: () => _showBranchActions(context, branch),
                ),
              );
            },
          );
        },
      );
    }
  }

  void _showCreateBranchDialog(BuildContext context) {
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final phoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إنشاء فرع جديد'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'اسم الفرع *'),
                  validator: (v) => (v?.isEmpty ?? true) ? 'مطلوب' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'العنوان'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'الهاتف'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context);
                await context.read<BranchesCubit>().create(Branch(
                  id: 0,
                  pharmacyId: 0,
                  name: nameController.text,
                  address: addressController.text.isEmpty ? null : addressController.text,
                  phone: phoneController.text.isEmpty ? null : phoneController.text,
                  is24h: false,
                ));
                context.read<BranchesCubit>().load();
              }
            },
            child: const Text('إنشاء'),
          ),
        ],
      ),
    );
  }

  void _showBranchActions(BuildContext context, Branch branch) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.sync),
            title: const Text('حالة المزامنة'),
            onTap: () {
              Navigator.pop(context);
              context.go('/sync-status/${branch.id}');
            },
          ),
          ListTile(
            leading: const Icon(Icons.key),
            title: const Text('توليد مفتاح API'),
            onTap: () async {
              Navigator.pop(context);
              try {
                final apiKey = await context.read<BranchesCubit>().generateApiKey(branch.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('مفتاح API: $apiKey')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('خطأ: $e')),
                  );
                }
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.edit, color: Colors.blue),
            title: const Text('تعديل'),
            onTap: () {
              Navigator.pop(context);
              _showEditBranchDialog(context, branch);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('حذف'),
            onTap: () async {
              Navigator.pop(context);
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('تأكيد الحذف'),
                  content: Text('هل أنت متأكد من حذف فرع "${branch.name}"؟'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: FilledButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text('حذف'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await context.read<BranchesCubit>().delete(branch.id);
                context.read<BranchesCubit>().load();
              }
            },
          ),
        ],
      ),
    );
  }

  void _showEditBranchDialog(BuildContext context, Branch branch) {
    final nameController = TextEditingController(text: branch.name);
    final addressController = TextEditingController(text: branch.address ?? '');
    final phoneController = TextEditingController(text: branch.phone ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('تعديل ${branch.name}'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'اسم الفرع *'),
                  validator: (v) => (v?.isEmpty ?? true) ? 'مطلوب' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'العنوان'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'الهاتف'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context);
                await context.read<BranchesCubit>().update(branch.id, Branch(
                  id: branch.id,
                  pharmacyId: branch.pharmacyId,
                  name: nameController.text,
                  address: addressController.text.isEmpty ? null : addressController.text,
                  phone: phoneController.text.isEmpty ? null : phoneController.text,
                  is24h: branch.is24h,
                  workingHours: branch.workingHours,
                  isPublished: branch.isPublished,
                ));
                context.read<BranchesCubit>().load();
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}