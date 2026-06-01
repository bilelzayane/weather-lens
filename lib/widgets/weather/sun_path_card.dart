import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/weather_model.dart';
import '../common/glassmorphism_card.dart';

class SunPathCard extends StatelessWidget {
  final DailyForecast daily;
  final int index;

  const SunPathCard({
    Key? key,
    required this.daily,
    this.index = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sunriseRaw = daily.sunrise?[index];
    final sunsetRaw = daily.sunset?[index];
    final sunriseStr = sunriseRaw != null ? DateFormat('hh:mm a').format(DateTime.parse(sunriseRaw)) : '--:--';
    final sunsetStr = sunsetRaw != null ? DateFormat('hh:mm a').format(DateTime.parse(sunsetRaw)) : '--:--';

    double srMin = 360; // Default 6 AM
    double ssMin = 1080; // Default 6 PM
    double nowMin = 720; // Default 12 PM

    if (sunriseRaw != null && sunsetRaw != null) {
      final sr = DateTime.parse(sunriseRaw);
      final ss = DateTime.parse(sunsetRaw);
      final now = DateTime.now();

      srMin = sr.hour * 60.0 + sr.minute;
      ssMin = ss.hour * 60.0 + ss.minute;
      nowMin = now.hour * 60.0 + now.minute;
    }

    return GlassmorphismCard(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.wb_sunny_outlined, color: Colors.white70, size: 16),
              SizedBox(width: 8),
              Text(
                'DAYLIGHT',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              const height = 150.0;
              final cy = height / 2 + 10;
              const pad = 50.0; // Fixed padding for sunrise/sunset anchors

              return SizedBox(
                width: width,
                height: height,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: srMin, end: nowMin),
                      duration: const Duration(seconds: 2),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        return CustomPaint(
                          size: Size(width, height),
                          painter: SunPathPainter(
                            currentMinutes: value,
                            sunriseMinutes: srMin,
                            sunsetMinutes: ssMin,
                          ),
                        );
                      }
                    ),
                    // Sunrise Text (Left Aligned, icon centered exactly at pad)
                    Positioned(
                      left: pad - 8,
                      top: cy + 12,
                      width: 100,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.wb_twilight, color: Colors.white70, size: 16),
                          const SizedBox(height: 8),
                          const Text('Sunrise', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          Text(sunriseStr, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                    // Sunset Text (Right Aligned, icon centered exactly at width - pad)
                    Positioned(
                      right: pad - 8,
                      top: cy + 12,
                      width: 100,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Icon(Icons.nightlight_round, color: Colors.white70, size: 16),
                          const SizedBox(height: 8),
                          const Text('Sunset', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          Text(sunsetStr, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }
          ),
        ],
      ),
    );
  }
}

class SunPathPainter extends CustomPainter {
  final double currentMinutes;
  final double sunriseMinutes;
  final double sunsetMinutes;

  SunPathPainter({
    required this.currentMinutes,
    required this.sunriseMinutes,
    required this.sunsetMinutes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cy = h / 2 + 10; 

    const double pad = 50.0;
    final double nightDip = cy + 20;
    final double dayControlY = cy - 120; // Peak will be at cy - 60

    // 1. Horizon Line
    final horizonPaint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(10, cy), Offset(w - 10, cy), horizonPaint);

    // 2. Day Path (Solid White Fine Stroke)
    final dayPath = Path();
    dayPath.moveTo(pad, cy);
    dayPath.quadraticBezierTo(w / 2, dayControlY, w - pad, cy);

    final dayPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawPath(dayPath, dayPaint);

    // 3. Night Path Left (Dashed)
    final nightLeftPath = Path();
    nightLeftPath.moveTo(10, nightDip);
    nightLeftPath.quadraticBezierTo(30, nightDip, pad, cy);
    _drawDashedPath(canvas, nightLeftPath);

    // 4. Night Path Right (Dashed)
    final nightRightPath = Path();
    nightRightPath.moveTo(w - pad, cy);
    nightRightPath.quadraticBezierTo(w - 30, nightDip, w - 10, nightDip);
    _drawDashedPath(canvas, nightRightPath);

    // 5. Sun Dot Position (Mathematical Bezier Plotting)
    double sunX = 0;
    double sunY = 0;

    if (currentMinutes <= sunriseMinutes) {
      // Clamped to avoid division by zero
      double t = (sunriseMinutes > 0) ? currentMinutes / sunriseMinutes : 0;
      sunX = math.pow(1-t, 2) * 10 + 2*(1-t)*t * 30 + math.pow(t, 2) * pad;
      sunY = math.pow(1-t, 2) * nightDip + 2*(1-t)*t * nightDip + math.pow(t, 2) * cy;
    } else if (currentMinutes <= sunsetMinutes) {
      double t = (currentMinutes - sunriseMinutes) / (sunsetMinutes - sunriseMinutes);
      sunX = math.pow(1-t, 2) * pad + 2*(1-t)*t * (w/2) + math.pow(t, 2) * (w - pad);
      sunY = math.pow(1-t, 2) * cy + 2*(1-t)*t * dayControlY + math.pow(t, 2) * cy;
    } else {
      double t = (currentMinutes - sunsetMinutes) / (1440 - sunsetMinutes);
      sunX = math.pow(1-t, 2) * (w - pad) + 2*(1-t)*t * (w - 30) + math.pow(t, 2) * (w - 10);
      sunY = math.pow(1-t, 2) * cy + 2*(1-t)*t * nightDip + math.pow(t, 2) * nightDip;
    }

    // Glowing White Sun Dot
    final sunPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    canvas.drawCircle(Offset(sunX, sunY), 6, sunPaint);
    canvas.drawCircle(Offset(sunX, sunY), 4, Paint()..color = Colors.white);
  }

  void _drawDashedPath(Canvas canvas, Path path) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final double len = 4.0; 
        final double gap = 4.0; 
        canvas.drawPath(metric.extractPath(distance, distance + len), paint);
        distance += len + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant SunPathPainter oldDelegate) {
    return oldDelegate.currentMinutes != currentMinutes;
  }
}

