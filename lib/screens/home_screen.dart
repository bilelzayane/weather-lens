import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../providers/weather_provider.dart';
import '../widgets/weather/today_details_widget.dart';
import '../widgets/weather/hourly_forecast.dart';
import '../widgets/weather/daily_forecast.dart';
import '../widgets/weather/sun_path_card.dart';
import '../widgets/search/city_search_delegate.dart';
import '../models/city_model.dart';
import '../widgets/weather/custom_weather_background.dart';
import '../widgets/weather/current_weather_header.dart';
import '../widgets/layout/locations_drawer.dart';
import '../widgets/layout/top_action_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool? _forceIsDay;
  int? _forceWeatherCode;
  int _titleTapCount = 0;
  DateTime? _lastTapTime;
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _scrollOffsetNotifier = ValueNotifier(0.0);
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      _scrollOffsetNotifier.value = _scrollController.offset;
    });
    // Use addPostFrameCallback to safely add a listener that might trigger snackbars
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<WeatherProvider>();
      provider.addListener(() {
        if (provider.errorMessage != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(provider.errorMessage!),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
              action: SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: () => provider.fetchWeather(),
              ),
            ),
          );
          provider.clearError(); // Prevent infinite loop of snackbars
        }
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _scrollOffsetNotifier.dispose();
    super.dispose();
  }

  String _getWeatherDescription(int code) {
    if (code <= 3) return 'Clear';
    if (code <= 48) return 'Cloudy';
    if (code <= 67) return 'Rain';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Rain Showers';
    if (code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }



  List<Color> _getGradientColors(int weatherCode, bool isDay) {
    if (!isDay) {
      return const [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)];
    }
    if (weatherCode <= 3) {
      return const [Color(0xFF4FACFE), Color(0xFF00F2FE)];
    } else if (weatherCode >= 45 && weatherCode <= 48) {
      return const [Color(0xFF757F9A), Color(0xFFD7DDE8)];
    } else if (weatherCode >= 50 && weatherCode <= 67 || weatherCode >= 80 && weatherCode <= 82 || weatherCode >= 95) {
      return const [Color(0xFF232526), Color(0xFF414345)];
    } else if (weatherCode >= 71 && weatherCode <= 77 || weatherCode >= 85 && weatherCode <= 86) {
      return const [Color(0xFFE0EAFC), Color(0xFFD8E4FA), Color(0xFFCFDEF3)];
    }
    return const [Color(0xFF4FACFE), Color(0xFF00F2FE)];
  }

  void _onTitleTap() {
    if (kReleaseMode) return;
    final now = DateTime.now();
    if (_lastTapTime == null || now.difference(_lastTapTime!) > const Duration(seconds: 2)) {
      _titleTapCount = 1;
    } else {
      _titleTapCount++;
    }
    _lastTapTime = now;
    if (_titleTapCount >= 5) {
      _titleTapCount = 0;
      _showDebugPanel();
    }
  }

  void _showDebugPanel() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E).withValues(alpha: 0.9),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Animation Debug Panel", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12.0,
              runSpacing: 12.0,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: (_forceIsDay == true) ? Colors.orangeAccent : Colors.white24),
                  onPressed: () => setState(() => _forceIsDay = true),
                  child: const Text("Forced Day", style: TextStyle(color: Colors.white)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: (_forceIsDay == false) ? Colors.blueAccent : Colors.white24),
                  onPressed: () => setState(() => _forceIsDay = false),
                  child: const Text("Forced Night", style: TextStyle(color: Colors.white)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: (_forceWeatherCode == 0) ? Colors.green : Colors.white24),
                  onPressed: () => setState(() => _forceWeatherCode = 0),
                  child: const Text("Clear", style: TextStyle(color: Colors.white)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: (_forceWeatherCode == 45) ? Colors.green : Colors.white24),
                  onPressed: () => setState(() => _forceWeatherCode = 45),
                  child: const Text("Cloudy", style: TextStyle(color: Colors.white)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: (_forceWeatherCode == 65) ? Colors.green : Colors.white24),
                  onPressed: () => setState(() => _forceWeatherCode = 65),
                  child: const Text("Rain", style: TextStyle(color: Colors.white)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                  onPressed: () => setState(() { _forceIsDay = null; _forceWeatherCode = null; }),
                  child: const Text("Reset to Real Data", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherProvider>(
      builder: (context, weatherProvider, child) {
        final weather = weatherProvider.weatherData;
        final currentCode = _forceWeatherCode ?? weather?.current.weatherCode ?? 0;
        final isDay = _forceIsDay ?? weatherProvider.isCurrentlyDaylight();
        final currentCity = weatherProvider.currentCity;
        final isFavorite = currentCity != null && weatherProvider.isFavorite(currentCity);

        return Focus(
          autofocus: true,
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent) {
              if (event.logicalKey == LogicalKeyboardKey.keyR) {
                weatherProvider.fetchWeather(
                  lat: currentCity?.latitude,
                  lon: currentCity?.longitude,
                  city: currentCity,
                );
                return KeyEventResult.handled;
              } else if (event.logicalKey == LogicalKeyboardKey.keyF) {
                if (currentCity != null) {
                  weatherProvider.toggleFavorite(currentCity);
                }
                return KeyEventResult.handled;
              } else if (event.logicalKey == LogicalKeyboardKey.keyS) {
                final currentGradient = _getGradientColors(currentCode, isDay);
                showSearch<CityModel?>(
                  context: context,
                  delegate: CitySearchDelegate(gradientColors: currentGradient),
                ).then((selectedCity) {
                  if (selectedCity != null) {
                    weatherProvider.fetchWeather(
                      lat: selectedCity.latitude,
                      lon: selectedCity.longitude,
                      city: selectedCity,
                    );
                  }
                });
                return KeyEventResult.handled;
              }
            }
            return KeyEventResult.ignored;
          },
          child: Scaffold(
            key: _scaffoldKey,
            extendBodyBehindAppBar: true,
          drawer: const LocationsDrawer(),
          body: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeIn,
            builder: (context, opacity, child) {
              return Opacity(
                opacity: opacity,
                child: Stack(
                  children: [
              // 1. Background
              Positioned.fill(
                child: CustomWeatherBackground(
                  weatherCode: currentCode,
                  isDay: isDay,
                  scrollOffsetNotifier: _scrollOffsetNotifier,
                ),
              ),

              // Wrapper for Desktop responsive scaling
              Align(
                alignment: Alignment.center,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: SizedBox.expand(
                    child: weatherProvider.isLoading && weather == null
                            ? const Center(child: CircularProgressIndicator(color: Color(0xFF00F2FE)))
                    : weather == null
                        ? const SizedBox.shrink()
                        : RefreshIndicator(
                                    onRefresh: () async {
                                      if (currentCity != null) {
                                        await weatherProvider.fetchWeather(
                                          lat: currentCity.latitude,
                                          lon: currentCity.longitude,
                                          city: currentCity,
                                        );
                                      } else {
                                        await weatherProvider.fetchWeather();
                                      }
                                    },
                                    child: Theme(
                                      data: Theme.of(context).copyWith(
                                        scrollbarTheme: ScrollbarThemeData(
                                          thumbVisibility: WidgetStateProperty.all(true),
                                          thickness: WidgetStateProperty.all(4),
                                          radius: const Radius.circular(10),
                                          thumbColor: WidgetStateProperty.all(Colors.white38),
                                        ),
                                      ),
                                      child: Scrollbar(
                                        controller: _scrollController,
                                        child: CustomScrollView(
                                        controller: _scrollController,
                                        physics: const AlwaysScrollableScrollPhysics(),
                                        slivers: [
                                        // Dynamic Header
                                        SliverToBoxAdapter(
                                          child: CurrentWeatherHeader(
                                            cityName: weatherProvider.cityName,
                                            temperature: weather.current.temperature.round(),
                                            weatherCode: currentCode,
                                            isDay: isDay,
                                            weatherDescription: '${_getWeatherDescription(currentCode)}  H:${weather.daily.maxTemp[0].round()}°  L:${weather.daily.minTemp[0].round()}°',
                                            onCityNameTap: _onTitleTap,
                                          ),
                                        ),
                                        
                                        // Rest of the content
                                        SliverToBoxAdapter(
                                          child: Column(
                                            children: [
                                              const SizedBox(height: 20),
                                              // Details Row
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                                child: TodayDetailsWidget(
                                                  current: weather.current,
                                                ),
                                              ),
                                              const SizedBox(height: 20),

                                              // Hourly Forecast
                                              HourlyForecastWidget(
                                                forecast: weather.hourly,
                                                startIndex: _getStartIndex(weather.hourly.time),
                                              ),
                                              const SizedBox(height: 20),

                                              // Daily Forecast
                                              DailyForecastWidget(
                                                forecast: weather.daily,
                                                hourlyForecast: weather.hourly,
                                                currentTemp: weather.current.temperature,
                                              ),
                                              const SizedBox(height: 20),
                                              
                                              // Sun Path Card
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                                child: SunPathCard(
                                                  daily: weather.daily,
                                                ),
                                              ),
                                              const SizedBox(height: 100),
                                            ],
                                          ),
                                        ),
                                      ], // closes slivers
                                    ), // closes CustomScrollView
                                  ), // closes Scrollbar
                                ), // closes Theme
                              ), // closes RefreshIndicator
                  ), // Closes SizedBox.expand
                ), // Closes ConstrainedBox
              ), // Closes Align

              // 3. Top Action Bar
              TopActionBar(
                weatherCode: currentCode,
                isDay: isDay,
                getGradientColors: _getGradientColors,
              ),
            ],
          ),
        );
      },
    ),
  ),
);
  },
);
  }

  int _getStartIndex(List<String> times) {
    final now = DateTime.now();
    for (int i = 0; i < times.length; i++) {
      final time = DateTime.parse(times[i]);
      if (time.isAfter(now) || (time.hour == now.hour && time.day == now.day)) {
        return i;
      }
    }
    return 0;
  }
}
