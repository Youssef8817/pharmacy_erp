import 'package:flutter/material.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/l10n/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Professional skeleton loader with shimmer animation
class SkeletonLoader extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final Color? baseColor;
  final Color? highlightColor;

  const SkeletonLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
    this.baseColor,
    this.highlightColor,
  });

  SkeletonLoader.circular({
    super.key,
    required double size,
    this.baseColor,
    this.highlightColor,
  }) : width = size,
       height = size,
       borderRadius = BorderRadius.circular(DesignTokens.radiusFull);

  const SkeletonLoader.rectangular({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
    this.baseColor,
    this.highlightColor,
  });

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: false);
    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = widget.baseColor ?? (isDark
        ? AppColors.darkBorder.withValues(alpha: 0.3)
        : AppColors.borderLight);
    final highlightColor = widget.highlightColor ?? (isDark
        ? AppColors.darkBorder.withValues(alpha: 0.1)
        : AppColors.borderLight.withValues(alpha: 0.5));

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? BorderRadius.circular(DesignTokens.radiusSm),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [baseColor, highlightColor, baseColor],
              stops: [
                (_animation.value - 0.3).clamp(0.0, 1.0),
                _animation.value.clamp(0.0, 1.0),
                (_animation.value + 0.3).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Skeleton for a card with image, title, subtitle, and action
class SkeletonCard extends StatelessWidget {
  final bool hasImage;
  final bool hasAction;
  final int subtitleLines;

  const SkeletonCard({
    super.key,
    this.hasImage = true,
    this.hasAction = false,
    this.subtitleLines = 2,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (hasImage) ...[
                  SkeletonLoader.circular(size: 48),
                  SizedBox(width: DesignTokens.space3),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLoader(
                        width: double.infinity,
                        height: 20,
                        borderRadius: BorderRadius.circular(DesignTokens.radiusXs),
                      ),
                      SizedBox(height: DesignTokens.space2),
                      SkeletonLoader(
                        width: double.infinity * 0.6,
                        height: 14,
                        borderRadius: BorderRadius.circular(DesignTokens.radiusXs),
                      ),
                    ],
                  ),
                ),
                if (hasAction)
                  SkeletonLoader(
                    width: 80,
                    height: 32,
                    borderRadius: BorderRadius.circular(DesignTokens.buttonRadius),
                  ),
              ],
            ),
            if (subtitleLines > 0) ...[
              SizedBox(height: DesignTokens.space3),
              Column(
                children: List.generate(subtitleLines, (index) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: DesignTokens.space1),
                    child: SkeletonLoader(
                      width: double.infinity * (index == subtitleLines - 1 ? 0.7 : 1.0),
                      height: 13,
                      borderRadius: BorderRadius.circular(DesignTokens.radiusXs),
                    ),
                  );
                }),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Skeleton for a table row
class SkeletonTableRow extends StatelessWidget {
  final int columnCount;
  final List<double>? columnWidths;

  const SkeletonTableRow({
    super.key,
    this.columnCount = 5,
    this.columnWidths,
  });

  @override
  Widget build(BuildContext context) {
    final widths = columnWidths ??
        List.generate(columnCount, (index) => index == 0 ? 120.0 : 100.0);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: DesignTokens.space4,
        vertical: DesignTokens.space2,
      ),
      child: Row(
        children: List.generate(columnCount, (index) {
          return Expanded(
            flex: (widths[index] / 100).round().clamp(1, 10),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: DesignTokens.space1),
              child: SkeletonLoader(
                width: double.infinity,
                height: 16,
                borderRadius: BorderRadius.circular(DesignTokens.radiusXs),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Skeleton for KPI cards
class SkeletonKpiCard extends StatelessWidget {
  const SkeletonKpiCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SkeletonLoader(
                  width: 36,
                  height: 36,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
                ),
                SizedBox(width: DesignTokens.space2),
                Expanded(
                  child: SkeletonLoader(
                    width: double.infinity,
                    height: 14,
                    borderRadius: BorderRadius.circular(DesignTokens.radiusXs),
                  ),
                ),
              ],
            ),
            SizedBox(height: DesignTokens.space3),
            SkeletonLoader(
              width: double.infinity * 0.8,
              height: 28,
              borderRadius: BorderRadius.circular(DesignTokens.radiusXs),
            ),
            SizedBox(height: DesignTokens.space2),
            Row(
              children: [
                SkeletonLoader(
                  width: 14,
                  height: 14,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusXs),
                ),
                SizedBox(width: DesignTokens.space1),
                SkeletonLoader(
                  width: 50,
                  height: 14,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusXs),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for chart area
class SkeletonChart extends StatelessWidget {
  final double? height;

  const SkeletonChart({super.key, this.height});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.cardPadding),
        child: SkeletonLoader.rectangular(
          width: double.infinity,
          height: height ?? 200,
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        ),
      ),
    );
  }
}

/// Skeleton for list with multiple items
class SkeletonList extends StatelessWidget {
  final int itemCount;
  final Widget Function(int index) itemBuilder;

