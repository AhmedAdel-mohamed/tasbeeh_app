import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Floating Stars Animation (نجوم متحركة في الخلفية)
class FloatingStars extends StatefulWidget {
  const FloatingStars({Key? key}) : super(key: key);

  @override
  State<FloatingStars> createState() => _FloatingStarsState();
}

class _FloatingStarsState extends State<FloatingStars>
    with SingleTickerProviderStateMixin {
  
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: FloatingStarsPainter(
            animationValue: _controller.value,
          ),
          child: Container(),
        );
      },
    );
  }
}

class FloatingStarsPainter extends CustomPainter {
  final double animationValue;
  
  FloatingStarsPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42); // Fixed seed for consistent positions
    
    // رسم 15 نجمة متحركة
    for (int i = 0; i < 15; i++) {
      final x = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      
      // حركة لأعلى وأسفل
      final y = baseY + math.sin((animationValue * 2 * math.pi) + i) * 10;
      
      // تأثير الوميض
      final opacity = 0.3 + (math.sin((animationValue * 2 * math.pi * 2) + i) * 0.3);
      
      _drawStar(
        canvas,
        Offset(x, y),
        3 + (i % 3).toDouble(),
        Colors.amber.withOpacity(opacity.abs()),
      );
    }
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
  }

  @override
  bool shouldRepaint(covariant FloatingStarsPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

/// Ramadan Greeting Badge (بطاقة تهنئة رمضان)
class RamadanGreetingBadge extends StatelessWidget {
  const RamadanGreetingBadge({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.amber.withOpacity(0.3),
            Colors.orange.withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.amber.withOpacity(0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.amber.withOpacity(0.2),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '🌙',
            style: TextStyle(fontSize: 20),
          ),
          const SizedBox(width: 8),
          const Text(
            'رمضان كريم',
            style: TextStyle(
              color: Colors.amber,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            '✨',
            style: TextStyle(fontSize: 20),
          ),
        ],
      ),
    );
  }
}

/// Corner Decoration (زخرفة الزوايا)
class CornerDecoration extends StatelessWidget {
  final Alignment alignment;
  
  const CornerDecoration({
    Key? key,
    this.alignment = Alignment.topLeft,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Align(
        alignment: alignment,
        child: CustomPaint(
          size: const Size(60, 60),
          painter: CornerDecorationPainter(alignment: alignment),
        ),
      ),
    );
  }
}

class CornerDecorationPainter extends CustomPainter {
  final Alignment alignment;
  
  CornerDecorationPainter({required this.alignment});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.amber.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    final path = Path();
    
    // رسم زخرفة إسلامية بسيطة
    if (alignment == Alignment.topLeft) {
      path.moveTo(0, 30);
      path.quadraticBezierTo(0, 0, 30, 0);
      path.moveTo(10, 30);
      path.quadraticBezierTo(10, 10, 30, 10);
    } else if (alignment == Alignment.topRight) {
      path.moveTo(size.width, 30);
      path.quadraticBezierTo(size.width, 0, size.width - 30, 0);
      path.moveTo(size.width - 10, 30);
      path.quadraticBezierTo(size.width - 10, 10, size.width - 30, 10);
    } else if (alignment == Alignment.bottomLeft) {
      path.moveTo(0, size.height - 30);
      path.quadraticBezierTo(0, size.height, 30, size.height);
      path.moveTo(10, size.height - 30);
      path.quadraticBezierTo(10, size.height - 10, 30, size.height - 10);
    } else if (alignment == Alignment.bottomRight) {
      path.moveTo(size.width, size.height - 30);
      path.quadraticBezierTo(size.width, size.height, size.width - 30, size.height);
      path.moveTo(size.width - 10, size.height - 30);
      path.quadraticBezierTo(size.width - 10, size.height - 10, size.width - 30, size.height - 10);
    }
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
