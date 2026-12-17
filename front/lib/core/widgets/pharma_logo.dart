import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// PharmaPro logo matching the exact cross + leaf emblem from the design mockup.
class PharmaLogo extends StatelessWidget {
  final double size;
  final bool darkBackground;
  final bool showText;

  const PharmaLogo({
    super.key,
    this.size = 44,
    this.darkBackground = true,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _PharmaProEmblemPainter(
              cutoutColor: darkBackground
                  ? AppColors.midnightNavy
                  : AppColors.pureWhite,
            ),
          ),
        ),
        if (showText) ...[
          const SizedBox(height: 8),
          Text(
            'PharmaPro',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: size * 0.38,
              fontWeight: FontWeight.w800,
              color: darkBackground
                  ? AppColors.pureWhite
                  : AppColors.midnightNavy,
              height: 1.15,
            ),
          ),
          Text(
            'Smart Pharmacy ERP',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: size * 0.20,
              fontWeight: FontWeight.w500,
              color: darkBackground
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

class _PharmaProEmblemPainter extends CustomPainter {
  const _PharmaProEmblemPainter({required this.cutoutColor});

  final Color cutoutColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final crossPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.electricTeal, AppColors.tealDark],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    // Rounded medical cross (+)
    final armThick = w * 0.36;
    final radius = Radius.circular(w * 0.08);
    final vBar = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.5), width: armThick, height: h * 0.92),
      radius,
    );
    final hBar = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.5), width: w * 0.92, height: armThick),
      radius,
    );

    canvas.drawRRect(vBar, crossPaint);
    canvas.drawRRect(hBar, crossPaint);

    // Negative-space leaf stem & veins rising from bottom-left into center
    final stemPaint = Paint()
      ..color = cutoutColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round;

    final stemPath = Path()
      ..moveTo(w * 0.26, h * 0.78)
      ..quadraticBezierTo(w * 0.44, h * 0.62, w * 0.52, h * 0.34);
    canvas.drawPath(stemPath, stemPaint);

    final rightLeaf = Path()
      ..moveTo(w * 0.45, h * 0.56)
      ..quadraticBezierTo(w * 0.64, h * 0.54, w * 0.72, h * 0.40);
    canvas.drawPath(rightLeaf, stemPaint);

    final leftLeaf = Path()
      ..moveTo(w * 0.42, h * 0.52)
      ..quadraticBezierTo(w * 0.28, h * 0.44, w * 0.24, h * 0.34);
    canvas.drawPath(leftLeaf, stemPaint);
  }

  @override
  bool shouldRepaint(covariant _PharmaProEmblemPainter oldDelegate) =>
      oldDelegate.cutoutColor != cutoutColor;
}
