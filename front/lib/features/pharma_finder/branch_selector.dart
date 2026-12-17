import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/features/auth/cubit/auth_cubit.dart';
import 'package:front/features/catalog/cubit/branches_cubit.dart';
import 'package:front/features/catalog/cubit/catalog_state.dart';
import 'package:front/features/catalog/data/models/branch.dart';
import 'package:front/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

class BranchSelectorScreen extends StatefulWidget {
  const BranchSelectorScreen({super.key});

  @override
  State<BranchSelectorScreen> createState() => _BranchSelectorScreenState();
}

class _BranchSelectorScreenState extends State<BranchSelectorScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BranchesCubit>().load();
    });
  }

  Future<void> _showForm({Branch? branch}) async {
    final saved = await showDialog<Branch>(
      context: context,
      builder: (_) => _BranchFormDialog(branch: branch),
    );
    if (saved == null || !mounted) return;
    final branchesCubit = context.read<BranchesCubit>();
    final authCubit = context.read<AuthCubit>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (branch == null) {
        final created = await branchesCubit.create(saved);
        if (!mounted) return;
        authCubit.setBranch(created);
      } else {
        await branchesCubit.update(saved);
      }
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(userMessageOf(e))));
    }
  }

  Future<void> _delete(Branch branch) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteBranch),
        content: Text(l10n.confirmDeleteBranch),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await context.read<BranchesCubit>().delete(branch.id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(userMessageOf(e))));
    }
  }

  Future<void> _generateKey(Branch branch) async {
    try {
      final key = await context.read<BranchesCubit>().generateApiKey(branch.id);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppLocalizations.of(context).generateApiKey),
          content: SelectableText(key),
          actions: [
            IconButton(
              icon: const Icon(Icons.copy),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: key));
                if (!context.mounted) return;
                Navigator.pop(context);
              },
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context).close),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(userMessageOf(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.branchesTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            onPressed: () => context.read<BranchesCubit>().load(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'branch_selector_fab',
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<BranchesCubit, BranchesState>(
        builder: (context, state) {
          if (state.status == ListStatus.loading && state.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == ListStatus.error) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.error ?? l10n.genericError),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.read<BranchesCubit>().load(),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }
          if (state.items.isEmpty) {
            return Center(child: Text(l10n.noBranches));
          }
          return ListView.builder(
            itemCount: state.items.length,
            itemBuilder: (_, i) {
              final branch = state.items[i];
              return ListTile(
                leading: Icon(
                  branch.isPublished ? Icons.store : Icons.store_outlined,
                ),
                title: Text(branch.name),
                subtitle: Text(
                  [
                    if (branch.address != null) branch.address!,
                    if (branch.is24h) l10n.is24h,
                  ].join(' · '),
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        _showForm(branch: branch);
                      case 'delete':
                        _delete(branch);
                      case 'key':
                        _generateKey(branch);
                      case 'sync':
                        context.go('/sync-status/${branch.id}');
                      case 'select':
                        context.read<AuthCubit>().setBranch(branch);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'select',
                      child: Text(l10n.selectBranch),
                    ),
                    PopupMenuItem(value: 'edit', child: Text(l10n.editBranch)),
                    PopupMenuItem(
                      value: 'key',
                      child: Text(l10n.generateApiKey),
                    ),
                    PopupMenuItem(
                      value: 'sync',
                      child: Text(l10n.syncStatusTitle),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(l10n.deleteBranch),
                    ),
                  ],
                ),
                onTap: () => context.read<AuthCubit>().setBranch(branch),
              );
            },
          );
        },
      ),
    );
  }
}

class _BranchFormDialog extends StatefulWidget {
  final Branch? branch;

  const _BranchFormDialog({this.branch});

  @override
  State<_BranchFormDialog> createState() => _BranchFormDialogState();
}

class _BranchFormDialogState extends State<_BranchFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late bool _is24h;
  late bool _isPublished;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.branch?.name ?? '');
    _addressController = TextEditingController(
      text: widget.branch?.address ?? '',
    );
    _phoneController = TextEditingController(text: widget.branch?.phone ?? '');
    _is24h = widget.branch?.is24h ?? false;
    _isPublished = widget.branch?.isPublished ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    final existing = widget.branch;
    Navigator.pop(
      context,
      Branch(
        id: existing?.id ?? 0,
        pharmacyId: existing?.pharmacyId ?? 0,
        name: _nameController.text.trim(),
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        is24h: _is24h,
        isPublished: _isPublished,
        workingHours: existing?.workingHours,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.branch == null ? l10n.addBranch : l10n.editBranch),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.branchName,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: l10n.address,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.phone,
                border: const OutlineInputBorder(),
              ),
            ),
            SwitchListTile(
              title: Text(l10n.is24h),
              value: _is24h,
              onChanged: (v) => setState(() => _is24h = v),
            ),
            SwitchListTile(
              title: Text(l10n.published),
              value: _isPublished,
              onChanged: (v) => setState(() => _isPublished = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.save)),
      ],
    );
  }
}
