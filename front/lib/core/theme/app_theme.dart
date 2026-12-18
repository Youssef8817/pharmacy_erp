import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';

/// App-level theme mode state, toggled from the shell top bar.
class AppThemeScope extends InheritedNotifier<ValueNotifier<ThemeMode>> {
  const AppThemeScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static ValueNotifier<ThemeMode> of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppThemeScope>()!;
    return scope.notifier!;
  }

  static void toggle(BuildContext context) {
    final notifier = of(context);
    notifier.value = notifier.value == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
  }
}

/// PharmaPro Light & Dark ThemeData built from [AppColors] and [DesignTokens].
class AppTheme {
  AppTheme._();

  // ===========================================================================
  // LIGHT THEME
  // ===========================================================================
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.electricTeal,
      brightness: Brightness.light,
      primary: AppColors.electricTeal,
      onPrimary: AppColors.pureWhite,
      secondary: AppColors.midnightNavy,
      onSecondary: AppColors.pureWhite,
      tertiary: AppColors.softMint,
      onTertiary: AppColors.midnightNavy,
      surface: AppColors.pureWhite,
      onSurface: AppColors.textPrimary,
      surfaceContainerHighest: AppColors.cloudWhite,
      surfaceContainerHigh: AppColors.pureWhite,
      surfaceContainer: AppColors.cloudWhite,
      surfaceContainerLow: AppColors.pureWhite,
      surfaceContainerLowest: AppColors.pureWhite,
      error: AppColors.errorCoral,
      onError: AppColors.pureWhite,
      outline: AppColors.borderLight,
      outlineVariant: AppColors.borderLight,
      shadow: AppColors.midnightNavy.withValues(alpha: 0.08),
    );

    final textTheme = _buildTextTheme(
      primaryColor: AppColors.textPrimary,
      secondaryColor: AppColors.textSecondary,
      mutedColor: AppColors.textMuted,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.cloudWhite,
      cardColor: AppColors.pureWhite,
      dividerColor: AppColors.borderLight,
      dividerTheme: DividerThemeData(
        color: AppColors.borderLight,
        thickness: DesignTokens.borderWidthThin,
        space: DesignTokens.space4,
      ),
      fontFamily: DesignTokens.fontFamily,
      textTheme: textTheme,
      primaryTextTheme: textTheme.apply(bodyColor: AppColors.textPrimary, displayColor: AppColors.textPrimary),
      
      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.pureWhite,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: DesignTokens.weightBold,
        ),
        toolbarTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
        iconTheme: IconThemeData(
          color: AppColors.textPrimary,
          size: DesignTokens.iconMd,
        ),
        actionsIconTheme: IconThemeData(
          color: AppColors.textPrimary,
          size: DesignTokens.iconMd,
        ),
      ),

      // Card
      cardTheme: CardThemeData(
        color: AppColors.pureWhite,
        elevation: 0,
        shadowColor: AppColors.midnightNavy.withValues(alpha: 0.08),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
          side: BorderSide(color: AppColors.borderLight, width: DesignTokens.borderWidthThin),
        ),
        clipBehavior: Clip.antiAlias,
      ),

      // Input Fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cloudWhite,
        contentPadding: EdgeInsets.symmetric(
          horizontal: DesignTokens.space4,
          vertical: DesignTokens.space3,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        floatingLabelStyle: textTheme.labelMedium?.copyWith(color: AppColors.electricTeal),
        errorStyle: textTheme.labelSmall?.copyWith(color: AppColors.errorCoral),
        helperStyle: textTheme.labelSmall?.copyWith(color: AppColors.textMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
          borderSide: BorderSide(color: AppColors.borderLight, width: DesignTokens.borderWidthThin),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
          borderSide: BorderSide(color: AppColors.borderLight, width: DesignTokens.borderWidthThin),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
          borderSide: BorderSide(color: AppColors.electricTeal, width: DesignTokens.borderWidthMedium),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
          borderSide: BorderSide(color: AppColors.errorCoral, width: DesignTokens.borderWidthThin),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
          borderSide: BorderSide(color: AppColors.errorCoral, width: DesignTokens.borderWidthMedium),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
          borderSide: BorderSide(color: AppColors.borderLight.withValues(alpha: 0.5), width: DesignTokens.borderWidthThin),
        ),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.electricTeal,
          foregroundColor: AppColors.pureWhite,
          elevation: 0,
          shadowColor: AppColors.electricTeal.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.buttonRadius),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.space5,
            vertical: DesignTokens.space3,
          ),
          minimumSize: Size(88, 48),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: DesignTokens.weightSemiBold,
            letterSpacing: 0.2,
          ),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              if (states.contains(WidgetState.pressed)) {
                return AppColors.tealDark.withValues(alpha: 0.1);
              }
              if (states.contains(WidgetState.hovered)) {
                return AppColors.electricTeal.withValues(alpha: 0.08);
              }
              if (states.contains(WidgetState.focused)) {
                return AppColors.electricTeal.withValues(alpha: 0.12);
              }
              return null;
            },
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.electricTeal,
          foregroundColor: AppColors.pureWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.buttonRadius),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.space5,
            vertical: DesignTokens.space3,
          ),
          minimumSize: Size(88, 48),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: DesignTokens.weightSemiBold,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.electricTeal,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.buttonRadius),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.space5,
            vertical: DesignTokens.space3,
          ),
          minimumSize: Size(88, 48),
          side: BorderSide(color: AppColors.electricTeal, width: DesignTokens.borderWidthThin),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: DesignTokens.weightSemiBold,
          ),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              if (states.contains(WidgetState.pressed)) {
                return AppColors.electricTeal.withValues(alpha: 0.1);
              }
              if (states.contains(WidgetState.hovered)) {
                return AppColors.electricTeal.withValues(alpha: 0.04);
              }
              return null;
            },
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.electricTeal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.buttonRadius),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.space3,
            vertical: DesignTokens.space2,
          ),
          minimumSize: Size(64, 40),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: DesignTokens.weightMedium,
          ),
        ),
      ),

      // Icon Button
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          backgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
          ),
          padding: EdgeInsets.all(DesignTokens.space2),
          minimumSize: Size(40, 40),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              if (states.contains(WidgetState.hovered)) {
                return AppColors.electricTeal.withValues(alpha: 0.08);
              }
              if (states.contains(WidgetState.pressed)) {
                return AppColors.electricTeal.withValues(alpha: 0.12);
              }
              if (states.contains(WidgetState.focused)) {
                return AppColors.electricTeal.withValues(alpha: 0.16);
              }
              return null;
            },
          ),
        ),
      ),

      // Segmented Button
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.electricTeal;
              }
              if (states.contains(WidgetState.hovered)) {
                return AppColors.electricTeal.withValues(alpha: 0.08);
              }
              return Colors.transparent;
            },
          ),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.pureWhite;
              }
              return AppColors.electricTeal;
            },
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DesignTokens.buttonRadius),
            ),
          ),
          padding: WidgetStateProperty.all(
            EdgeInsets.symmetric(horizontal: DesignTokens.space4, vertical: DesignTokens.space2),
          ),
          textStyle: WidgetStateProperty.all(
            textTheme.labelMedium?.copyWith(fontWeight: DesignTokens.weightSemiBold),
          ),
          side: WidgetStateProperty.resolveWith<BorderSide?>(
            (states) {
              if (states.contains(WidgetState.selected)) {
                return BorderSide.none;
              }
              return BorderSide(color: AppColors.electricTeal, width: DesignTokens.borderWidthThin);
            },
          ),
        ),
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.cloudWhite,
        selectedColor: AppColors.electricTeal.withValues(alpha: 0.12),
        disabledColor: AppColors.borderLight,
        labelStyle: textTheme.labelMedium?.copyWith(color: AppColors.textPrimary),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(color: AppColors.pureWhite),
        padding: EdgeInsets.symmetric(horizontal: DesignTokens.space3, vertical: DesignTokens.space1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.chipRadius),
          side: BorderSide(color: AppColors.borderLight, width: DesignTokens.borderWidthThin),
        ),
        side: BorderSide(color: AppColors.borderLight, width: DesignTokens.borderWidthThin),
        brightness: Brightness.light,
        pressElevation: 0,
        elevation: 0,
        shadowColor: Colors.transparent,
      ),

      // Dialog
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.pureWhite,
        elevation: 0,
        shadowColor: AppColors.midnightNavy.withValues(alpha: 0.15),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.dialogRadius),
        ),
        titleTextStyle: textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        alignment: Alignment.center,
        insetPadding: EdgeInsets.all(DesignTokens.space4),
      ),

      // Bottom Sheet
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.pureWhite,
        elevation: 0,
        shadowColor: AppColors.midnightNavy.withValues(alpha: 0.15),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(DesignTokens.dialogRadius)),
        ),
        modalBackgroundColor: AppColors.pureWhite,
        dragHandleColor: AppColors.textMuted,
        showDragHandle: true,
      ),

      // Navigation Bar
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.pureWhite,
        indicatorColor: AppColors.softMint,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return textTheme.labelSmall?.copyWith(
                fontWeight: DesignTokens.weightSemiBold,
                color: AppColors.electricTeal,
              );
            }
            return textTheme.labelSmall?.copyWith(color: AppColors.textMuted);
          },
        ),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return IconThemeData(color: AppColors.electricTeal, size: DesignTokens.iconMd);
            }
            return IconThemeData(color: AppColors.textMuted, size: DesignTokens.iconMd);
          },
        ),
      ),

      // Navigation Rail
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.midnightNavy,
        indicatorColor: AppColors.electricTeal.withValues(alpha: 0.15),
        selectedIconTheme: IconThemeData(color: AppColors.pureWhite, size: DesignTokens.iconMd),
        unselectedIconTheme: IconThemeData(color: AppColors.darkTextSecondary, size: DesignTokens.iconMd),
        selectedLabelTextStyle: textTheme.labelSmall?.copyWith(
          color: AppColors.pureWhite,
          fontWeight: DesignTokens.weightBold,
        ),
        unselectedLabelTextStyle: textTheme.labelSmall?.copyWith(
          color: AppColors.darkTextSecondary,
          fontWeight: DesignTokens.weightMedium,
        ),
        labelType: NavigationRailLabelType.all,
        useIndicator: true,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        ),
      ),

      // Tab Bar
      tabBarTheme: TabBarThemeData(
        indicatorColor: AppColors.electricTeal,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        labelColor: AppColors.electricTeal,
        unselectedLabelColor: AppColors.textMuted,
        labelStyle: textTheme.labelLarge?.copyWith(fontWeight: DesignTokens.weightSemiBold),
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(fontWeight: DesignTokens.weightMedium),
        overlayColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.pressed)) {
              return AppColors.electricTeal.withValues(alpha: 0.1);
            }
            return null;
          },
        ),
      ),

      // List Tile
      listTileTheme: ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: DesignTokens.space4, vertical: DesignTokens.space1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusSm)),
        tileColor: Colors.transparent,
        selectedTileColor: AppColors.softMint,
        iconColor: AppColors.textSecondary,
        textColor: AppColors.textPrimary,
        titleTextStyle: textTheme.bodyLarge?.copyWith(fontWeight: DesignTokens.weightMedium),
        subtitleTextStyle: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        leadingAndTrailingTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        dense: false,
        visualDensity: VisualDensity.standard,
        horizontalTitleGap: DesignTokens.space3,
        minLeadingWidth: 40,
      ),

      // Tooltip
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.midnightNavy,
          borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
        ),
        textStyle: textTheme.labelSmall?.copyWith(color: AppColors.pureWhite),
        padding: EdgeInsets.symmetric(horizontal: DesignTokens.space3, vertical: DesignTokens.space2),
        verticalOffset: DesignTokens.space2,
        preferBelow: true,
        excludeFromSemantics: false,
      ),

      // SnackBar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.midnightNavy,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.pureWhite),
        actionTextColor: AppColors.softMint,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusMd)),
        behavior: SnackBarBehavior.floating,
        elevation: 4,
        insetPadding: EdgeInsets.all(DesignTokens.space4),
      ),

      // Progress Indicator
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.electricTeal,
        linearTrackColor: AppColors.electricTeal.withValues(alpha: 0.2),
        circularTrackColor: AppColors.electricTeal.withValues(alpha: 0.2),
      ),

      // Slider
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.electricTeal,
        inactiveTrackColor: AppColors.electricTeal.withValues(alpha: 0.2),
        thumbColor: AppColors.electricTeal,
        overlayColor: AppColors.electricTeal.withValues(alpha: 0.12),
        valueIndicatorColor: AppColors.electricTeal,
        valueIndicatorTextStyle: textTheme.labelSmall?.copyWith(color: AppColors.pureWhite),
        trackHeight: 4,
        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10),
        overlayShape: RoundSliderOverlayShape(overlayRadius: 20),
      ),

      // Switch
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return AppColors.electricTeal;
            return AppColors.textMuted;
          },
        ),
        trackColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return AppColors.electricTeal.withValues(alpha: 0.5);
            return AppColors.borderLight;
          },
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return Colors.transparent;
            return AppColors.borderLight;
          },
        ),
      ),

      // Checkbox
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return AppColors.electricTeal;
            return Colors.transparent;
          },
        ),
        checkColor: WidgetStateProperty.all(AppColors.pureWhite),
        side: BorderSide(color: AppColors.borderLight, width: DesignTokens.borderWidthThin),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusXs)),
        overlayColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.hovered)) {
              return AppColors.electricTeal.withValues(alpha: 0.08);
            }
            return null;
          },
        ),
      ),

      // Radio
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return AppColors.electricTeal;
            return AppColors.textMuted;
          },
        ),
        overlayColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.hovered)) {
              return AppColors.electricTeal.withValues(alpha: 0.08);
            }
            return null;
          },
        ),
      ),

      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.electricTeal,
        foregroundColor: AppColors.pureWhite,
        elevation: 4,
        focusElevation: 6,
        hoverElevation: 6,
        highlightElevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusLg)),
        extendedTextStyle: textTheme.labelLarge?.copyWith(fontWeight: DesignTokens.weightSemiBold),
        extendedIconLabelSpacing: DesignTokens.space2,
      ),

      // Date Picker
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.pureWhite,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: AppColors.electricTeal,
        headerForegroundColor: AppColors.pureWhite,
        dayBackgroundColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return AppColors.electricTeal;
            if (states.contains(WidgetState.pressed)) return AppColors.electricTeal.withValues(alpha: 0.1);
            if (states.contains(WidgetState.hovered)) return AppColors.electricTeal.withValues(alpha: 0.04);
            if (states.contains(WidgetState.focused)) return AppColors.electricTeal.withValues(alpha: 0.08);
            return Colors.transparent;
          },
        ),
        dayForegroundColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return AppColors.pureWhite;
            if (states.contains(WidgetState.disabled)) return AppColors.textMuted;
            return AppColors.textPrimary;
          },
        ),
        weekdayStyle: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
        yearStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
        dayStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
        todayBackgroundColor: WidgetStateProperty.all(AppColors.electricTeal.withValues(alpha: 0.1)),
        todayForegroundColor: WidgetStateProperty.all(AppColors.electricTeal),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusMd)),
        rangePickerHeaderBackgroundColor: AppColors.electricTeal,
        rangePickerHeaderForegroundColor: AppColors.pureWhite,
      ),

      // Time Picker
      timePickerTheme: TimePickerThemeData(
        backgroundColor: AppColors.pureWhite,
        hourMinuteTextColor: AppColors.electricTeal,
        hourMinuteColor: AppColors.electricTeal.withValues(alpha: 0.1),
        dayPeriodTextColor: AppColors.electricTeal,
        dayPeriodColor: AppColors.electricTeal.withValues(alpha: 0.1),
        dialHandColor: AppColors.electricTeal,
        dialBackgroundColor: AppColors.electricTeal.withValues(alpha: 0.1),
        entryModeIconColor: AppColors.electricTeal,
        helpTextStyle: textTheme.titleMedium?.copyWith(color: AppColors.textPrimary),
        hourMinuteTextStyle: textTheme.displaySmall?.copyWith(fontWeight: DesignTokens.weightBold),
        dayPeriodTextStyle: textTheme.labelLarge?.copyWith(fontWeight: DesignTokens.weightMedium),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.dialogRadius)),
      ),

      // Expansion Tile
      expansionTileTheme: ExpansionTileThemeData(
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        textColor: AppColors.textPrimary,
        collapsedTextColor: AppColors.textPrimary,
        iconColor: AppColors.textSecondary,
        collapsedIconColor: AppColors.textSecondary,
        tilePadding: EdgeInsets.symmetric(horizontal: DesignTokens.space4),
        childrenPadding: EdgeInsets.symmetric(horizontal: DesignTokens.space4, vertical: DesignTokens.space2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          side: BorderSide(color: AppColors.borderLight, width: DesignTokens.borderWidthThin),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          side: BorderSide(color: AppColors.borderLight, width: DesignTokens.borderWidthThin),
        ),
      ),

      // Popup Menu
      popupMenuTheme: PopupMenuThemeData(
        surfaceTintColor: Colors.transparent,
        color: AppColors.pureWhite,
        elevation: 8,
        shadowColor: AppColors.midnightNavy.withValues(alpha: 0.15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusMd)),
        textStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
        labelTextStyle: WidgetStateProperty.all(textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary)),
      ),

      // Drawer
      drawerTheme: DrawerThemeData(
        backgroundColor: AppColors.pureWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        shadowColor: AppColors.midnightNavy.withValues(alpha: 0.15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(DesignTokens.dialogRadius))),
        scrimColor: AppColors.midnightNavy.withValues(alpha: 0.5),
      ),

      // Page Transitions
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),

      // Visual Density
      visualDensity: VisualDensity.adaptivePlatformDensity,

      // Platform Overrides
      platform: TargetPlatform.windows,
    );
  }

  // ===========================================================================
  // DARK THEME
  // ===========================================================================
  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.electricTeal,
      brightness: Brightness.dark,
      primary: AppColors.electricTeal,
      onPrimary: AppColors.midnightNavy,
      secondary: AppColors.softMint,
      onSecondary: AppColors.midnightNavy,
      tertiary: AppColors.midnightNavyLight,
      onTertiary: AppColors.softMint,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkTextPrimary,
      surfaceContainerHighest: AppColors.darkCard,
      surfaceContainerHigh: AppColors.darkSurface,
      surfaceContainer: AppColors.darkCard,
      surfaceContainerLow: AppColors.darkSurface,
      surfaceContainerLowest: AppColors.darkBg,
      error: AppColors.errorCoral,
      onError: AppColors.midnightNavy,
      outline: AppColors.darkBorder,
      outlineVariant: AppColors.darkBorder,
      shadow: Colors.black.withValues(alpha: 0.3),
      inverseSurface: AppColors.pureWhite,
      onInverseSurface: AppColors.midnightNavy,
      inversePrimary: AppColors.tealDark,
    );

    final textTheme = _buildTextTheme(
      primaryColor: AppColors.darkTextPrimary,
      secondaryColor: AppColors.darkTextSecondary,
      mutedColor: AppColors.darkTextSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkBg,
      cardColor: AppColors.darkCard,
      dividerColor: AppColors.darkBorder,
      dividerTheme: DividerThemeData(
        color: AppColors.darkBorder,
        thickness: DesignTokens.borderWidthThin,
        space: DesignTokens.space4,
      ),
      fontFamily: DesignTokens.fontFamily,
      textTheme: textTheme,
      primaryTextTheme: textTheme.apply(bodyColor: AppColors.darkTextPrimary, displayColor: AppColors.darkTextPrimary),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.darkTextPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: AppColors.darkTextPrimary,
          fontWeight: DesignTokens.weightBold,
        ),
        toolbarTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkTextPrimary),
        iconTheme: IconThemeData(
          color: AppColors.darkTextPrimary,
          size: DesignTokens.iconMd,
        ),
        actionsIconTheme: IconThemeData(
          color: AppColors.darkTextPrimary,
          size: DesignTokens.iconMd,
        ),
      ),

      // Card
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.3),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
          side: BorderSide(color: AppColors.darkBorder, width: DesignTokens.borderWidthThin),
        ),
        clipBehavior: Clip.antiAlias,
      ),

      // Input Fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface,
        contentPadding: EdgeInsets.symmetric(
          horizontal: DesignTokens.space4,
          vertical: DesignTokens.space3,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkTextSecondary.withValues(alpha: 0.6)),
        labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkTextSecondary),
        floatingLabelStyle: textTheme.labelMedium?.copyWith(color: AppColors.electricTeal),
        errorStyle: textTheme.labelSmall?.copyWith(color: AppColors.errorCoral),
        helperStyle: textTheme.labelSmall?.copyWith(color: AppColors.darkTextSecondary.withValues(alpha: 0.6)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
          borderSide: BorderSide(color: AppColors.darkBorder, width: DesignTokens.borderWidthThin),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
          borderSide: BorderSide(color: AppColors.darkBorder, width: DesignTokens.borderWidthThin),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
          borderSide: BorderSide(color: AppColors.electricTeal, width: DesignTokens.borderWidthMedium),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
          borderSide: BorderSide(color: AppColors.errorCoral, width: DesignTokens.borderWidthThin),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
          borderSide: BorderSide(color: AppColors.errorCoral, width: DesignTokens.borderWidthMedium),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
          borderSide: BorderSide(color: AppColors.darkBorder.withValues(alpha: 0.5), width: DesignTokens.borderWidthThin),
        ),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.electricTeal,
          foregroundColor: AppColors.midnightNavy,
          elevation: 0,
          shadowColor: AppColors.electricTeal.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.buttonRadius),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.space5,
            vertical: DesignTokens.space3,
          ),
          minimumSize: Size(88, 48),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: DesignTokens.weightSemiBold,
            letterSpacing: 0.2,
          ),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              if (states.contains(WidgetState.pressed)) {
                return AppColors.tealDark.withValues(alpha: 0.1);
              }
              if (states.contains(WidgetState.hovered)) {
                return AppColors.electricTeal.withValues(alpha: 0.08);
              }
              if (states.contains(WidgetState.focused)) {
                return AppColors.electricTeal.withValues(alpha: 0.12);
              }
              return null;
            },
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.electricTeal,
          foregroundColor: AppColors.midnightNavy,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.buttonRadius),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.space5,
            vertical: DesignTokens.space3,
          ),
          minimumSize: Size(88, 48),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: DesignTokens.weightSemiBold,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.electricTeal,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.buttonRadius),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.space5,
            vertical: DesignTokens.space3,
          ),
          minimumSize: Size(88, 48),
          side: BorderSide(color: AppColors.electricTeal, width: DesignTokens.borderWidthThin),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: DesignTokens.weightSemiBold,
          ),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              if (states.contains(WidgetState.pressed)) {
                return AppColors.electricTeal.withValues(alpha: 0.1);
              }
              if (states.contains(WidgetState.hovered)) {
                return AppColors.electricTeal.withValues(alpha: 0.04);
              }
              return null;
            },
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.softMint,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.buttonRadius),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: DesignTokens.space3,
            vertical: DesignTokens.space2,
          ),
          minimumSize: Size(64, 40),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: DesignTokens.weightMedium,
          ),
        ),
      ),

      // Icon Button
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.darkTextPrimary,
          backgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
          ),
          padding: EdgeInsets.all(DesignTokens.space2),
          minimumSize: Size(40, 40),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              if (states.contains(WidgetState.hovered)) {
                return AppColors.electricTeal.withValues(alpha: 0.08);
              }
              if (states.contains(WidgetState.pressed)) {
                return AppColors.electricTeal.withValues(alpha: 0.12);
              }
              if (states.contains(WidgetState.focused)) {
                return AppColors.electricTeal.withValues(alpha: 0.16);
              }
              return null;
            },
          ),
        ),
      ),

      // Segmented Button
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.electricTeal;
              }
              if (states.contains(WidgetState.hovered)) {
                return AppColors.electricTeal.withValues(alpha: 0.08);
              }
              return Colors.transparent;
            },
          ),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.midnightNavy;
              }
              return AppColors.electricTeal;
            },
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DesignTokens.buttonRadius),
            ),
          ),
          padding: WidgetStateProperty.all(
            EdgeInsets.symmetric(horizontal: DesignTokens.space4, vertical: DesignTokens.space2),
          ),
          textStyle: WidgetStateProperty.all(
            textTheme.labelMedium?.copyWith(fontWeight: DesignTokens.weightSemiBold),
          ),
          side: WidgetStateProperty.resolveWith<BorderSide?>(
            (states) {
              if (states.contains(WidgetState.selected)) {
                return BorderSide.none;
              }
              return BorderSide(color: AppColors.electricTeal, width: DesignTokens.borderWidthThin);
            },
          ),
        ),
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkCard,
        selectedColor: AppColors.electricTeal.withValues(alpha: 0.2),
        disabledColor: AppColors.darkBorder,
        labelStyle: textTheme.labelMedium?.copyWith(color: AppColors.darkTextPrimary),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(color: AppColors.midnightNavy),
        padding: EdgeInsets.symmetric(horizontal: DesignTokens.space3, vertical: DesignTokens.space1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.chipRadius),
          side: BorderSide(color: AppColors.darkBorder, width: DesignTokens.borderWidthThin),
        ),
        side: BorderSide(color: AppColors.darkBorder, width: DesignTokens.borderWidthThin),
        brightness: Brightness.dark,
        pressElevation: 0,
        elevation: 0,
        shadowColor: Colors.transparent,
      ),

      // Dialog
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.darkCard,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.4),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.dialogRadius),
        ),
        titleTextStyle: textTheme.titleLarge?.copyWith(color: AppColors.darkTextPrimary),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkTextSecondary),
        alignment: Alignment.center,
        insetPadding: EdgeInsets.all(DesignTokens.space4),
      ),

      // Bottom Sheet
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.darkCard,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.4),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(DesignTokens.dialogRadius)),
        ),
        modalBackgroundColor: AppColors.darkCard,
        dragHandleColor: AppColors.darkTextSecondary,
        showDragHandle: true,
      ),

      // Navigation Bar
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        indicatorColor: AppColors.electricTeal.withValues(alpha: 0.2),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return textTheme.labelSmall?.copyWith(
                fontWeight: DesignTokens.weightSemiBold,
                color: AppColors.electricTeal,
              );
            }
            return textTheme.labelSmall?.copyWith(color: AppColors.darkTextSecondary);
          },
        ),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return IconThemeData(color: AppColors.electricTeal, size: DesignTokens.iconMd);
            }
            return IconThemeData(color: AppColors.darkTextSecondary, size: DesignTokens.iconMd);
          },
        ),
      ),

      // Navigation Rail
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.midnightNavy,
        indicatorColor: AppColors.electricTeal.withValues(alpha: 0.15),
        selectedIconTheme: IconThemeData(color: AppColors.pureWhite, size: DesignTokens.iconMd),
        unselectedIconTheme: IconThemeData(color: AppColors.darkTextSecondary, size: DesignTokens.iconMd),
        selectedLabelTextStyle: textTheme.labelSmall?.copyWith(
          color: AppColors.pureWhite,
          fontWeight: DesignTokens.weightBold,
        ),
        unselectedLabelTextStyle: textTheme.labelSmall?.copyWith(
          color: AppColors.darkTextSecondary,
          fontWeight: DesignTokens.weightMedium,
        ),
        labelType: NavigationRailLabelType.all,
        useIndicator: true,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        ),
      ),

      // Tab Bar
      tabBarTheme: TabBarThemeData(
        indicatorColor: AppColors.electricTeal,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        labelColor: AppColors.electricTeal,
        unselectedLabelColor: AppColors.darkTextSecondary,
        labelStyle: textTheme.labelLarge?.copyWith(fontWeight: DesignTokens.weightSemiBold),
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(fontWeight: DesignTokens.weightMedium),
        overlayColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.pressed)) {
              return AppColors.electricTeal.withValues(alpha: 0.1);
            }
            return null;
          },
        ),
      ),

      // List Tile
      listTileTheme: ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: DesignTokens.space4, vertical: DesignTokens.space1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusSm)),
        tileColor: Colors.transparent,
        selectedTileColor: AppColors.electricTeal.withValues(alpha: 0.15),
        iconColor: AppColors.darkTextSecondary,
        textColor: AppColors.darkTextPrimary,
        titleTextStyle: textTheme.bodyLarge?.copyWith(fontWeight: DesignTokens.weightMedium),
        subtitleTextStyle: textTheme.bodySmall?.copyWith(color: AppColors.darkTextSecondary),
        leadingAndTrailingTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkTextSecondary),
        dense: false,
        visualDensity: VisualDensity.standard,
        horizontalTitleGap: DesignTokens.space3,
        minLeadingWidth: 40,
      ),

      // Tooltip
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.darkTextPrimary,
          borderRadius: BorderRadius.circular(DesignTokens.radiusSm),
        ),
        textStyle: textTheme.labelSmall?.copyWith(color: AppColors.darkBg),
        padding: EdgeInsets.symmetric(horizontal: DesignTokens.space3, vertical: DesignTokens.space2),
        verticalOffset: DesignTokens.space2,
        preferBelow: true,
        excludeFromSemantics: false,
      ),

      // SnackBar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkTextPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkBg),
        actionTextColor: AppColors.softMint,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusMd)),
        behavior: SnackBarBehavior.floating,
        elevation: 4,
        insetPadding: EdgeInsets.all(DesignTokens.space4),
      ),

      // Progress Indicator
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.electricTeal,
        linearTrackColor: AppColors.electricTeal.withValues(alpha: 0.2),
        circularTrackColor: AppColors.electricTeal.withValues(alpha: 0.2),
      ),

      // Slider
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.electricTeal,
        inactiveTrackColor: AppColors.electricTeal.withValues(alpha: 0.2),
        thumbColor: AppColors.electricTeal,
        overlayColor: AppColors.electricTeal.withValues(alpha: 0.12),
        valueIndicatorColor: AppColors.electricTeal,
        valueIndicatorTextStyle: textTheme.labelSmall?.copyWith(color: AppColors.midnightNavy),
        trackHeight: 4,
        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10),
        overlayShape: RoundSliderOverlayShape(overlayRadius: 20),
      ),

      // Switch
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return AppColors.electricTeal;
            return AppColors.darkTextSecondary;
          },
        ),
        trackColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return AppColors.electricTeal.withValues(alpha: 0.5);
            return AppColors.darkBorder;
          },
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return Colors.transparent;
            return AppColors.darkBorder;
          },
        ),
      ),

      // Checkbox
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return AppColors.electricTeal;
            return Colors.transparent;
          },
        ),
        checkColor: WidgetStateProperty.all(AppColors.midnightNavy),
        side: BorderSide(color: AppColors.darkBorder, width: DesignTokens.borderWidthThin),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusXs)),
        overlayColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.hovered)) {
              return AppColors.electricTeal.withValues(alpha: 0.08);
            }
            return null;
          },
        ),
      ),

      // Radio
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return AppColors.electricTeal;
            return AppColors.darkTextSecondary;
          },
        ),
        overlayColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.hovered)) {
              return AppColors.electricTeal.withValues(alpha: 0.08);
            }
            return null;
          },
        ),
      ),

      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.electricTeal,
        foregroundColor: AppColors.midnightNavy,
        elevation: 4,
        focusElevation: 6,
        hoverElevation: 6,
        highlightElevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusLg)),
        extendedTextStyle: textTheme.labelLarge?.copyWith(fontWeight: DesignTokens.weightSemiBold),
        extendedIconLabelSpacing: DesignTokens.space2,
      ),

      // Date Picker
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.darkCard,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: AppColors.midnightNavy,
        headerForegroundColor: AppColors.pureWhite,
        dayBackgroundColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return AppColors.electricTeal;
            if (states.contains(WidgetState.pressed)) return AppColors.electricTeal.withValues(alpha: 0.1);
            if (states.contains(WidgetState.hovered)) return AppColors.electricTeal.withValues(alpha: 0.04);
            if (states.contains(WidgetState.focused)) return AppColors.electricTeal.withValues(alpha: 0.08);
            return Colors.transparent;
          },
        ),
        dayForegroundColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) return AppColors.midnightNavy;
            if (states.contains(WidgetState.disabled)) return AppColors.darkTextSecondary;
            return AppColors.darkTextPrimary;
          },
        ),
        weekdayStyle: textTheme.labelSmall?.copyWith(color: AppColors.darkTextSecondary),
        yearStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkTextPrimary),
        dayStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkTextPrimary),
        todayBackgroundColor: WidgetStateProperty.all(AppColors.electricTeal.withValues(alpha: 0.15)),
        todayForegroundColor: WidgetStateProperty.all(AppColors.electricTeal),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusMd)),
        rangePickerHeaderBackgroundColor: AppColors.midnightNavy,
        rangePickerHeaderForegroundColor: AppColors.pureWhite,
      ),

      // Time Picker
      timePickerTheme: TimePickerThemeData(
        backgroundColor: AppColors.darkCard,
        hourMinuteTextColor: AppColors.electricTeal,
        hourMinuteColor: AppColors.electricTeal.withValues(alpha: 0.15),
        dayPeriodTextColor: AppColors.electricTeal,
        dayPeriodColor: AppColors.electricTeal.withValues(alpha: 0.15),
        dialHandColor: AppColors.electricTeal,
        dialBackgroundColor: AppColors.electricTeal.withValues(alpha: 0.15),
        entryModeIconColor: AppColors.electricTeal,
        helpTextStyle: textTheme.titleMedium?.copyWith(color: AppColors.darkTextPrimary),
        hourMinuteTextStyle: textTheme.displaySmall?.copyWith(fontWeight: DesignTokens.weightBold),
        dayPeriodTextStyle: textTheme.labelLarge?.copyWith(fontWeight: DesignTokens.weightMedium),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.dialogRadius)),
      ),

      // Expansion Tile
      expansionTileTheme: ExpansionTileThemeData(
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        textColor: AppColors.darkTextPrimary,
        collapsedTextColor: AppColors.darkTextPrimary,
        iconColor: AppColors.darkTextSecondary,
        collapsedIconColor: AppColors.darkTextSecondary,
        tilePadding: EdgeInsets.symmetric(horizontal: DesignTokens.space4),
        childrenPadding: EdgeInsets.symmetric(horizontal: DesignTokens.space4, vertical: DesignTokens.space2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          side: BorderSide(color: AppColors.darkBorder, width: DesignTokens.borderWidthThin),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          side: BorderSide(color: AppColors.darkBorder, width: DesignTokens.borderWidthThin),
        ),
      ),

      // Popup Menu
      popupMenuTheme: PopupMenuThemeData(
        surfaceTintColor: Colors.transparent,
        color: AppColors.darkCard,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignTokens.radiusMd)),
        textStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkTextPrimary),
        labelTextStyle: WidgetStateProperty.all(textTheme.bodyMedium?.copyWith(color: AppColors.darkTextPrimary)),
      ),

      // Drawer
      drawerTheme: DrawerThemeData(
        backgroundColor: AppColors.darkCard,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        shadowColor: Colors.black.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(DesignTokens.dialogRadius))),
        scrimColor: Colors.black.withValues(alpha: 0.6),
      ),

      // Page Transitions
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),

      // Visual Density
      visualDensity: VisualDensity.adaptivePlatformDensity,

      // Platform Overrides
      platform: TargetPlatform.windows,
    );
  }

  // ===========================================================================
  // TEXT THEME BUILDER
  // ===========================================================================
  static TextTheme _buildTextTheme({
    required Color primaryColor,
    required Color secondaryColor,
    required Color mutedColor,
  }) {
    return TextTheme(
      // Display
      displayLarge: DesignTokens.displayLarge.copyWith(color: primaryColor),
      displayMedium: DesignTokens.displayMedium.copyWith(color: primaryColor),
      displaySmall: DesignTokens.displaySmall.copyWith(color: primaryColor),

      // Headline
      headlineLarge: DesignTokens.headlineLarge.copyWith(color: primaryColor),
      headlineMedium: DesignTokens.headlineMedium.copyWith(color: primaryColor),
      headlineSmall: DesignTokens.headlineSmall.copyWith(color: primaryColor),

      // Title
      titleLarge: DesignTokens.titleLarge.copyWith(color: primaryColor),
      titleMedium: DesignTokens.titleMedium.copyWith(color: primaryColor),
      titleSmall: DesignTokens.titleSmall.copyWith(color: primaryColor),

      // Body
      bodyLarge: DesignTokens.bodyLarge.copyWith(color: primaryColor),
      bodyMedium: DesignTokens.bodyMedium.copyWith(color: primaryColor),
      bodySmall: DesignTokens.bodySmall.copyWith(color: secondaryColor),

      // Label
      labelLarge: DesignTokens.labelLarge.copyWith(color: primaryColor),
      labelMedium: DesignTokens.labelMedium.copyWith(color: secondaryColor),
      labelSmall: DesignTokens.labelSmall.copyWith(color: mutedColor),
    );
  }
}