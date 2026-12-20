import 'package:flutter/material.dart';
import 'package:front/core/theme/design_tokens.dart';

/// Screen size category for responsive layouts.
enum ScreenSize { mobile, tablet, desktop }

/// Centralized responsive breakpoints and helpers.
/// Single source of truth so every screen uses the same thresholds.
class Responsive {
  const Responsive._();

  /// Width breakpoints in logical pixels.
  static double get mobile => DesignTokens.breakpointMobile;   // 600
  static double get tablet => DesignTokens.breakpointTablet;   // 900
  static double get desktop => DesignTokens.breakpointDesktop; // 1200
  static double get wide => DesignTokens.breakpointWide;       // 1600

  /// Detect [ScreenSize] from [BuildContext].
  static ScreenSize of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < mobile) return ScreenSize.mobile;
    if (width < tablet) return ScreenSize.tablet;
    return ScreenSize.desktop;
  }

  /// True when the available width is below the mobile breakpoint.
  static bool isMobile(BuildContext context) => of(context) == ScreenSize.mobile;

  /// True when the available width is between mobile and tablet.
  static bool isTablet(BuildContext context) => of(context) == ScreenSize.tablet;

  /// True when the available width is at or above the tablet breakpoint.
  static bool isDesktop(BuildContext context) => of(context) == ScreenSize.desktop;

  /// Returns the number of grid columns for the current screen size.
  static int gridColumns(BuildContext context) {
    switch (of(context)) {
      case ScreenSize.mobile:
        return 1;
      case ScreenSize.tablet:
        return 2;
      case ScreenSize.desktop:
        return 4;
    }
  }

  /// Returns screen padding appropriate for the current screen size.
  static EdgeInsets screenPadding(BuildContext context) {
    switch (of(context)) {
      case ScreenSize.mobile:
        return EdgeInsets.all(DesignTokens.screenPaddingMobile);
      case ScreenSize.tablet:
        return EdgeInsets.all(DesignTokens.screenPadding);
      case ScreenSize.desktop:
        return EdgeInsets.all(DesignTokens.space5);
    }
  }
}
