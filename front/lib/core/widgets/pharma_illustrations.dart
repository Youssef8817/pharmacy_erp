import 'package:flutter/material.dart';
import 'package:front/core/theme/app_colors.dart';

/// Crisp 3D-styled vector illustration for the Dashboard welcome banner.
class HeroPharmacyIllustration extends StatelessWidget {
  const HeroPharmacyIllustration({super.key, this.height = 96});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: height * 1.45,
      height: height,
      child: CustomPaint(painter: _HeroPharmacyPainter()),
    );
  }
}

class _HeroPharmacyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft glowing backdrop circle
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.electricTeal.withValues(alpha: 0.22),
          AppColors.electricTeal.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.5, h * 0.52), radius: h * 0.55));
    canvas.drawCircle(Offset(w * 0.5, h * 0.52), h * 0.55, glowPaint);

    // Stylized medicine bottle in center
    final bottleRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.34, h * 0.26, w * 0.32, h * 0.62),
      const Radius.circular(10),
    );
    final bottlePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFFFF), Color(0xFFE2F5F2)],
      ).createShader(bottleRect.outerRect);
    canvas.drawRRect(bottleRect, bottlePaint);
    canvas.drawRRect(
      bottleRect,
      Paint()
        ..color = AppColors.electricTeal.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Bottle cap
    final capRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.38, h * 0.14, w * 0.24, h * 0.13),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      capRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [AppColors.electricTeal, AppColors.tealDark],
        ).createShader(capRect.outerRect),
    );

    // Blue medical cross on bottle
    final crossPaint = Paint()..color = AppColors.skyBlue;
    final cx = w * 0.50;
    final cy = h * 0.57;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: w * 0.12, height: h * 0.09),
        const Radius.circular(3),
      ),
      crossPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: w * 0.045, height: h * 0.22),
        const Radius.circular(3),
      ),
      crossPaint,
    );

    // Floating capsule pill (left)
    _drawCapsule(canvas, Offset(w * 0.18, h * 0.62), -0.45, h * 0.22);
    // Floating capsule pill (right)
    _drawCapsule(canvas, Offset(w * 0.80, h * 0.44), 0.55, h * 0.20);
  }

  void _drawCapsule(Canvas canvas, Offset center, double angle, double length) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final r = length * 0.28;
    final rect = Rect.fromCenter(center: Offset.zero, width: length, height: r * 2);
    // Left half (teal)
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(-length / 2, -r, length / 2, r * 2));
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(r)),
      Paint()..color = AppColors.electricTeal,
    );
    canvas.restore();
    // Right half (white)
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, -r, length / 2, r * 2));
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(r)),
      Paint()..color = Colors.white,
    );
    canvas.restore();
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(r)),
      Paint()
        ..color = AppColors.midnightNavy.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 3D-styled product visual for POS medicine cards (bottle, capsule, or box).
class MedicineProductVisual extends StatelessWidget {
  const MedicineProductVisual({
    super.key,
    required this.variant,
    this.size = 56,
  });

  /// 0 = bottle, 1 = capsule, 2 = box
  final int variant;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.softMint.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: Icon(
          switch (variant % 3) {
            0 => Icons.medication_liquid_rounded,
            1 => Icons.medication_rounded,
            _ => Icons.vaccines_rounded,
          },
          size: size * 0.56,
          color: switch (variant % 3) {
            0 => AppColors.skyBlue,
            1 => AppColors.electricTeal,
            _ => AppColors.tealDark,
          },
        ),
      ),
    );
  }
}
