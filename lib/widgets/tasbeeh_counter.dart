import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import '../providers/tasbeeh_provider.dart';

/// Tasbeeh Counter Widget
/// مكون عداد السبحة
class TasbeehCounter extends StatefulWidget {
  const TasbeehCounter({Key? key}) : super(key: key);

  @override
  State<TasbeehCounter> createState() => _TasbeehCounterState();
}

class _TasbeehCounterState extends State<TasbeehCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTap(TasbeehProvider provider) {
    _animationController.forward().then((_) {
      _animationController.reverse();
    });
    provider.increment();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TasbeehProvider>(
      builder: (context, provider, child) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ✅ LayoutBuilder بدل الأحجام الثابتة
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = math.min(
                      constraints.maxWidth * 0.85,
                      constraints.maxHeight * 0.92,
                    );
                    final innerSize = size * 0.75;
                    final beadRadius = size * 0.47;
                    final beadSize = size * 0.05;

                    return Center(
                      child: SizedBox(
                        height: size,
                        width: size,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Background circle
                            CustomPaint(
                              size: Size(size, size),
                              painter: CircularProgressPainter(
                                progress: provider.progress,
                                backgroundColor: Colors.white.withOpacity(0.1),
                                progressColor: Colors.amber,
                              ),
                            ),

                            // Counter button
                            GestureDetector(
                              onTap: () => _onTap(provider),
                              child: AnimatedBuilder(
                                animation: _scaleAnimation,
                                builder: (context, child) {
                                  return Transform.scale(
                                    scale: _scaleAnimation.value,
                                    child: Container(
                                      width: innerSize,
                                      height: innerSize,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: [
                                            Colors.amber.shade400,
                                            Colors.amber.shade700,
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.amber.withOpacity(0.5),
                                            blurRadius: 20,
                                            spreadRadius: 5,
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // ✅ font size نسبة من الحجم
                                          Text(
                                            '${provider.currentCount}',
                                            style: TextStyle(
                                              fontSize: size * 0.22,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black,
                                              fontFamily: 'Cairo',
                                            ),
                                          ),

                                          Container(
                                            width: innerSize * 0.5,
                                            height: 2,
                                            color:
                                                Colors.black.withOpacity(0.3),
                                          ),

                                          SizedBox(height: size * 0.025),

                                          Text(
                                            '${provider.targetCount}',
                                            style: TextStyle(
                                              fontSize: size * 0.10,
                                              fontWeight: FontWeight.bold,
                                              color:
                                                  Colors.black.withOpacity(0.6),
                                            ),
                                          ),

                                          SizedBox(height: size * 0.012),

                                          Text(
                                            'اضغط للعد',
                                            style: TextStyle(
                                              fontSize: size * 0.045,
                                              color:
                                                  Colors.black.withOpacity(0.5),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                            // ✅ الخرزات - responsive
                            ...List.generate(12, (index) {
                              final angle = (index * 30) * math.pi / 180;
                              final x = beadRadius * math.cos(angle);
                              final y = beadRadius * math.sin(angle);

                              final beadCount =
                                  (provider.currentCount / provider.targetCount * 12)
                                      .ceil();

                              return Positioned(
                                left: size / 2 + x - beadSize / 2,
                                top: size / 2 + y - beadSize / 2,
                                child: Container(
                                  width: beadSize,
                                  height: beadSize,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: index < beadCount
                                        ? Colors.amber
                                        : Colors.white.withOpacity(0.2),
                                    boxShadow: [
                                      if (index < beadCount)
                                        BoxShadow(
                                          color: Colors.amber.withOpacity(0.6),
                                          blurRadius: 8,
                                          spreadRadius: 2,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              // Progress text
              Text(
                '${(provider.progress * 100).toInt()}% مكتمل',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Custom Circular Progress Painter
class CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final Color progressColor;

  CircularProgressPainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
