class WeatherModel {
  final CurrentWeather current;
  final HourlyForecast hourly;
  final DailyForecast daily;

  WeatherModel({
    required this.current,
    required this.hourly,
    required this.daily,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      current: CurrentWeather.fromJson(json['current']),
      hourly: HourlyForecast.fromJson(json['hourly']),
      daily: DailyForecast.fromJson(json['daily']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current': current.toJson(),
      'hourly': hourly.toJson(),
      'daily': daily.toJson(),
    };
  }
}

class CurrentWeather {
  final double temperature;
  final int weatherCode;
  final int humidity;
  final double windSpeed;
  final double uvIndex;
  final bool isDay;
  final double apparentTemperature;
  final double pressure;

  CurrentWeather({
    required this.temperature,
    required this.weatherCode,
    required this.humidity,
    required this.windSpeed,
    required this.uvIndex,
    required this.isDay,
    required this.apparentTemperature,
    required this.pressure,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      temperature: (json['temperature_2m'] as num).toDouble(),
      weatherCode: json['weather_code'] as int,
      humidity: json['relative_humidity_2m'] as int,
      windSpeed: (json['wind_speed_10m'] as num).toDouble(),
      uvIndex: (json['uv_index'] as num?)?.toDouble() ?? 0.0,
      isDay: json['is_day'] == 1 || json['is_day'] == true,
      apparentTemperature: (json['apparent_temperature'] as num?)?.toDouble() ?? 0.0,
      pressure: (json['surface_pressure'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temperature_2m': temperature,
      'weather_code': weatherCode,
      'relative_humidity_2m': humidity,
      'wind_speed_10m': windSpeed,
      'uv_index': uvIndex,
      'is_day': isDay ? 1 : 0,
      'apparent_temperature': apparentTemperature,
      'surface_pressure': pressure,
    };
  }
}

class HourlyForecast {
  final List<String> time;
  final List<double> temperature;
  final List<int> weatherCode;

  HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> json) {
    return HourlyForecast(
      time: List<String>.from(json['time']),
      temperature: List<double>.from(json['temperature_2m'].map((e) => (e as num).toDouble())),
      weatherCode: List<int>.from(json['weather_code']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'time': time,
      'temperature_2m': temperature,
      'weather_code': weatherCode,
    };
  }
}

class DailyForecast {
  final List<String> time;
  final List<double> maxTemp;
  final List<double> minTemp;
  final List<int> weatherCode;
  final List<String>? sunrise;
  final List<String>? sunset;
  final List<int>? precipitationProbability;
  final List<double>? windSpeed;
  final List<double>? uvIndex;

  DailyForecast({
    required this.time,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
    this.sunrise,
    this.sunset,
    this.precipitationProbability,
    this.windSpeed,
    this.uvIndex,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    return DailyForecast(
      time: List<String>.from(json['time']),
      maxTemp: List<double>.from(json['temperature_2m_max'].map((e) => (e as num).toDouble())),
      minTemp: List<double>.from(json['temperature_2m_min'].map((e) => (e as num).toDouble())),
      weatherCode: List<int>.from(json['weather_code']),
      sunrise: json['sunrise'] != null ? List<String>.from(json['sunrise']) : null,
      sunset: json['sunset'] != null ? List<String>.from(json['sunset']) : null,
      precipitationProbability: json['precipitation_probability_max'] != null 
          ? List<int>.from(json['precipitation_probability_max']) : null,
      windSpeed: json['windspeed_10m_max'] != null 
          ? List<double>.from(json['windspeed_10m_max'].map((e) => (e as num).toDouble())) : null,
      uvIndex: json['uv_index_max'] != null 
          ? List<double>.from(json['uv_index_max'].map((e) => (e as num).toDouble())) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'time': time,
      'temperature_2m_max': maxTemp,
      'temperature_2m_min': minTemp,
      'weather_code': weatherCode,
      'sunrise': sunrise,
      'sunset': sunset,
      'precipitation_probability_max': precipitationProbability,
      'windspeed_10m_max': windSpeed,
      'uv_index_max': uvIndex,
    };
  }
}
