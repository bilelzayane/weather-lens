import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/city_model.dart';
import '../models/weather_model.dart';

class LocalStorageService {
  static const String _favoritesKey = 'favorite_cities';
  static const String _lastCityKey = 'last_viewed_city';
  static const String _lastWeatherKey = 'last_weather_data';

  Future<void> saveFavorites(List<CityModel> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(
      favorites.map((city) => city.toJson()).toList(),
    );
    await prefs.setString(_favoritesKey, encodedData);
  }

  Future<List<CityModel>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final String? favoritesString = prefs.getString(_favoritesKey);

    if (favoritesString != null) {
      final List decodedData = jsonDecode(favoritesString);
      return decodedData.map((item) => CityModel.fromJson(item)).toList();
    }
    return [];
  }

  Future<void> saveLastViewed(CityModel city, WeatherModel weather) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastCityKey, jsonEncode(city.toJson()));
    await prefs.setString(_lastWeatherKey, jsonEncode(weather.toJson()));
  }

  Future<Map<String, dynamic>?> getLastViewed() async {
    final prefs = await SharedPreferences.getInstance();
    final cityString = prefs.getString(_lastCityKey);
    final weatherString = prefs.getString(_lastWeatherKey);

    if (cityString != null && weatherString != null) {
      try {
        final city = CityModel.fromJson(jsonDecode(cityString));
        final weather = WeatherModel.fromJson(jsonDecode(weatherString));
        return {
          'city': city,
          'weather': weather,
        };
      } catch (e) {
        return null;
      }
    }
    return null;
  }
}
