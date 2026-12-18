import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/core/widgets/states.dart';
import 'package:front/features/catalog/cubit/catalog_state.dart';
import 'package:front/features/catalog/cubit/drugs_cubit.dart';
import 'package:front/features/catalog/data/models/drug.dart';
import 'package:front/features/catalog/data/models/supplier.dart';
import 'package:front/features/inventory/cubit/inventory_state.dart';
import 'package:front/features/inventory/cubit/stock_batches_cubit.dart';
import 'package:front/features/inventory/data/models/stock_batch.dart';
import 'package:front/features/saas_ops/cubit/saas_cubits.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Generic searchable picker that works with any cubit providing search functionality
class SearchablePicker<T> extends StatefulWidget {
  final String label;
  final String hint;
  final String? Function(T?)? validator;
  final void Function(T?)? onChanged;
  final T? initialValue;
  final String Function(T) getDisplayLabel;
  final String Function(T) getSearchQuery;
  final Future<List<T>> Function(String query) searchFunction;
  final Widget Function(T, bool)? customItemBuilder;
  final bool enabled;
  final String? errorText;
  final IconData? prefixIcon;
  final bool allowClear;
  final String emptyStateMessage;
  final String searchHint;

  const SearchablePicker({
    super.key,
    required this.label,
    required this.hint,
    required this.getDisplayLabel,
    required this.getSearchQuery,
    required this.searchFunction,
    this.validator,
    this.onChanged,
    this.initialValue,
    this.customItemBuilder,
    this.enabled = true,
    this.errorText,
    this.prefixIcon,
    this.allowClear = true,
    this.emptyStateMessage = 'لا توجد نتائج',
    this.searchHint = 'اكتب للبحث...',
  });

  @override
  State<SearchablePicker<T>> createState() => _SearchablePickerState<T>();
}

