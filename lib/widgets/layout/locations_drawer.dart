import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:ui';
import '../../providers/weather_provider.dart';
import '../../models/city_model.dart';
import '../common/glassmorphism_card.dart';
import '../weather/premium_weather_icon.dart';

class LocationsDrawer extends StatelessWidget {
  const LocationsDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final weatherProvider = context.watch<WeatherProvider>();

    return Drawer(
      backgroundColor: Colors.transparent,
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: Container(
              color: Colors.black.withValues(alpha: 0.3),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Locations',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.near_me, color: Colors.white),
                  title: const Text('Current Location', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  onTap: () {
                    Navigator.pop(context);
                    weatherProvider.fetchWeather();
                  },
                ),
                const Divider(color: Colors.white24),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Text(
                    'Saved Favorites',
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: weatherProvider.favorites.length,
                    itemBuilder: (context, index) {
                      final city = weatherProvider.favorites[index];

                      return Dismissible(
                        key: Key('${city.latitude}_${city.longitude}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          color: Colors.redAccent,
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        confirmDismiss: (direction) async {
                          HapticFeedback.mediumImpact();
                          return await showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                backgroundColor: const Color(0xFF1A1A2E),
                                title: const Text("Confirm", style: TextStyle(color: Colors.white)),
                                content: const Text("Are you sure you wish to delete this item?", style: TextStyle(color: Colors.white70)),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(false),
                                    child: const Text("CANCEL", style: TextStyle(color: Colors.white54)),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(true),
                                    child: const Text("DELETE", style: TextStyle(color: Colors.redAccent)),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        onDismissed: (direction) {
                          weatherProvider.removeFavorite(city);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: GlassmorphismCard(
                            padding: const EdgeInsets.all(16.0),
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                weatherProvider.fetchWeather(
                                  lat: city.latitude,
                                  lon: city.longitude,
                                  city: city,
                                );
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(city.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis),
                                        Text(city.country, style: const TextStyle(color: Colors.white54, fontSize: 14), overflow: TextOverflow.ellipsis),
                                      ],
                                    ),
                                  ),
                                  if (weatherProvider.favoriteWeatherCache.containsKey('${city.latitude}_${city.longitude}'))
                                    Row(
                                      children: [
                                        PremiumWeatherIcon(
                                          code: weatherProvider.favoriteWeatherCache['${city.latitude}_${city.longitude}']!.current.weatherCode,
                                          isNight: !weatherProvider.favoriteWeatherCache['${city.latitude}_${city.longitude}']!.current.isDay,
                                          size: 30,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          '${weatherProvider.favoriteWeatherCache['${city.latitude}_${city.longitude}']!.current.temperature.round()}°',
                                          style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w200),
                                        ),
                                      ],
                                    )
                                  else
                                    const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
