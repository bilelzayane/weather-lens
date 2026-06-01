import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import '../../models/weather_model.dart';
import '../common/glassmorphism_card.dart';
import 'premium_weather_icon.dart';
import 'sun_path_card.dart';

class WeatherFullDetailDrawer extends StatelessWidget {
  final DailyForecast daily;
  final int index;
  final String description;
  final String cityName;
  final bool isFavorite;
  final HourlyForecast? hourly;

  const WeatherFullDetailDrawer({
    Key? key,
    required this.daily,
    required this.index,
    required this.description,
    required this.cityName,
    this.isFavorite = false,
    this.hourly,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dateStr = daily.time.length > index ? daily.time[index] : null;
    final parsedDate = dateStr != null ? DateTime.tryParse(dateStr) : null;
    final displayDate = parsedDate != null ? DateFormat('EEEE, MMMM d').format(parsedDate) : 'Unknown Date';

    final maxTemp = (daily.maxTemp.length > index ? daily.maxTemp[index] : 0).round();
    final minTemp = (daily.minTemp.length > index ? daily.minTemp[index] : 0).round();
    final code = daily.weatherCode.length > index ? daily.weatherCode[index] : 0;
    final isNight = false; // Daily summary is usually represented by day icon

    final uvIndex = (daily.uvIndex != null && daily.uvIndex!.length > index) ? daily.uvIndex![index].toStringAsFixed(1) : '--';
    final windSpeed = (daily.windSpeed != null && daily.windSpeed!.length > index) ? daily.windSpeed![index].toStringAsFixed(1) : '--';
    final pop = (daily.precipitationProbability != null && daily.precipitationProbability!.length > index) ? daily.precipitationProbability![index].toString() : '--';

    return Container(
      width: MediaQuery.of(context).size.width,
      height: double.infinity,
      color: Colors.transparent,
      child: Stack(
        children: [
          // Frosted background syncs with whatever is behind it (the main screen gradient)
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30.0, sigmaY: 30.0),
              child: Container(
                color: Colors.black.withOpacity(0.2),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                // Top Navigation (Back & Close)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    children: [
                      // 1. HEADER: Large City Name, Full Date, Temps
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                cityName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (isFavorite) ...[
                                const SizedBox(width: 12),
                                const Icon(Icons.favorite, color: Colors.redAccent, size: 24),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            displayDate,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 24),
                          PremiumWeatherIcon(
                            code: code,
                            isNight: isNight,
                            size: 100,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            description,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.arrow_upward, color: Colors.white70, size: 24),
                              Text(
                                '$maxTemp°',
                                style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 32),
                              const Icon(Icons.arrow_downward, color: Colors.white70, size: 24),
                              Text(
                                '$minTemp°',
                                style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      
                      // 2. HOURLY SCROLL
                      if (dateStr != null) ...[
                        _buildHourlyScroll(dateStr),
                        const SizedBox(height: 24),
                      ],
                      
                      // 3. DETAILS GRID
                      Row(
                        children: [
                          Expanded(child: _buildSmallDetailCard(const FaIcon(FontAwesomeIcons.sun, color: Colors.white70, size: 16), 'UV Index', uvIndex)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildSmallDetailCard(const FaIcon(FontAwesomeIcons.wind, color: Colors.white70, size: 16), 'Wind', '$windSpeed km/h')),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildSmallDetailCard(const FaIcon(FontAwesomeIcons.cloudRain, color: Colors.white70, size: 16), 'Rain Chance', '$pop%')),
                          const SizedBox(width: 16),
                          Expanded(child: _buildSmallDetailCard(const FaIcon(FontAwesomeIcons.droplet, color: Colors.white70, size: 16), 'Humidity', '--')), // Placeholder if daily humidity is missing
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Sun Path
                      SunPathCard(daily: daily, index: index),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallDetailCard(Widget iconWidget, String title, String value) {
    return GlassmorphismCard(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              iconWidget,
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHourlyScroll(String dateStr) {
    if (hourly == null) return const SizedBox.shrink();

    int startIndex = hourly!.time.indexWhere((t) => t.startsWith(dateStr));
    if (startIndex == -1) return const SizedBox.shrink();

    int endIndex = startIndex + 24;
    if (endIndex > hourly!.time.length) {
      endIndex = hourly!.time.length;
    }

    int itemCount = endIndex - startIndex;
    if (itemCount <= 0) return const SizedBox.shrink();

    return GlassmorphismCard(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Hourly Forecast',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 90,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: itemCount,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              separatorBuilder: (context, idx) => const SizedBox(width: 20),
              itemBuilder: (context, idx) {
                final actualIndex = startIndex + idx;
                final timeStr = hourly!.time[actualIndex];
                final time = DateTime.parse(timeStr);
                final temp = hourly!.temperature[actualIndex];
                final code = hourly!.weatherCode[actualIndex];

                final hour = time.hour;
                final isNight = hour >= 19 || hour < 6;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat('HH:mm').format(time),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    PremiumWeatherIcon(
                      code: code,
                      isNight: isNight,
                      size: 22,
                    ),
                    Text(
                      '${temp.round()}°',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
