import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/weather_model.dart';
import 'premium_weather_icon.dart';
import '../common/glassmorphism_card.dart';

class WeatherDetailSheet extends StatelessWidget {
  final DailyForecast daily;
  final int index;
  final String description;

  const WeatherDetailSheet({
    super.key,
    required this.daily,
    required this.index,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final time = DateTime.parse(daily.time[index]);
    final maxTemp = daily.maxTemp[index];
    final minTemp = daily.minTemp[index];
    final code = daily.weatherCode[index];
    
    // Check if it's night for the overall theme (though daily usually shows day icon)
    final isNight = false; // Daily forecasts usually represent daytime conditions
    
    final sunrise = daily.sunrise?[index] != null ? DateFormat('HH:mm').format(DateTime.parse(daily.sunrise![index])) : '--:--';
    final sunset = daily.sunset?[index] != null ? DateFormat('HH:mm').format(DateTime.parse(daily.sunset![index])) : '--:--';
    final uvIndex = daily.uvIndex?[index].toStringAsFixed(1) ?? '--';
    final windSpeed = daily.windSpeed?[index].toStringAsFixed(1) ?? '--';
    final pop = daily.precipitationProbability?[index].toString() ?? '--';

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.only(top: 10, left: 24, right: 24, bottom: 40),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E).withOpacity(0.85),
            border: const Border(
              top: BorderSide(color: Colors.white24, width: 1),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white54,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              
              // Header
              Text(
                DateFormat('EEEE, MMMM d').format(time),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 15),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PremiumWeatherIcon(code: code, isNight: isNight, size: 60),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.arrow_upward, color: Colors.white70, size: 16),
                          Text('${maxTemp.round()}°', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 10),
                          const Icon(Icons.arrow_downward, color: Colors.white70, size: 16),
                          Text('${minTemp.round()}°', style: const TextStyle(color: Colors.white70, fontSize: 20)),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        description,
                        style: const TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 30),
              
              // Grid
              Row(
                children: [
                  Expanded(
                    child: _buildGridCard(Icons.wb_twilight, 'Sunrise', sunrise, 'Sunset', sunset),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildGridCard(Icons.wb_sunny, 'UV Index', uvIndex, 'Max', ''),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: _buildGridCard(Icons.air, 'Wind', '$windSpeed km/h', 'Max Speed', ''),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildGridCard(Icons.water_drop, 'Rain Chance', '$pop%', 'Probability', ''),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridCard(IconData icon, String title1, String val1, String title2, String val2) {
    return GlassmorphismCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white70, size: 20),
              const SizedBox(width: 8),
              Text(title1, style: const TextStyle(color: Colors.white70, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 8),
          Text(val1, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          if (title2.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title2, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                Text(val2, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ]
        ],
      ),
    );
  }
}
