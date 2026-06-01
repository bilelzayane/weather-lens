# WeatherLens

A weather application built with Flutter, featuring a glassmorphism UI design, dynamic weather animations, and real-time forecasts powered by the Open-Meteo API.

## Download

Get the latest APK from [GitHub Actions](https://github.com/bilelzayane/weather-lens/actions/workflows/build-apk.yml).

## Features

- Current weather conditions with dynamic backgrounds that adapt to day/night and weather codes
- 7-day and 24-hour forecasts with temperature trends
- Glassmorphism card design with frosted glass effects
- City search with autocomplete and favorites management
- Geolocation-based weather (auto-detect)
- Desktop support with window management (Windows, macOS, Linux)
- Keyboard shortcuts (R = refresh, F = toggle favorite, S = search)
- Debug panel accessible via 5 taps on the city name (development only)

## Getting Started

### Prerequisites

- Flutter SDK (stable channel)
- Android Studio, VS Code, or IntelliJ
- For desktop builds: Visual Studio 2022 (Windows), Xcode (macOS)

### Installation

```bash
flutter pub get
```

### Run

```bash
flutter run
```

### Build APK

```bash
flutter build apk --release
```

## Project Structure

```
lib/
  main.dart                      # Entry point
  app.dart                       # MaterialApp configuration
  screens/home_screen.dart       # Main weather screen
  providers/weather_provider.dart # State management
  models/                        # Data models
  services/                      # API and storage services
  widgets/
    weather/                     # Weather-specific widgets
    common/                      # Reusable UI components
    layout/                      # Layout widgets
    search/                      # City search delegate
```

## Tech Stack

- Flutter with Dart
- Provider for state management
- Open-Meteo API (free, no API key required)
- Google Fonts (Poppins)
- Font Awesome Icons
