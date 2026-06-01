import 'package:flutter/material.dart';
import 'premium_weather_icon.dart';

class CurrentWeatherHeader extends StatelessWidget {
  final String cityName;
  final int temperature;
  final int weatherCode;
  final bool isDay;
  final String weatherDescription;
  final VoidCallback? onCityNameTap;
  final int titleTapCount;

  const CurrentWeatherHeader({
    Key? key,
    required this.cityName,
    required this.temperature,
    required this.weatherCode,
    required this.isDay,
    required this.weatherDescription,
    this.onCityNameTap,
    this.titleTapCount = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 120),
        GestureDetector(
          onTap: onCityNameTap,
          child: Text(
            cityName,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              shadows: [Shadow(blurRadius: 12.0, color: Colors.black38)],
            ),
          ),
        ),
        const SizedBox(height: 10),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFB0BEC5)],
          ).createShader(bounds),
          child: Text(
            '$temperature°',
            style: const TextStyle(
              fontSize: 100,
              fontWeight: FontWeight.w200,
              color: Colors.white,
              height: 1.1,
              shadows: [Shadow(blurRadius: 12.0, color: Colors.black38)],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PremiumWeatherIcon(
              code: weatherCode,
              isNight: !isDay,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              weatherDescription,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w400,
                letterSpacing: 1.5,
                color: Colors.white,
                shadows: [Shadow(blurRadius: 12.0, color: Colors.black38)],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
