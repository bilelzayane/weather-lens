import 'package:flutter/material.dart';
import 'dart:async';
import '../models/weather_model.dart';
import '../models/city_model.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../services/local_storage_service.dart';

class WeatherProvider with ChangeNotifier {
  final _locationService = LocationService();
  final _weatherService = WeatherService();
  final _localStorageService = LocalStorageService();

  WeatherModel? _weatherData;
  String _cityName = 'Loading...';
  bool _isLoading = true;
  bool _isFetchingGPS = false;
  String? _errorMessage;

  List<CityModel> _favorites = [];
  Map<String, WeatherModel> _favoriteWeatherCache = {};
  List<CityModel> _searchResults = [];
  bool _isSearching = false;

  Timer? _debounce;
  CityModel? _currentCity;

  WeatherModel? get weatherData => _weatherData;
  String get cityName => _cityName;
  bool get isLoading => _isLoading;
  bool get isFetchingGPS => _isFetchingGPS;
  String? get errorMessage => _errorMessage;
  
  List<CityModel> get favorites => _favorites;
  Map<String, WeatherModel> get favoriteWeatherCache => _favoriteWeatherCache;
  List<CityModel> get searchResults => _searchResults;
  bool get isSearching => _isSearching;
  CityModel? get currentCity => _currentCity;

  WeatherProvider() {
    _initData();
  }

  Future<void> _initData() async {
    await _loadFavorites();
    final hasCache = await _loadLastViewed();
    // After loading cached data, fetch fresh data.
    if (!hasCache) {
      _isLoading = true;
      notifyListeners();
    }
    await fetchWeather(showLoading: !hasCache);
  }

  Future<void> _loadFavorites() async {
    _favorites = await _localStorageService.getFavorites();
    notifyListeners();
    _fetchFavoritePreviews();
  }

  Future<void> _fetchFavoritePreviews() async {
    for (var city in _favorites) {
      final key = '${city.latitude}_${city.longitude}';
      if (!_favoriteWeatherCache.containsKey(key)) {
        try {
          final weather = await _weatherService.fetchWeather(city.latitude, city.longitude);
          _favoriteWeatherCache[key] = weather;
          notifyListeners();
        } catch (e) {
          // Ignore
        }
      }
    }
  }

  Future<bool> _loadLastViewed() async {
    final cached = await _localStorageService.getLastViewed();
    if (cached != null) {
      _currentCity = cached['city'];
      _cityName = _currentCity!.name;
      _weatherData = cached['weather'];
      _isLoading = false;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> fetchWeather({double? lat, double? lon, CityModel? city, bool showLoading = true}) async {
    if (showLoading) {
      _isLoading = true;
      notifyListeners();
    }
    
    _errorMessage = null;

    try {
      double fetchLat;
      double fetchLon;

      if (lat != null && lon != null) {
        fetchLat = lat;
        fetchLon = lon;
        if (city != null) {
          _cityName = city.name;
          _currentCity = city;
        } else {
          _cityName = await _weatherService.getCityName(lat, lon);
          _currentCity = CityModel(name: _cityName, latitude: lat, longitude: lon, country: '');
        }
      } else {
        // Current Location (GPS) fallback
        _isFetchingGPS = true;
        notifyListeners();
        
        try {
          final position = await _locationService.getCurrentPosition();
          fetchLat = position.latitude;
          fetchLon = position.longitude;
          _cityName = await _weatherService.getCityName(fetchLat, fetchLon);
          _currentCity = CityModel(name: _cityName, latitude: fetchLat, longitude: fetchLon, country: '');
        } catch (e) {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
          notifyListeners();
          return; // Abort fetching weather since GPS failed
        } finally {
          _isFetchingGPS = false;
          notifyListeners();
        }
      }

      _weatherData = await _weatherService.fetchWeather(fetchLat, fetchLon);
      
      // Save cache
      if (_currentCity != null && _weatherData != null) {
        await _localStorageService.saveLastViewed(_currentCity!, _weatherData!);
      }
      
      notifyListeners(); // Force a UI rebuild instantly upon success
    } catch (e) {
      _errorMessage = 'Failed to fetch weather. Please check your connection.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchCities(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      _isSearching = true;
      notifyListeners();

      if (query.isEmpty) {
        _searchResults = [];
      } else {
        _searchResults = await _weatherService.searchCities(query);
      }
      
      _isSearching = false;
      notifyListeners();
    });
  }

  bool _isSameLocation(CityModel a, CityModel b) {
    return (a.latitude - b.latitude).abs() < 0.05 && (a.longitude - b.longitude).abs() < 0.05;
  }

  void toggleFavorite(CityModel city) {
    final index = _favorites.indexWhere((c) => _isSameLocation(c, city));
    if (index >= 0) {
      _favorites.removeAt(index);
    } else {
      _favorites.add(city);
      _fetchFavoritePreviews();
    }
    _localStorageService.saveFavorites(_favorites);
    notifyListeners();
  }

  Future<void> removeFavorite(CityModel city) async {
    final index = _favorites.indexWhere((c) => _isSameLocation(c, city));
    if (index >= 0) {
      _favorites.removeAt(index);
      await _localStorageService.saveFavorites(_favorites);
      notifyListeners();
    }
  }

  bool isFavorite(CityModel city) {
    return _favorites.any((c) => _isSameLocation(c, city));
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }
  
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  bool isCurrentlyDaylight() {
    if (_weatherData == null || (_weatherData!.daily.sunrise?.isEmpty ?? true) || (_weatherData!.daily.sunset?.isEmpty ?? true)) {
      final hour = DateTime.now().hour;
      return hour > 6 && hour < 18; // Fallback
    }
    try {
      final now = DateTime.now();
      final sunrise = DateTime.parse(_weatherData!.daily.sunrise![0]);
      final sunset = DateTime.parse(_weatherData!.daily.sunset![0]);
      return now.isAfter(sunrise) && now.isBefore(sunset);
    } catch (e) {
      final hour = DateTime.now().hour;
      return hour > 6 && hour < 18; // Fallback
    }
  }
}
