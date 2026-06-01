import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:ui';
import '../../providers/weather_provider.dart';
import '../../models/city_model.dart';

class CitySearchDelegate extends SearchDelegate<CityModel?> {
  final List<Color> gradientColors;
  String _lastQuery = '';

  CitySearchDelegate({required this.gradientColors});

  @override
  ThemeData appBarTheme(BuildContext context) {
    return ThemeData(
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: AppBarTheme(
        backgroundColor: gradientColors.first,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white, shadows: [Shadow(color: Colors.black38, blurRadius: 4)]),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(color: Colors.white54),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(color: Colors.white, fontSize: 18, shadows: [Shadow(color: Colors.black38, blurRadius: 4)]),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: Colors.white,
      ),
    );
  }

  Widget _buildBackground(Widget child) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradientColors,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                color: Colors.white.withOpacity(0.0),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
            _lastQuery = '';
            context.read<WeatherProvider>().clearSearch();
            showSuggestions(context);
          },
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildResultsList(context);
  }

  Widget _buildResultsList(BuildContext context) {
    final provider = context.watch<WeatherProvider>();

    return _buildBackground(
      Builder(
        builder: (context) {
          if (provider.isSearching) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          final results = provider.searchResults;
          if (results.isEmpty && query.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.location_off, size: 64, color: Colors.white54, shadows: [Shadow(color: Colors.black38, blurRadius: 4)]),
                  SizedBox(height: 16),
                  Text("No results found.", style: TextStyle(color: Colors.white, fontSize: 18, shadows: [Shadow(color: Colors.black38, blurRadius: 4)])),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: results.length,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            itemBuilder: (context, index) {
              final city = results[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white24, width: 0.5),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  leading: Hero(
                    tag: 'city_icon_${city.name}',
                    child: const Icon(Icons.location_city, color: Colors.white, shadows: [Shadow(color: Colors.black38, blurRadius: 4)]),
                  ),
                  title: Hero(
                    tag: 'city_name_${city.name}',
                    child: Material(
                      color: Colors.transparent,
                      child: Text(city.name, style: const TextStyle(color: Colors.white, fontSize: 18, shadows: [Shadow(color: Colors.black38, blurRadius: 4)])),
                    ),
                  ),
                  subtitle: Text(city.country, style: const TextStyle(color: Colors.white70, shadows: [Shadow(color: Colors.black38, blurRadius: 4)])),
                  onTap: () {
                    close(context, city);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isNotEmpty && query != _lastQuery) {
      _lastQuery = query;
      context.read<WeatherProvider>().searchCities(query);
    }

    if (query.isEmpty) {
      return _buildBackground(
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.search, size: 64, color: Colors.white38, shadows: [Shadow(color: Colors.black38, blurRadius: 4)]),
              SizedBox(height: 16),
              Text("Type a city name", style: TextStyle(color: Colors.white54, fontSize: 18, shadows: [Shadow(color: Colors.black38, blurRadius: 4)])),
            ],
          ),
        ),
      );
    }

    return _buildResultsList(context);
  }
}
