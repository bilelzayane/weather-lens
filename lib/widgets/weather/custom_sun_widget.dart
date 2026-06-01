import 'package:flutter/material.dart';
import 'dart:math' as math;

class CustomSunWidget extends StatefulWidget {
  final double size;
  
  const CustomSunWidget({
    Key? key,
    this.size = 24.0,
  }) : super(key: key);

  @override
  State<CustomSunWidget> createState() => _CustomSunWidgetState();
}

class _CustomSunWidgetState extends State<CustomSunWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20), // Very slow, continuous rotation
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _SunPainter(rotationProgress: _controller.value),
          );
        },
      ),
    );
  }
}

class _SunPainter extends CustomPainter {
  final double rotationProgress;

  _SunPainter({required this.rotationProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Gradient Shader
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    final Gradient gradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFFD700), Color(0xFFFF8C00)], // Bright Yellow to Orange
    );
    final Paint sunPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.fill;

    // Glow Shadow
    final Paint shadowPaint = Paint()
      ..color = const Color(0xFFFF8C00).withOpacity(0.5)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.3)
      ..style = PaintingStyle.fill;

    // 1. Draw Glow Background
    canvas.drawCircle(center, radius * 0.6, shadowPaint);

    // 2. Draw Center Disk
    canvas.drawCircle(center, radius * 0.5, sunPaint);

    // 3. Draw Rays
    final int rayCount = 8;
    final double rayLength = radius * 0.25;
    final double rayThickness = radius * 0.08;
    final double rayDistance = radius * 0.65; // Distance from center to start of ray

    final Paint rayPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = rayThickness
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationProgress * 2 * math.pi); // Rotate the rays

    for (int i = 0; i < rayCount; i++) {
      canvas.rotate((2 * math.pi) / rayCount);
      canvas.drawLine(
        Offset(0, -rayDistance),
        Offset(0, -(rayDistance + rayLength)),
        rayPaint,
      );
    }
    
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SunPainter oldDelegate) {
    return oldDelegate.rotationProgress != rotationProgress;
  }
}
