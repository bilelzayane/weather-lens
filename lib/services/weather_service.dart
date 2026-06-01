import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../models/city_model.dart';

class WeatherService {
  Future<WeatherModel> fetchWeather(double lat, double lon) async {
    final url = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m,uv_index,surface_pressure&hourly=temperature_2m,weather_code&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,precipitation_probability_max,windspeed_10m_max,uv_index_max&timezone=auto');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return WeatherModel.fromJson(json);
    } else {
      throw Exception('Failed to load weather data');
    }
  }

  Future<String> getCityName(double lat, double lon) async {
    if (lat == 35.8256 && lon == 10.6084) {
      return 'Sousse';
    }
    try {
      final url = Uri.parse(
          'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lon&zoom=10');
      final response = await http.get(url, headers: {
        'User-Agent': 'FlutterWeatherApp/1.0',
      });
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final address = json['address'];
        if (address != null) {
          return address['city'] ??
              address['town'] ??
              address['village'] ??
              address['county'] ??
              'Current Location';
        }
      }
    } catch (e) {
      // Fallback
    }
    return 'Current Location';
  }

  Future<List<CityModel>> searchCities(String query) async {
    if (query.isEmpty) return [];

    try {
      final url = Uri.parse(
          'https://geocoding-api.open-meteo.com/v1/search?name=$query&count=10');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['results'] != null) {
          final List results = json['results'];
          return results.map((city) => CityModel.fromJson(city)).toList();
        }
      }
    } catch (e) {
      // Return empty on error
    }
    return [];
  }
}
