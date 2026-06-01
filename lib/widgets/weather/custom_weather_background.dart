import 'package:flutter/material.dart';
import 'dart:math' as math;

class CustomWeatherBackground extends StatefulWidget {
  final int weatherCode;
  final bool isDay;
  final ValueNotifier<double>? scrollOffsetNotifier;

  const CustomWeatherBackground({
    Key? key,
    required this.weatherCode,
    required this.isDay,
    this.scrollOffsetNotifier,
  }) : super(key: key);

  @override
  State<CustomWeatherBackground> createState() => _CustomWeatherBackgroundState();
}

class _CustomWeatherBackgroundState extends State<CustomWeatherBackground> with TickerProviderStateMixin {
  late AnimationController _sunController;
  late AnimationController _cloudController;
  late AnimationController _rainController;
  late AnimationController _nightController;
  late AnimationController _sunBeamController;

  @override
  void initState() {
    super.initState();
    _sunController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _cloudController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat();

    _rainController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    _nightController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 45),
    )..repeat();

    _sunBeamController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
  }

  @override
  void dispose() {
    _sunController.dispose();
    _cloudController.dispose();
    _rainController.dispose();
    _nightController.dispose();
    _sunBeamController.dispose();
    super.dispose();
  }

  List<Color> _getGradientColors() {
    if (!widget.isDay) {
      return [const Color(0xFF0F2027), const Color(0xFF203A43), const Color(0xFF2C5364)];
    }
    if (widget.weatherCode <= 3) {
      return [const Color(0xFF4FACFE), const Color(0xFF00F2FE)];
    } else if (widget.weatherCode >= 45 && widget.weatherCode <= 48) {
      return [const Color(0xFF757F9A), const Color(0xFFD7DDE8)];
    } else if (widget.weatherCode >= 50 && widget.weatherCode <= 67 || widget.weatherCode >= 80 && widget.weatherCode <= 82 || widget.weatherCode >= 95) {
      return [const Color(0xFF232526), const Color(0xFF414345)];
    } else if (widget.weatherCode >= 71 && widget.weatherCode <= 77 || widget.weatherCode >= 85 && widget.weatherCode <= 86) {
      return [const Color(0xFFE0EAFC), const Color(0xFFD8E4FA), const Color(0xFFCFDEF3)];
    }
    return [const Color(0xFF4FACFE), const Color(0xFF00F2FE)];
  }

  @override
  Widget build(BuildContext context) {
    final colors = _getGradientColors();
    
    final bool showSun = widget.isDay && widget.weatherCode <= 3;
    final bool showStars = !widget.isDay && widget.weatherCode <= 3;
    final bool showClouds = widget.weatherCode >= 1;
    final bool showRain = widget.weatherCode >= 50 && widget.weatherCode <= 67;

    return Stack(
      children: [
        // Base Gradient
        AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors,
            ),
          ),
        ),

        // Stars (Clear Night) & Lunar Glow
        if (showStars) ...[
          // Lunar Glow
          Positioned(
            top: -100,
            right: -100,
            child: AnimatedBuilder(
              animation: _sunController,
              builder: (context, child) {
                final scale = 1.0 + (_sunController.value * 0.03); // Breathe by 3%
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 400,
                    height: 400,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.blue.shade100.withOpacity(0.15),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Dynamic Star System
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: Listenable.merge([_sunController, _nightController]),
                builder: (context, child) {
                  return CustomPaint(
                    painter: _StarPainter(
                      twinkleValue: _sunController.value,
                      driftValue: _nightController.value,
                    ),
                  );
                },
              ),
            ),
          ),
        ],

        // Breathing Sun with Parallax, Beams, and Dust
        if (showSun)
          AnimatedBuilder(
            animation: widget.scrollOffsetNotifier ?? ValueNotifier(0.0),
            builder: (context, child) {
              final scrollOffset = widget.scrollOffsetNotifier?.value ?? 0.0;
              final parallaxOffset = -scrollOffset * 0.4;
              
              return Positioned(
                top: 60.0 + parallaxOffset,
                right: -60.0,
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_sunController, _sunBeamController]),
                    builder: (context, child) {
                      final scale = 1.0 + (_sunController.value * 0.05);
                      final blur = 100.0 + (_sunController.value * 50.0);
                      final innerBlur = 80.0 + (_sunController.value * 20.0);
                      
                      return Transform.scale(
                        scale: scale,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            // Rotating Beams & Dust
                            Positioned(
                              top: -150,
                              right: -150,
                              child: CustomPaint(
                                size: const Size(600, 600),
                                painter: _SunPainter(
                                  rotationValue: _sunBeamController.value,
                                ),
                              ),
                            ),
                            // Sun Core
                            Container(
                              width: 300,
                              height: 300,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.05),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.1),
                                    blurRadius: blur,
                                    spreadRadius: 50,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Container(
                                  width: 200,
                                  height: 200,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withOpacity(0.1),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.yellow.withOpacity(0.2),
                                        blurRadius: innerBlur,
                                        spreadRadius: 20,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),

        // Clouds
        if (showClouds)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _cloudController,
              builder: (context, child) {
                return CustomPaint(
                  painter: _CloudPainter(
                    animationValue: _cloudController.value,
                    isDark: !widget.isDay || widget.weatherCode >= 50,
                  ),
                );
              },
            ),
          ),
          
        // Rain
        if (showRain)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _rainController,
              builder: (context, child) {
                return CustomPaint(
                  painter: _RainPainter(
                    animationValue: _rainController.value,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _SunPainter extends CustomPainter {
  final double rotationValue;

  _SunPainter({required this.rotationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // Draw 3 Beams
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationValue * 2 * math.pi); // 0 to 360 degrees
    
    final beamPaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.white.withOpacity(0.10), Colors.transparent],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: size.width / 2));

    for (int i = 0; i < 3; i++) {
      canvas.rotate((2 * math.pi) / 3); // 120 degrees apart
      
      final path = Path();
      path.moveTo(0, 0);
      path.lineTo(size.width / 2, -40);
      path.arcToPoint(Offset(size.width / 2, 40), radius: Radius.circular(size.width / 2));
      path.close();
      
      canvas.drawPath(path, beamPaint);
    }
    canvas.restore();
    
    // Draw Solar Dust (Particles drifting across the sun)
    final dustPaint = Paint()..color = Colors.white.withOpacity(0.4);
    final random = math.Random(888); // Fixed seed for consistent dust layout
    
    for (int i = 0; i < 60; i++) {
      final startX = random.nextDouble() * size.width;
      final startY = random.nextDouble() * size.height;
      final speed = random.nextDouble() * 0.5 + 0.5;
      
      // Drift slowly upwards and rightwards
      final x = (startX + (rotationValue * size.width * speed)) % size.width;
      final y = (startY - (rotationValue * size.height * speed)) % size.height;
      
      // Only draw dust if it's near the center (the sun)
      final dist = (Offset(x, y) - center).distance;
      if (dist < 250) {
        final opacity = (1.0 - (dist / 250)).clamp(0.0, 1.0); // Fades out at edges
        dustPaint.color = Colors.white.withOpacity(opacity * 0.5);
        canvas.drawCircle(Offset(x, y), random.nextDouble() * 2 + 0.5, dustPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SunPainter oldDelegate) {
    return oldDelegate.rotationValue != rotationValue;
  }
}

class _CloudPainter extends CustomPainter {
  final double animationValue;
  final bool isDark;

  _CloudPainter({required this.animationValue, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark ? Colors.white.withOpacity(0.05) : Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);

    final offset1 = animationValue * size.width;
    final offset2 = (animationValue * 1.5) * size.width;

    _drawCloud(canvas, paint, size.width * 0.2 + offset1, size.height * 0.3, size.width * 0.5);
    _drawCloud(canvas, paint, size.width * 0.2 + offset1 - size.width, size.height * 0.3, size.width * 0.5);

    _drawCloud(canvas, paint, size.width * 0.7 - offset2, size.height * 0.15, size.width * 0.4);
    _drawCloud(canvas, paint, size.width * 0.7 - offset2 + size.width, size.height * 0.15, size.width * 0.4);
  }

  void _drawCloud(Canvas canvas, Paint paint, double x, double y, double width) {
    final rect = Rect.fromCenter(center: Offset(x, y), width: width, height: width * 0.6);
    canvas.drawOval(rect, paint);
    canvas.drawOval(Rect.fromCenter(center: Offset(x - width * 0.2, y + width * 0.1), width: width * 0.7, height: width * 0.5), paint);
    canvas.drawOval(Rect.fromCenter(center: Offset(x + width * 0.2, y - width * 0.1), width: width * 0.8, height: width * 0.6), paint);
  }

  @override
  bool shouldRepaint(covariant _CloudPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue || oldDelegate.isDark != isDark;
  }
}

class _RainPainter extends CustomPainter {
  final double animationValue;

  _RainPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final random = math.Random(42); // fixed seed for consistent drops layout
    
    for (int i = 0; i < 100; i++) {
      final startX = random.nextDouble() * size.width;
      final speedOffset = random.nextDouble() * 2.0 + 1.0;
      
      // Calculate Y position based on animation value
      double yPos = (random.nextDouble() * size.height) + (animationValue * size.height * speedOffset);
      yPos = yPos % size.height; // Wrap around
      
      canvas.drawLine(
        Offset(startX, yPos),
        Offset(startX + 2, yPos + 10), // slight angle for realistic rain
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RainPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

class _StarPainter extends CustomPainter {
  final double twinkleValue;
  final double driftValue;

  _StarPainter({required this.twinkleValue, required this.driftValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final random = math.Random(12345); // Fixed seed for static stars

    for (int i = 0; i < 150; i++) {
      final startX = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.5 + 0.5;
      
      // Horizontal drift (moves right, wraps around)
      final x = (startX + (driftValue * size.width)) % size.width;
      
      // Calculate a twinkling phase offset for each star so they don't twinkle together
      final phaseOffset = random.nextDouble() * math.pi * 2;
      
      // Use sine wave based on twinkleValue (0-1) to create twinkle
      final twinkle = (math.sin(twinkleValue * math.pi * 2 + phaseOffset) + 1) / 2; // 0.0 to 1.0
      
      final baseOpacity = random.nextDouble() * 0.3 + 0.1; // 0.1 to 0.4 opacity
      final opacity = baseOpacity + (twinkle * 0.4); // Boost opacity when twinkling

      paint.color = Colors.white.withOpacity(opacity.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
    
    // Shooting Star Logic
    // Trigger when driftValue is between 0.1 and 0.15 (a 2.25 second window every 45s)
    if (driftValue > 0.1 && driftValue < 0.15) {
      final shootProgress = (driftValue - 0.1) / 0.05; // 0.0 to 1.0
      
      // Calculate shooting star position (moves diagonally from top-right to bottom-left)
      final startX = size.width * 0.8;
      final startY = size.height * 0.1;
      final endX = size.width * 0.2;
      final endY = size.height * 0.6;
      
      final currentX = startX + (endX - startX) * shootProgress;
      final currentY = startY + (endY - startY) * shootProgress;
      
      // Fades out near the end
      final shootOpacity = math.sin(shootProgress * math.pi).clamp(0.0, 1.0); // 0 -> 1 -> 0
      
      final shootPaint = Paint()
        ..color = Colors.white.withOpacity(shootOpacity)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
        
      // Draw a line with a small tail
      canvas.drawLine(
        Offset(currentX, currentY),
        Offset(currentX + 20, currentY - 20),
        shootPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) {
    return oldDelegate.twinkleValue != twinkleValue || oldDelegate.driftValue != driftValue;
  }
}
