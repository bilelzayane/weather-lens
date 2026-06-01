import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/weather_model.dart';
import '../common/glassmorphism_card.dart';
import 'premium_weather_icon.dart';

class HourlyForecastWidget extends StatelessWidget {
  final HourlyForecast forecast;
  final int startIndex;

  const HourlyForecastWidget({
    Key? key,
    required this.forecast,
    required this.startIndex,
  }) : super(key: key);



  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: GlassmorphismCard(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Today',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 24,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                separatorBuilder: (context, index) => const SizedBox(width: 24),
                itemBuilder: (context, index) {
                  final actualIndex = startIndex + index;
                  if (actualIndex >= forecast.time.length) {
                    return const SizedBox.shrink();
                  }

                  final timeStr = forecast.time[actualIndex];
                  final time = DateTime.parse(timeStr);
                  final temp = forecast.temperature[actualIndex];
                  final code = forecast.weatherCode[actualIndex];
                  
                  final isNow = index == 0;
                  final hour = time.hour;
                  final isNight = hour >= 19 || hour < 6;

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isNow ? 'Now' : DateFormat('HH:mm').format(time),
                        style: TextStyle(
                          color: isNow ? Colors.white : Colors.white70,
                          fontWeight: isNow ? FontWeight.bold : FontWeight.normal,
                          shadows: isNow ? [const Shadow(color: Colors.white54, blurRadius: 8)] : null,
                        ),
                      ),
                      PremiumWeatherIcon(
                        code: code,
                        isNight: isNight,
                        size: isNow ? 28 : 24,
                      ),
                      Text(
                        '${temp.round()}°',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: isNow ? FontWeight.bold : FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
