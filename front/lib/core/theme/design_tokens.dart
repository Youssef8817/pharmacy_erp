import 'package:flutter/material.dart';

/// PharmaPro Design System Tokens
/// Single source of truth for spacing, typography, elevation, radius, and motion.
class DesignTokens {
  DesignTokens._();

  // ===========================================================================
  // SPACING SCALE (4px base grid)
  // ===========================================================================
  static const double space0 = 0;
  static const double space1 = 4; // 4px
  static const double space2 = 8; // 8px
  static const double space3 = 12; // 12px
  static const double space4 = 16; // 16px
  static const double space5 = 20; // 20px
  static const double space6 = 24; // 24px
  static const double space7 = 28; // 28px
  static const double space8 = 32; // 32px
  static const double space10 = 40; // 40px
  static const double space12 = 48; // 48px
  static const double space16 = 64; // 64px

  // Semantic spacing aliases
  static const double xs = space1;
  static const double sm = space2;
  static const double md = space3;
  static const double lg = space4;
  static const double xl = space5;
  static const double xxl = space6;
  static const double xxxl = space8;

  // Component-specific spacing
  static const double cardPadding = space4;
  static const double cardGap = space3;
  static const double sectionGap = space5;
  static const double screenPadding = space4;
  static const double screenPaddingMobile = space3;

  // ===========================================================================
  // BORDER RADIUS
  // ===========================================================================
  static const double radiusNone = 0;
  static const double radiusXs = 4;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;
  static const double radiusXxl = 24;
  static const double radiusFull = 9999;

  // Semantic radius aliases
  static const double inputRadius = radiusMd;
  static const double buttonRadius = radiusMd;
  static const double cardRadius = radiusLg;
  static const double dialogRadius = radiusXl;
  static const double chipRadius = radiusFull;
  static const double avatarRadius = radiusFull;

  // ===========================================================================
  // ELEVATION / SHADOWS
  // ===========================================================================
  static const List<BoxShadow> elevationNone = [];

  static const List<BoxShadow> elevationLevel1 = [
    BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
  ];

