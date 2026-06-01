import 'package:flutter/material.dart';
import 'custom_sun_widget.dart';

class PremiumWeatherIcon extends StatelessWidget {
  final int code;
  final bool isNight;
  final double size;

  const PremiumWeatherIcon({
    Key? key,
    required this.code,
    required this.isNight,
    this.size = 24.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (code <= 3) {
      // Clear
      if (isNight) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.nightlight_round,
                color: const Color(0xFFFFF176), // Soft Yellow
                size: size * 0.9,
                shadows: [
                  Shadow(color: Colors.yellow.withOpacity(0.5), blurRadius: 10),
                ],
              ),
            ],
          ),
        );
      } else {
        return CustomSunWidget(size: size);
      }
    } else if (code <= 48) {
      // Cloudy
      if (isNight) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: size * 0.05,
                right: size * 0.05,
                child: Icon(
                  Icons.nightlight_round,
                  color: const Color(0xFFFFF176),
                  size: size * 0.65,
                  shadows: [Shadow(color: Colors.yellow.withOpacity(0.5), blurRadius: 8)],
                ),
              ),
              Positioned(
                bottom: size * 0.05,
                left: size * 0.05,
                child: Icon(
                  Icons.cloud,
                  color: Colors.white.withOpacity(0.85),
                  size: size * 0.8,
                  shadows: const [Shadow(color: Colors.black26, blurRadius: 6)],
                ),
              ),
            ],
          ),
        );
      } else {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 0,
                right: 0,
                child: CustomSunWidget(size: size * 0.75),
              ),
              Positioned(
                bottom: size * 0.05,
                left: size * 0.05,
                child: Icon(
                  Icons.cloud,
                  color: Colors.white.withOpacity(0.85),
                  size: size * 0.85,
                  shadows: const [Shadow(color: Colors.black26, blurRadius: 6)],
                ),
              ),
            ],
          ),
        );
      }
    } else {
      // Rain, Snow, Thunderstorm
      IconData fgIcon;
      List<Color> gradientColors;
      Color glowColor;

      if (code <= 67) {
        // Rain
        fgIcon = Icons.water_drop;
        gradientColors = [const Color(0xFF4FC3F7), const Color(0xFF0288D1)];
        glowColor = const Color(0x664FC3F7);
      } else if (code <= 77) {
        // Snow
        fgIcon = Icons.ac_unit;
        gradientColors = [const Color(0xFFE1F5FE), const Color(0xFF81D4FA)];
        glowColor = const Color(0x6681D4FA);
      } else if (code <= 82) {
        // Heavy Rain
        fgIcon = Icons.water_drop;
        gradientColors = [const Color(0xFF29B6F6), const Color(0xFF01579B)];
        glowColor = const Color(0x8829B6F6);
      } else {
        // Thunderstorm
        fgIcon = Icons.bolt;
        gradientColors = [const Color(0xFFB39DDB), const Color(0xFF5E35B1)];
        glowColor = const Color(0x88B39DDB);
      }

      return SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Solid Cloud Background
            Icon(
              Icons.cloud,
              size: size * 0.9,
              color: Colors.white.withOpacity(0.85),
              shadows: const [Shadow(color: Colors.black26, blurRadius: 6)],
            ),
            // Foreground element (Rain, Snow, Bolt) positioned slightly lower
            Positioned(
              bottom: size * 0.1,
              child: ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: gradientColors,
                ).createShader(bounds),
                child: Icon(
                  fgIcon,
                  size: size * 0.45,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: glowColor,
                      blurRadius: size * 0.2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
  }
}
