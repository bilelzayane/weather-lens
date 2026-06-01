import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../common/glassmorphism_card.dart';

class WeatherDetailsRow extends StatelessWidget {
  final int humidity;
  final double windSpeed;
  final double uvIndex;

  const WeatherDetailsRow({
    Key? key,
    required this.humidity,
    required this.windSpeed,
    required this.uvIndex,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildDetailItem(FontAwesomeIcons.droplet, '$humidity%', 'Humidity'),
        _buildDetailItem(FontAwesomeIcons.wind, '${windSpeed.toStringAsFixed(1)} km/h', 'Wind'),
        _buildDetailItem(FontAwesomeIcons.sun, uvIndex.toStringAsFixed(1), 'UV Index'),
      ],
    );
  }

  Widget _buildDetailItem(dynamic icon, String value, String label) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: GlassmorphismCard(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
          child: Column(
            children: [
              FaIcon(icon, color: Colors.white, size: 24),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
