// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class ShieldPhoneGraphic extends StatelessWidget {
  const ShieldPhoneGraphic({
    super.key,
    this.size = 112,
    this.isConnected = false,
  });

  final double size;
  final bool isConnected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ShieldPhonePainter(
          primary: scheme.primary,
          container: scheme.primaryContainer,
          onContainer: scheme.onPrimaryContainer,
          accent: isConnected ? const Color(0xFF16A34A) : scheme.tertiary,
        ),
      ),
    );
  }
}

class _ShieldPhonePainter extends CustomPainter {
  _ShieldPhonePainter({
    required this.primary,
    required this.container,
    required this.onContainer,
    required this.accent,
  });

  final Color primary;
  final Color container;
  final Color onContainer;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgPaint = Paint()..color = container.withValues(alpha: 0.7);
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.45, bgPaint);

    final shieldPath = Path()
      ..moveTo(w * 0.5, h * 0.14)
      ..lineTo(w * 0.78, h * 0.25)
      ..lineTo(w * 0.78, h * 0.50)
      ..quadraticBezierTo(w * 0.78, h * 0.75, w * 0.5, h * 0.87)
      ..quadraticBezierTo(w * 0.22, h * 0.75, w * 0.22, h * 0.50)
      ..lineTo(w * 0.22, h * 0.25)
      ..close();

    final shieldPaint = Paint()
      ..color = primary
      ..style = PaintingStyle.fill;
    canvas.drawPath(shieldPath, shieldPaint);

    final phoneRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.51),
        width: w * 0.24,
        height: h * 0.36,
      ),
      Radius.circular(w * 0.045),
    );
    final phonePaint = Paint()..color = container;
    canvas.drawRRect(phoneRect, phonePaint);

    final screenRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.50),
        width: w * 0.17,
        height: h * 0.25,
      ),
      Radius.circular(w * 0.02),
    );
    canvas.drawRRect(
      screenRect,
      Paint()..color = onContainer.withValues(alpha: 0.16),
    );

    final badgeCenter = Offset(w * 0.72, h * 0.72);
    canvas.drawCircle(badgeCenter, w * 0.12, Paint()..color = accent);
    final checkPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final checkPath = Path()
      ..moveTo(badgeCenter.dx - w * 0.05, badgeCenter.dy)
      ..lineTo(badgeCenter.dx - w * 0.01, badgeCenter.dy + w * 0.04)
      ..lineTo(badgeCenter.dx + w * 0.06, badgeCenter.dy - w * 0.04);
    canvas.drawPath(checkPath, checkPaint);
  }

  @override
  bool shouldRepaint(covariant _ShieldPhonePainter oldDelegate) {
    return oldDelegate.primary != primary ||
        oldDelegate.container != container ||
        oldDelegate.accent != accent;
  }
}
