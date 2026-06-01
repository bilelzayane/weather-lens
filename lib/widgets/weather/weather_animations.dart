import 'dart:math';
import 'package:flutter/material.dart';

class WeatherAnimations extends StatelessWidget {
  final int weatherCode;
  final bool isDay;

  const WeatherAnimations({
    Key? key,
    required this.weatherCode,
    required this.isDay,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (weatherCode <= 2 && weatherCode >= 0) {
      // Clear/Sunny: Pulsing Glow
      return const _PulsingGlow();
    } else if (weatherCode >= 50 && weatherCode <= 67 || weatherCode >= 80 && weatherCode <= 82) {
      // Rain
      return const _RainAnimation();
    } else if (weatherCode >= 45 && weatherCode <= 48 || weatherCode == 3) {
      // Cloudy
      return const _CloudyAnimation();
    } else if (weatherCode >= 71 && weatherCode <= 77 || weatherCode >= 85 && weatherCode <= 86) {
      // Snow (fallback to rain painter but white dots)
      return const _RainAnimation(isSnow: true);
    } else if (weatherCode >= 95) {
      // Thunderstorm
      return const _RainAnimation();
    }
    
    // Default
    return const SizedBox.shrink();
  }
}

class _PulsingGlow extends StatefulWidget {
  const _PulsingGlow({Key? key}) : super(key: key);

  @override
  State<_PulsingGlow> createState() => _PulsingGlowState();
}

class _PulsingGlowState extends State<_PulsingGlow> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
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
        return Opacity(
          opacity: 0.1 + (_controller.value * 0.15),
          child: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topRight,
                radius: 1.5,
                colors: [Colors.white, Colors.transparent],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CloudyAnimation extends StatefulWidget {
  const _CloudyAnimation({Key? key}) : super(key: key);

  @override
  State<_CloudyAnimation> createState() => _CloudyAnimationState();
}

class _CloudyAnimationState extends State<_CloudyAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = _controller.value;
        return Stack(
          children: [
            Positioned(
              top: 100,
              left: (progress * screenWidth * 2) - screenWidth,
              child: const Icon(Icons.cloud, color: Colors.white24, size: 120),
            ),
            Positioned(
              top: 250,
              left: screenWidth - ((progress * 1.5) % 1.0 * screenWidth * 2),
              child: const Icon(Icons.cloud, color: Colors.white12, size: 180),
            ),
            Positioned(
              top: 50,
              left: ((progress * 0.5) % 1.0 * screenWidth * 3) - screenWidth,
              child: const Icon(Icons.cloud, color: Colors.white30, size: 80),
            ),
          ],
        );
      },
    );
  }
}

class _RainAnimation extends StatefulWidget {
  final bool isSnow;
  const _RainAnimation({Key? key, this.isSnow = false}) : super(key: key);

  @override
  State<_RainAnimation> createState() => _RainAnimationState();
}

class _RainAnimationState extends State<_RainAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _random = Random();
  late List<_Drop> _drops;

  @override
  void initState() {
    super.initState();
    _drops = List.generate(100, (index) => _Drop(_random));
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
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
        for (var drop in _drops) {
          drop.update(widget.isSnow);
        }
        return CustomPaint(
          painter: _RainPainter(_drops, widget.isSnow),
          size: Size.infinite,
        );
      },
    );
  }
}

class _Drop {
  double x;
  double y;
  double speed;
  double length;

  _Drop(Random random)
      : x = random.nextDouble(),
        y = random.nextDouble(),
        speed = 0.02 + random.nextDouble() * 0.03,
        length = 0.02 + random.nextDouble() * 0.05;

  void update(bool isSnow) {
    y += isSnow ? speed * 0.5 : speed;
    if (y > 1.0) {
      y = -0.1;
      x = Random().nextDouble();
    }
  }
}

class _RainPainter extends CustomPainter {
  final List<_Drop> drops;
  final bool isSnow;

  _RainPainter(this.drops, this.isSnow);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(isSnow ? 0.8 : 0.3)
      ..strokeWidth = isSnow ? 3.0 : 2.0
      ..strokeCap = StrokeCap.round;

    for (var drop in drops) {
      final x = drop.x * size.width;
      final y = drop.y * size.height;
      
      if (isSnow) {
        canvas.drawCircle(Offset(x, y), 2.0, paint);
      } else {
        canvas.drawLine(
          Offset(x, y),
          Offset(x + (drop.speed * 10), y + (drop.length * size.height)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
