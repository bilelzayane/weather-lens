import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/weather_model.dart';
import '../common/glassmorphism_card.dart';
import 'temperature_bar.dart';
import 'premium_weather_icon.dart';
import 'package:provider/provider.dart';
import '../../providers/weather_provider.dart';
import 'weather_detail_drawer.dart';

class DailyForecastWidget extends StatelessWidget {
  final DailyForecast forecast;
  final HourlyForecast hourlyForecast;
  final double? currentTemp;

  const DailyForecastWidget({
    Key? key,
    required this.forecast,
    required this.hourlyForecast,
    this.currentTemp,
  }) : super(key: key);

  String _getWeatherDescription(int code) {
    if (code <= 3) return 'Clear';
    if (code <= 48) return 'Cloudy';
    if (code <= 67) return 'Rain';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Heavy Rain';
    return 'Thunderstorm';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GlassmorphismCard(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '7-Day Forecast',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...List.generate(forecast.time.length, (index) {
              final weekMax = forecast.maxTemp.reduce((a, b) => a > b ? a : b);
              final weekMin = forecast.minTemp.reduce((a, b) => a < b ? a : b);
              
              final timeStr = forecast.time[index];
              final time = DateTime.parse(timeStr);
              final maxTemp = forecast.maxTemp[index];
              final minTemp = forecast.minTemp[index];
              final code = forecast.weatherCode[index];

              final isToday = index == 0;
              final isNight = isToday && (DateTime.now().hour >= 19 || DateTime.now().hour < 6);
              
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                onTap: () {
                  final weatherProvider = Provider.of<WeatherProvider>(context, listen: false);
                  final isFavorite = weatherProvider.favorites.any((city) => city.name == weatherProvider.cityName);

                  showGeneralDialog(
                    context: context,
                    barrierDismissible: true,
                    barrierLabel: 'Dismiss',
                    barrierColor: Colors.transparent, // Background blur handles the dimming
                    transitionDuration: const Duration(milliseconds: 300),
                    pageBuilder: (context, animation, secondaryAnimation) {
                      return Align(
                        alignment: Alignment.centerRight,
                        child: Material(
                          color: Colors.transparent,
                          child: WeatherFullDetailDrawer(
                            daily: forecast,
                            hourly: hourlyForecast,
                            index: index,
                            description: _getWeatherDescription(code),
                            cityName: weatherProvider.cityName,
                            isFavorite: isFavorite,
                          ),
                        ),
                      );
                    },
                    transitionBuilder: (context, animation, secondaryAnimation, child) {
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(1.0, 0.0),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        )),
                        child: child,
                      );
                    },
                  );
                },
                child: Container(
                  decoration: isToday
                      ? BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        )
                      : null,
                  margin: const EdgeInsets.symmetric(vertical: 4.0),
                  padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 100,
                        child: Text(
                          isToday ? 'Today' : DateFormat('EEEE').format(time),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 50,
                        child: Center(
                          child: PremiumWeatherIcon(
                            code: code,
                            isNight: isNight,
                            size: 20,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 35,
                        child: Text(
                          '${minTemp.round()}°',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TemperatureBar(
                          min: minTemp,
                          max: maxTemp,
                          weekMin: weekMin,
                          weekMax: weekMax,
                          currentTemp: isToday ? currentTemp : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 35,
                        child: Text(
                          '${maxTemp.round()}°',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          ],
        ),
      ),
    );
  }
}