class _SearchablePickerState<T> extends State<SearchablePicker<T>> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  List<T> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false;
  T? _selectedValue;

  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.initialValue;
    if (_selectedValue != null) {
      _controller.text = widget.getDisplayLabel(_selectedValue!);
    }
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      _hideOverlayDelayed();
    } else if (_controller.text.isNotEmpty) {
      _debouncedSearch(_controller.text);
    }
  }

  void _debouncedSearch(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      _search(query);
    });
  }

  void _hideOverlayDelayed() {
    Future.delayed(Duration(milliseconds: 200), () {
      if (mounted && !_focusNode.hasFocus) {
        _removeOverlay();
      }
    });
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _hasSearched = false;
      });
      _showOverlay();
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    try {
      final results = await widget.searchFunction(query.trim());
      if (mounted) {
        setState(() {
          _results = results;
          _isLoading = false;
        });
        _showOverlay();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _results = [];
          _isLoading = false;
        });
        _showOverlay();
      }
    }
  }

  void _showOverlay() {
    _removeOverlay();
    if (!_focusNode.hasFocus) return;

    _overlayEntry = OverlayEntry(
      builder: (context) => _buildOverlay(),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  Widget _buildOverlay() {
    final renderBox = context.findRenderObject() as RenderBox?;
    final size = renderBox?.size ?? Size.zero;

    return CompositedTransformFollower(
      link: _layerLink,
      showWhenUnlinked: false,
      offset: Offset(0, size.height + 4),
      child: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        color: Theme.of(context).colorScheme.surface,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: 300,
            minWidth: size.width,
            maxWidth: size.width + 100,
          ),
          child: _buildResultsList(),
        ),
      ),
    );
  }

  Widget _buildResultsList() {
    if (_isLoading) {
      return SizedBox(
        height: 100,
        child: LoadingState(message: 'جاري البحث...'),
      );
    }

    if (!_hasSearched) {
      return SizedBox(
        height: 60,
        child: Center(
          child: Text(
            widget.searchHint,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    if (_results.isEmpty) {
      return SizedBox(
        height: 80,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.searchX,
                size: 24,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              SizedBox(height: DesignTokens.space2),
              Text(
                widget.emptyStateMessage,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(vertical: DesignTokens.space1),
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final item = _results[index];
        final isSelected = _selectedValue != null &&
            widget.getSearchQuery(item) == widget.getSearchQuery(_selectedValue!);

        return InkWell(
          onTap: () => _selectItem(item),
          child: widget.customItemBuilder?.call(item, isSelected) ??
              _buildDefaultItem(item, isSelected),
        );
      },
    );
  }

  Widget _buildDefaultItem(T item, bool isSelected) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: isSelected
          ? (isDark
              ? AppColors.electricTeal.withValues(alpha: 0.15)
              : AppColors.softMint)
          : Colors.transparent,
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.space3,
        vertical: DesignTokens.space2,
      ),
      child: Row(
        children: [
          if (isSelected)
            Icon(
              LucideIcons.check,
              size: DesignTokens.iconSm,
              color: AppColors.electricTeal,
            )
          else
            SizedBox(width: DesignTokens.iconSm),
          SizedBox(width: DesignTokens.space2),
          Expanded(
            child: Text(
              widget.getDisplayLabel(item),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: isSelected ? DesignTokens.weightSemiBold : DesignTokens.weightRegular,
                color: isSelected ? AppColors.electricTeal : null,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _selectItem(T item) {
    setState(() {
      _selectedValue = item;
      _controller.text = widget.getDisplayLabel(item);
      _results = [];
      _hasSearched = false;
    });
    _removeOverlay();
    _focusNode.unfocus();
    widget.onChanged?.call(item);
  }

  void _clearSelection() {
    setState(() {
      _selectedValue = null;
      _controller.clear();
    });
    widget.onChanged?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasError = widget.errorText != null;

    return CompositedTransformTarget(
      link: _layerLink,
      child: TextFormField(
        controller: _controller,
        focusNode: _focusNode,
        enabled: widget.enabled,
        readOnly: false,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          prefixIcon: widget.prefixIcon != null
              ? Icon(widget.prefixIcon, size: DesignTokens.iconMd)
              : null,
          suffixIcon: _buildSuffixIcon(),
          errorText: widget.errorText,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
            borderSide: BorderSide(
              color: hasError
                  ? AppColors.errorCoral
                  : (isDark ? AppColors.darkBorder : AppColors.borderLight),
              width: DesignTokens.borderWidthThin,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
            borderSide: BorderSide(
              color: hasError
                  ? AppColors.errorCoral
                  : (isDark ? AppColors.darkBorder : AppColors.borderLight),
              width: DesignTokens.borderWidthThin,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
            borderSide: BorderSide(
              color: hasError ? AppColors.errorCoral : AppColors.electricTeal,
              width: DesignTokens.borderWidthMedium,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
            borderSide: BorderSide(
              color: AppColors.errorCoral,
              width: DesignTokens.borderWidthThin,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
            borderSide: BorderSide(
              color: AppColors.errorCoral,
              width: DesignTokens.borderWidthMedium,
            ),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
            borderSide: BorderSide(
              color: (isDark ? AppColors.darkBorder : AppColors.borderLight).withValues(alpha: 0.5),
              width: DesignTokens.borderWidthThin,
            ),
          ),
        ),
        onChanged: _debouncedSearch,
        onTap: () {
          if (_controller.text.isNotEmpty) {
            _search(_controller.text);
          }
        },
        validator: widget.validator != null ? (v) => widget.validator!(_selectedValue) : null,
      ),
    );
  }

  Widget? _buildSuffixIcon() {
    if (_isLoading) {
      return SizedBox(
        width: 24,
        height: 24,
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.electricTeal),
          ),
        ),
      );
    }

    if (widget.allowClear && _selectedValue != null) {
      return IconButton(
        icon: Icon(LucideIcons.x, size: DesignTokens.iconSm),
        onPressed: _clearSelection,
        tooltip: 'مسح',
      );
    }

    if (_focusNode.hasFocus && _hasSearched && !_isLoading) {
      return Icon(LucideIcons.chevronDown, size: DesignTokens.iconMd);
    }

    return null;
  }
}

/// Convenience widget for picking a drug with search
class DrugSearchablePicker extends StatelessWidget {
  final String label;
  final String hint;
  final void Function(Drug?)? onChanged;
  final Drug? initialDrug;
  final String? Function(Drug?)? validator;
  final bool enabled;

  const DrugSearchablePicker({
    super.key,
    required this.label,
    required this.hint,
    this.onChanged,
    this.initialDrug,
    this.validator,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DrugsCubit, DrugsState>(
      builder: (context, drugsState) {
        return SearchablePicker<Drug>(
          label: label,
          hint: hint,
          initialValue: initialDrug,
          onChanged: onChanged,
          validator: validator,
          enabled: enabled,
          getDisplayLabel: (drug) => drug.nameAr,
          getSearchQuery: (drug) => drug.nameAr,
          searchFunction: (query) async {
            if (query.isEmpty) return drugsState.items;
            return drugsState.items
                .where((d) =>
                    d.nameAr.toLowerCase().contains(query.toLowerCase()) ||
                    (d.nameEn?.toLowerCase().contains(query.toLowerCase()) ?? false))
                .toList();
          },
          customItemBuilder: (drug, isSelected) => _buildDrugItem(context, drug, isSelected),
          prefixIcon: LucideIcons.pill,
          emptyStateMessage: 'لا يوجد أدوية مطابقة',
        );
      },
    );
  }

  static Widget _buildDrugItem(BuildContext context, Drug drug, bool isSelected) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: isSelected
          ? (isDark
              ? AppColors.electricTeal.withValues(alpha: 0.15)
              : AppColors.softMint)
          : Colors.transparent,
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.space3,
        vertical: DesignTokens.space2,
      ),
      child: Row(
        children: [
          if (isSelected)
            Icon(
              LucideIcons.check,
              size: DesignTokens.iconSm,
              color: AppColors.electricTeal,
            )
          else
            SizedBox(width: DesignTokens.iconSm),
          SizedBox(width: DesignTokens.space2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  drug.nameAr,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: isSelected ? DesignTokens.weightSemiBold : DesignTokens.weightMedium,
                    color: isSelected ? AppColors.electricTeal : null,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (drug.nameEn != null && drug.nameEn!.isNotEmpty)
                  Text(
                    drug.nameEn!,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                if (drug.barcodes.isNotEmpty)
                  Text(
                    drug.barcodes.join(' · '),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontFamily: DesignTokens.fontFamilyMono,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          Text(
            (drug.priceCents / 100).toStringAsFixed(2),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: DesignTokens.weightSemiBold,
              fontFamily: DesignTokens.fontFamilyMono,
              color: AppColors.electricTeal,
            ),
          ),
        ],
      ),
    );
  }
}

/// Convenience widget for picking a supplier
class SupplierSearchablePicker extends StatelessWidget {
  final String label;
  final String hint;
  final void Function(Supplier? supplier)? onChanged;
  final Supplier? initialSupplier;
  final String? Function(Supplier?)? validator;
  final bool enabled;

  const SupplierSearchablePicker({
    super.key,
    required this.label,
    required this.hint,
    this.onChanged,
    this.initialSupplier,
    this.validator,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SaasOpsCubit, SaasOpsState>(
      builder: (context, saasState) {
        final suppliers = saasState.section('suppliers') is List
            ? (saasState.section('suppliers') as List)
                .map((e) => Supplier.fromJson(e as Map<String, dynamic>))
                .toList()
            : <Supplier>[];

        return SearchablePicker<Supplier>(
          label: label,
          hint: hint,
          initialValue: initialSupplier,
          onChanged: onChanged,
          validator: validator,
          enabled: enabled,
          getDisplayLabel: (s) => s.name,
          getSearchQuery: (s) => s.name,
          searchFunction: (query) async {
            if (query.isEmpty) return suppliers;
            return suppliers
                .where((s) =>
                    s.name.toLowerCase().contains(query.toLowerCase()))
                .toList();
          },
          customItemBuilder: (supplier, isSelected) =>
              _buildSupplierItem(context, supplier, isSelected),
          prefixIcon: LucideIcons.truck,
          emptyStateMessage: 'لا يوجد موردين مطابقين',
        );
      },
    );
  }

  static Widget _buildSupplierItem(
      BuildContext context, Supplier supplier, bool isSelected) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: isSelected
          ? (isDark
              ? AppColors.electricTeal.withValues(alpha: 0.15)
              : AppColors.softMint)
          : Colors.transparent,
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.space3,
        vertical: DesignTokens.space2,
      ),
      child: Row(
        children: [
          if (isSelected)
            Icon(
              LucideIcons.check,
              size: DesignTokens.iconSm,
              color: AppColors.electricTeal,
            )
          else
            SizedBox(width: DesignTokens.iconSm),
          SizedBox(width: DesignTokens.space2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  supplier.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: isSelected ? DesignTokens.weightSemiBold : DesignTokens.weightMedium,
                    color: isSelected ? AppColors.electricTeal : null,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (supplier.phone != null)
                  Text(
                    supplier.phone!,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontFamily: DesignTokens.fontFamilyMono,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Convenience widget for picking a stock batch
class BatchSearchablePicker extends StatelessWidget {
  final String label;
  final String hint;
  final void Function(StockBatch?)? onChanged;
  final StockBatch? initialBatch;
  final String? Function(StockBatch?)? validator;
  final bool enabled;
  final int? drugIdFilter;

  const BatchSearchablePicker({
    super.key,
    required this.label,
    required this.hint,
    this.onChanged,
    this.initialBatch,
    this.validator,
    this.enabled = true,
    this.drugIdFilter,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StockBatchesCubit, StockBatchesState>(
      builder: (context, batchesState) {
        var batches = <StockBatch>[
          ...batchesState.lowStock
              .where((l) => l.drugId == (drugIdFilter ?? l.drugId))
              .map((l) => StockBatch(
                    id: 0,
                    drugId: l.drugId,
                    batchNo: 'Low Stock',
                    qty: l.totalQty,
                  )),
          ...batchesState.nearExpiry,
        ];

        if (drugIdFilter != null) {
          batches = batches.where((b) => b.drugId == drugIdFilter).toList();
        }

        return SearchablePicker<StockBatch>(
          label: label,
          hint: hint,
          initialValue: initialBatch,
          onChanged: onChanged,
          validator: validator,
          enabled: enabled,
          getDisplayLabel: (b) =>
              '${b.batchNo} · ${b.expiryDate ?? 'لا يوجد'} · qty: ${b.qty}',
          getSearchQuery: (b) => b.batchNo,
          searchFunction: (query) async {
            if (query.isEmpty) return batches;
            return batches
                .where((b) => b.batchNo.toLowerCase().contains(query.toLowerCase()))
                .toList();
          },
          customItemBuilder: (batch, isSelected) =>
              _buildBatchItem(context, batch, isSelected),
          prefixIcon: LucideIcons.package,
          emptyStateMessage: 'لا يوجد تشغيلات مطابقة',
        );
      },
    );
  }

  static Widget _buildBatchItem(
      BuildContext context, StockBatch batch, bool isSelected) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isExpired = batch.expiryDate != null &&
        DateTime.tryParse(batch.expiryDate!)?.isBefore(DateTime.now()) == true;
    final isExpiringSoon = batch.expiryDate != null &&
        DateTime.tryParse(batch.expiryDate!)?.isBefore(
                DateTime.now().add(const Duration(days: 90))) ==
            true &&
        !isExpired;

    Color statusColor;
    IconData statusIcon;
    if (isExpired) {
      statusColor = AppColors.errorCoral;
      statusIcon = LucideIcons.alertCircle;
    } else if (isExpiringSoon) {
      statusColor = AppColors.warningAmber;
      statusIcon = LucideIcons.alertTriangle;
    } else {
      statusColor = AppColors.successGreen;
      statusIcon = LucideIcons.checkCircle2;
    }

    return Container(
      color: isSelected
          ? (isDark
              ? AppColors.electricTeal.withValues(alpha: 0.15)
              : AppColors.softMint)
          : Colors.transparent,
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.space3,
        vertical: DesignTokens.space2,
      ),
      child: Row(
        children: [
          if (isSelected)
            Icon(
              LucideIcons.check,
              size: DesignTokens.iconSm,
              color: AppColors.electricTeal,
            )
          else
            SizedBox(width: DesignTokens.iconSm),
          SizedBox(width: DesignTokens.space2),
          Icon(statusIcon, size: 16, color: statusColor),
          SizedBox(width: DesignTokens.space2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'تشغيلة: ${batch.batchNo}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: isSelected ? DesignTokens.weightSemiBold : DesignTokens.weightMedium,
                    color: isSelected ? AppColors.electricTeal : null,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  children: [
                    Text(
                      'الكمية: ${batch.qty}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(width: DesignTokens.space3),
                    Text(
                      'انتهاء: ${batch.expiryDate ?? '—'}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isExpired || isExpiringSoon ? statusColor : Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: isExpired || isExpiringSoon ? DesignTokens.weightMedium : DesignTokens.weightRegular,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}