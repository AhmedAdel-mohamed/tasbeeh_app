import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Ramadan Lights Decoration
/// زينة حبل النور الرمضاني
class RamadanLightsDecoration extends StatefulWidget {
  const RamadanLightsDecoration({Key? key}) : super(key: key);

  @override
  State<RamadanLightsDecoration> createState() =>
      _RamadanLightsDecorationState();
}

class _RamadanLightsDecorationState extends State<RamadanLightsDecoration>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      // ✅ حجم responsive بدل 120 ثابت
      height: double.infinity,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return CustomPaint(
            painter: RamadanLightsPainter(
              animationValue: _animation.value,
            ),
          );
        },
      ),
    );
  }
}

/// Custom Painter for Ramadan Lights
class RamadanLightsPainter extends CustomPainter {
  final double animationValue;

  RamadanLightsPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // ✅ عدد الخطوط يتكيف مع الارتفاع
    final lineCount = (size.height / 35).floor().clamp(2, 4);

    for (int lineIndex = 0; lineIndex < lineCount; lineIndex++) {
      final yOffset = size.height * 0.15 + (lineIndex * (size.height * 0.28));

      final path = Path();
      path.moveTo(0, yOffset);

      for (int i = 0; i <= 5; i++) {
        final x = (size.width / 5) * i;
        final nextX = (size.width / 5) * (i + 1);
        final controlY = yOffset + (i % 2 == 0 ? 15 : -15);

        if (i < 5) {
          path.quadraticBezierTo(
            (x + nextX) / 2,
            controlY,
            nextX,
            yOffset,
          );
        }
      }

      paint.color = Colors.amber.withOpacity(0.3);
      canvas.drawPath(path, paint);

      for (int i = 0; i <= 10; i++) {
        final x = (size.width / 10) * i;
        final curveIndex = (i / 2).floor();
        final y = yOffset +
            (curveIndex % 2 == 0
                ? math.sin((i / 10) * math.pi * 5) * 15
                : -math.sin((i / 10) * math.pi * 5) * 15);

        if (i % 2 == 0) {
          _drawStar(
            canvas,
            Offset(x, y),
            12,
            _getLightColor(i, lineIndex),
          );
        } else {
          _drawBulb(
            canvas,
            Offset(x, y),
            8,
            _getLightColor(i, lineIndex),
          );
        }
      }
    }

    _drawCrescent(canvas, Offset(size.width / 2, size.height * 0.12), 18);
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    const points = 5;
    const angle = (math.pi * 2) / points;

    for (int i = 0; i < points * 2; i++) {
      final r = i % 2 == 0 ? radius : radius / 2;
      final x = center.dx + r * math.cos(i * angle / 2 - math.pi / 2);
      final y = center.dy + r * math.sin(i * angle / 2 - math.pi / 2);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, paint);
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
  }

  void _drawBulb(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );

    canvas.drawCircle(
      center,
      radius + 4,
      Paint()
        ..color = color.withOpacity(0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    canvas.drawCircle(
      center.translate(-radius / 3, -radius / 3),
      radius / 4,
      Paint()..color = Colors.white.withOpacity(0.8),
    );
  }

  void _drawCrescent(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = Colors.amber.withOpacity(animationValue)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, paint);

    canvas.drawCircle(
      center.translate(radius / 2, -radius / 4),
      radius * 0.85,
      Paint()
        ..color = const Color(0xFF1E1E2E)
        ..style = PaintingStyle.fill,
    );

    canvas.drawCircle(
      center,
      radius + 3,
      Paint()
        ..color = Colors.amber.withOpacity(animationValue * 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    _drawStar(
      canvas,
      center.translate(radius + 15, 5),
      6,
      Colors.amber.withOpacity(animationValue),
    );
  }

  Color _getLightColor(int index, int lineIndex) {
    final colors = [
      Colors.amber,
      Colors.orange,
      Colors.yellow,
      Colors.amber.shade300,
      const Color(0xFFFFD700),
    ];

    final colorIndex = (index + lineIndex) % colors.length;
    final baseColor = colors[colorIndex];
    final twinkle = index % 3 == 0 ? animationValue : 1.0;

    return baseColor.withOpacity(0.6 + (0.4 * twinkle));
  }

  @override
  bool shouldRepaint(covariant RamadanLightsPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