  const SkeletonList({
    super.key,
    this.itemCount = 5,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: (context, index) => itemBuilder(index),
    );
  }
}

/// Professional Empty State with illustration, message, and CTA
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final double? iconSize;
  final Color? iconColor;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.iconSize,
    this.iconColor,
  });

  /// Factory for common empty states
  factory EmptyState.noData({
    Key? key,
    required String title,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return EmptyState(
      key: key,
      icon: LucideIcons.inbox,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  factory EmptyState.noSearchResults({
    Key? key,
    required String query,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return EmptyState(
      key: key,
      icon: LucideIcons.searchX,
      title: 'لا توجد نتائج',
      message: 'لم نجد أي نتائج لـ "$query"',
      actionLabel: actionLabel ?? 'مسح البحث',
      onAction: onAction,
    );
  }

  factory EmptyState.noConnection({
    Key? key,
    required VoidCallback onRetry,
  }) {
    return EmptyState(
      key: key,
      icon: LucideIcons.wifiOff,
      title: 'لا يوجد اتصال',
      message: 'تحقق من اتصالك بالإنترنت وحاول مرة أخرى',
      actionLabel: 'إعادة المحاولة',
      onAction: onRetry,
    );
  }

  factory EmptyState.noPermission({
    Key? key,
    required String feature,
  }) {
    return EmptyState(
      key: key,
      icon: LucideIcons.lock,
      title: 'غير مصرح',
      message: 'ليس لديك صلاحية للوصول إلى $feature',
      iconColor: Colors.orange,
    );
  }

  factory EmptyState.firstTime({
    Key? key,
    required String title,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
    String? secondaryActionLabel,
    VoidCallback? onSecondaryAction,
  }) {
    return EmptyState(
      key: key,
      icon: LucideIcons.plusCircle,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      secondaryActionLabel: secondaryActionLabel,
      onSecondaryAction: onSecondaryAction,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveIconColor = iconColor ??
        (isDark ? AppColors.electricTeal.withValues(alpha: 0.6) : AppColors.electricTeal);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.space6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: effectiveIconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: iconSize ?? 48,
                color: effectiveIconColor,
              ),
            ),
            SizedBox(height: DesignTokens.space5),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: DesignTokens.weightBold,
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: DesignTokens.space2),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: DesignTokens.space5),
              FilledButton.icon(
                onPressed: onAction,
                icon: Icon(LucideIcons.plus, size: DesignTokens.iconSm),
                label: Text(actionLabel!),
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: DesignTokens.space5,
                    vertical: DesignTokens.space3,
                  ),
                ),
              ),
            ],
            if (secondaryActionLabel != null && onSecondaryAction != null) ...[
              SizedBox(height: DesignTokens.space2),
              TextButton(
                onPressed: onSecondaryAction,
                child: Text(secondaryActionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Error State with retry action
class ErrorState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String? retryLabel;
  final IconData? icon;

  const ErrorState({
    super.key,
    required this.title,
    required this.message,
    this.onRetry,
    this.retryLabel,
    this.icon,
  });

  factory ErrorState.generic({
    Key? key,
    required String message,
    VoidCallback? onRetry,
  }) {
    return ErrorState(
      key: key,
      title: 'حدث خطأ',
      message: message,
      onRetry: onRetry,
      retryLabel: 'إعادة المحاولة',
      icon: LucideIcons.triangleAlert,
    );
  }

  factory ErrorState.notFound({
    Key? key,
    required String resource,
    VoidCallback? onRetry,
  }) {
    return ErrorState(
      key: key,
      title: 'غير موجود',
      message: 'لم يتم العثور على $resource',
      onRetry: onRetry,
      retryLabel: 'تحديث',
      icon: LucideIcons.searchX,
    );
  }

  factory ErrorState.forbidden({
    Key? key,
    required String action,
  }) {
    return ErrorState(
      key: key,
      title: 'غير مصرح',
      message: 'ليس لديك صلاحية لـ $action',
      icon: LucideIcons.lock,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(DesignTokens.space6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.errorCoral.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon ?? LucideIcons.triangleAlert,
                size: 40,
                color: AppColors.errorCoral,
              ),
            ),
            SizedBox(height: DesignTokens.space4),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: DesignTokens.weightBold,
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: DesignTokens.space2),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              SizedBox(height: DesignTokens.space4),
              FilledButton.icon(
                onPressed: onRetry,
                icon: Icon(LucideIcons.refreshCw, size: DesignTokens.iconSm),
                label: Text(retryLabel ?? 'إعادة المحاولة'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Loading State with branded spinner
class LoadingState extends StatelessWidget {
  final String? message;
  final double size;
  final Color? color;

  const LoadingState({
    super.key,
    this.message,
    this.size = 48,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveColor = color ?? (isDark ? AppColors.electricTeal : AppColors.electricTeal);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(effectiveColor),
              strokeWidth: 3,
            ),
          ),
          if (message != null) ...[
            SizedBox(height: DesignTokens.space3),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Full screen loading overlay
class LoadingOverlay extends StatelessWidget {
  final Widget child;
  final bool isLoading;
  final String? loadingMessage;
  final Color? barrierColor;

  const LoadingOverlay({
    super.key,
    required this.child,
    required this.isLoading,
    this.loadingMessage,
    this.barrierColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        child,
        if (isLoading)
          ModalBarrier(
            color: barrierColor ?? (isDark
                ? AppColors.midnightNavy.withValues(alpha: 0.5)
                : AppColors.midnightNavy.withValues(alpha: 0.3)),
            dismissible: false,
          ),
        if (isLoading)
          Center(
            child: LoadingState(
              message: loadingMessage,
              size: 56,
            ),
          ),
      ],
    );
  }
}

/// Pull to refresh indicator with custom styling
class CustomRefreshIndicator extends StatelessWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final Color? color;
  final Color? backgroundColor;

  const CustomRefreshIndicator({
    super.key,
    required this.child,
    required this.onRefresh,
    this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: color ?? AppColors.electricTeal,
      backgroundColor: backgroundColor ?? (isDark ? AppColors.darkCard : AppColors.pureWhite),
      displacement: 40,
      strokeWidth: 3,
      child: child,
    );
  }
}