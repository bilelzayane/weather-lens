import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../providers/weather_provider.dart';
import '../../models/city_model.dart';
import '../search/city_search_delegate.dart';

class TopActionBar extends StatelessWidget {
  final int weatherCode;
  final bool isDay;
  final List<Color> Function(int, bool) getGradientColors;

  const TopActionBar({
    Key? key,
    required this.weatherCode,
    required this.isDay,
    required this.getGradientColors,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final weatherProvider = context.watch<WeatherProvider>();
    final currentCity = weatherProvider.currentCity;
    final isFavorite = currentCity != null && weatherProvider.isFavorite(currentCity);

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.5),
                  Colors.black.withValues(alpha: 0.0),
                ],
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Builder(
                          builder: (context) => IconButton(
                            icon: const Icon(Icons.menu, color: Colors.white, size: 28),
                            onPressed: () => Scaffold.of(context).openDrawer(),
                          ),
                        ),
                        Row(
                          children: [
                            if (currentCity != null)
                              IconButton(
                                icon: TweenAnimationBuilder<double>(
                                  key: ValueKey('${currentCity.name}_$isFavorite'),
                                  duration: const Duration(milliseconds: 300),
                                  tween: Tween<double>(begin: 0.5, end: 1.0),
                                  curve: Curves.elasticOut,
                                  builder: (context, scale, child) {
                                    return Transform.scale(
                                      scale: scale,
                                      child: child,
                                    );
                                  },
                                  child: FaIcon(
                                    isFavorite ? FontAwesomeIcons.solidHeart : FontAwesomeIcons.heart,
                                    color: isFavorite ? Colors.redAccent : Colors.white,
                                    size: 24,
                                  ),
                                ),
                                onPressed: () => weatherProvider.toggleFavorite(currentCity),
                              ),
                            IconButton(
                              icon: const Icon(Icons.search, color: Colors.white, size: 28),
                              onPressed: () async {
                                final currentGradient = getGradientColors(weatherCode, isDay);
                                final CityModel? selectedCity = await showSearch<CityModel?>(
                                  context: context,
                                  delegate: CitySearchDelegate(gradientColors: currentGradient),
                                );
                                if (selectedCity != null) {
                                  weatherProvider.fetchWeather(
                                    lat: selectedCity.latitude,
                                    lon: selectedCity.longitude,
                                    city: selectedCity,
                                  );
                                }
                              },
                            ),
                            IconButton(
                              icon: weatherProvider.isFetchingGPS
                                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Icon(Icons.my_location, color: Colors.white, size: 28),
                              onPressed: weatherProvider.isFetchingGPS
                                  ? null
                                  : () => weatherProvider.fetchWeather(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
