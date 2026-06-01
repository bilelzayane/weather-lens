import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../models/weather_model.dart';
import '../common/glassmorphism_card.dart';

class TodayDetailsWidget extends StatelessWidget {
  final CurrentWeather current;

  const TodayDetailsWidget({
    Key? key,
    required this.current,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GlassmorphismCard(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              FaIcon(FontAwesomeIcons.circleInfo, color: Colors.white70, size: 14),
              SizedBox(width: 8),
              Text(
                'TODAY\'S DETAILS',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final double itemWidth = (constraints.maxWidth - 16) / 2; // 2 columns
              return Wrap(
                spacing: 16,
                runSpacing: 24,
                children: [
                  _buildDetailItem(FontAwesomeIcons.droplet, '${current.humidity}%', 'Humidity', itemWidth),
                  _buildDetailItem(FontAwesomeIcons.wind, '${current.windSpeed.toStringAsFixed(1)} km/h', 'Wind', itemWidth),
                  _buildDetailItem(FontAwesomeIcons.sun, current.uvIndex.toStringAsFixed(1), 'UV Index', itemWidth),
                  _buildDetailItem(FontAwesomeIcons.temperatureHalf, '${current.apparentTemperature.round()}°', 'Feels Like', itemWidth),
                  _buildDetailItem(FontAwesomeIcons.gaugeHigh, '${current.pressure.round()} hPa', 'Pressure', itemWidth),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(dynamic icon, String value, String label, double width) {
    return SizedBox(
      width: width,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            children: [
              FaIcon(icon, color: Colors.white70, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