  static const List<BoxShadow> elevationLevel2 = [
    BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> elevationLevel3 = [
    BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x0D000000), blurRadius: 8, offset: Offset(0, 4)),
  ];

  static const List<BoxShadow> elevationLevel4 = [
    BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 12)),
    BoxShadow(color: Color(0x0D000000), blurRadius: 12, offset: Offset(0, 6)),
  ];

  // Semantic elevation aliases
  static const List<BoxShadow> cardElevation = elevationLevel1;
  static const List<BoxShadow> cardElevationHover = elevationLevel2;
  static const List<BoxShadow> dialogElevation = elevationLevel3;
  static const List<BoxShadow> dropdownElevation = elevationLevel2;
  static const List<BoxShadow> fabElevation = elevationLevel2;
  static const List<BoxShadow> navBarElevation = elevationLevel1;

  // ===========================================================================
  // TYPOGRAPHY SCALE
  // ===========================================================================
  static const String fontFamily = 'Arial';
  static const String fontFamilyArabic = 'Cairo';
  static const String fontFamilyMono = 'monospace';

  // Font weights
  static const FontWeight weightLight = FontWeight.w300;
  static const FontWeight weightRegular = FontWeight.w400;
  static const FontWeight weightMedium = FontWeight.w500;
  static const FontWeight weightSemiBold = FontWeight.w600;
  static const FontWeight weightBold = FontWeight.w700;
  static const FontWeight weightExtraBold = FontWeight.w800;

  // Line heights (as multiplier of font size)
  static const double lineHeightTight = 1.2;
  static const double lineHeightNormal = 1.5;
  static const double lineHeightRelaxed = 1.6;

  // Text styles - Display
  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 57,
    fontWeight: weightExtraBold,
    height: lineHeightTight,
    letterSpacing: -0.25,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 45,
    fontWeight: weightExtraBold,
    height: lineHeightTight,
    letterSpacing: 0,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 36,
    fontWeight: weightBold,
    height: lineHeightTight,
    letterSpacing: 0,
  );

  // Text styles - Headline
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: weightBold,
    height: lineHeightNormal,
    letterSpacing: 0,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: weightBold,
    height: lineHeightNormal,
    letterSpacing: 0,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: weightSemiBold,
    height: lineHeightNormal,
    letterSpacing: 0,
  );

  // Text styles - Title
  static const TextStyle titleLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: weightSemiBold,
    height: lineHeightNormal,
    letterSpacing: 0,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: weightSemiBold,
    height: lineHeightNormal,
    letterSpacing: 0.15,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: weightMedium,
    height: lineHeightNormal,
    letterSpacing: 0.15,
  );

  // Text styles - Label
  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: weightSemiBold,
    height: lineHeightNormal,
    letterSpacing: 0.1,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: weightMedium,
    height: lineHeightNormal,
    letterSpacing: 0.5,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: weightMedium,
    height: lineHeightNormal,
    letterSpacing: 0.5,
  );

  // Text styles - Body
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: weightRegular,
    height: lineHeightRelaxed,
    letterSpacing: 0.15,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: weightRegular,
    height: lineHeightRelaxed,
    letterSpacing: 0.25,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: weightRegular,
    height: lineHeightNormal,
    letterSpacing: 0.4,
  );

  // Monospace for numbers/currency
  static const TextStyle monoLarge = TextStyle(
    fontFamily: fontFamilyMono,
    fontSize: 16,
    fontWeight: weightBold,
    height: lineHeightNormal,
  );

  static const TextStyle monoMedium = TextStyle(
    fontFamily: fontFamilyMono,
    fontSize: 14,
    fontWeight: weightMedium,
    height: lineHeightNormal,
  );

  static const TextStyle monoSmall = TextStyle(
    fontFamily: fontFamilyMono,
    fontSize: 12,
    fontWeight: weightRegular,
    height: lineHeightNormal,
  );

  // ===========================================================================
  // MOTION / ANIMATION
  // ===========================================================================
  static const Duration durationInstant = Duration(milliseconds: 0);
  static const Duration durationFast = Duration(milliseconds: 100);
  static const Duration durationNormal = Duration(milliseconds: 200);
  static const Duration durationMedium = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 500);

  static const Curve curveStandard = Curves.easeInOutCubic;
  static const Curve curveAccelerate = Curves.easeInCubic;
  static const Curve curveDecelerate = Curves.easeOutCubic;
  static const Curve curveEmphasized = Curves.easeInOutCubicEmphasized;

  // Semantic durations
  static const Duration pageTransition = durationNormal;
  static const Duration cardExpand = durationNormal;
  static const Duration buttonPress = durationFast;
  static const Duration inputFocus = durationFast;
  static const Duration tooltipShow = Duration(milliseconds: 500);
  static const Duration snackbar = Duration(milliseconds: 300);

  // ===========================================================================
  // BORDERS
  // ===========================================================================
  static const double borderWidthThin = 1;
  static const double borderWidthMedium = 1.5;
  static const double borderWidthThick = 2;

  static BorderSide borderSide({
    required Color color,
    double width = borderWidthThin,
  }) => BorderSide(color: color, width: width);

  // ===========================================================================
  // ACCESSIBILITY
  // ===========================================================================
  static const double touchTargetMin = 48.0; // WCAG AA minimum touch target
  static const double touchTargetComfortable = 56.0;
  static const double iconButtonSize = 48.0;

  // ===========================================================================
  // ICON SIZES
  // ===========================================================================
  static const double iconXs = 14;
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double iconXl = 28;
  static const double iconXxl = 32;
  static const double iconXxxl = 48;

  // ===========================================================================
  // BREAKPOINTS (for responsive layouts)
  // ===========================================================================
  static const double breakpointMobile = 600;
  static const double breakpointTablet = 900;
  static const double breakpointDesktop = 1200;
  static const double breakpointWide = 1600;

  // ===========================================================================
  // Z-INDEX LAYERS
  // ===========================================================================
  static const int zIndexBase = 0;
  static const int zIndexDropdown = 100;
  static const int zIndexSticky = 200;
  static const int zIndexFixed = 300;
  static const int zIndexModalBackdrop = 400;
  static const int zIndexModal = 500;
  static const int zIndexPopover = 600;
  static const int zIndexTooltip = 700;
  static const int zIndexToast = 800;
}
