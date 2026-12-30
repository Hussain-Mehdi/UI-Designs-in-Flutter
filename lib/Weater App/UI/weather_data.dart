import 'package:flutter/material.dart';

/// Weather conditions, each mapped to its 3D artwork and sky treatment.
enum WeatherCondition {
  sunny,
  partlyCloudy,
  windy,
  cloudyWindy,
  lightRain,
  rainWind,
  thunderstorm,
  storm;

  String get label => switch (this) {
    sunny => 'Sunny',
    partlyCloudy => 'Partly Cloudy',
    windy => 'Breezy',
    cloudyWindy => 'Cloudy & Windy',
    lightRain => 'Light Rain',
    rainWind => 'Rain Showers',
    thunderstorm => 'Thunderstorm',
    storm => 'Heavy Storm',
  };

  String get asset => switch (this) {
    sunny => 'images/weatherimages/26.png',
    partlyCloudy => 'images/weatherimages/27.png',
    windy => 'images/weatherimages/6.png',
    cloudyWindy => 'images/weatherimages/4.png',
    lightRain => 'images/weatherimages/8.png',
    rainWind => 'images/weatherimages/13.png',
    thunderstorm => 'images/weatherimages/16.png',
    storm => 'images/weatherimages/28.png',
  };

  /// Top → middle sky colours; the bottom always melts into the app base.
  (Color, Color) get sky => switch (this) {
    sunny => (const Color(0xFF2F6FE4), const Color(0xFF1B3B9E)),
    partlyCloudy => (const Color(0xFF3C5CC4), const Color(0xFF1E2C74)),
    windy => (const Color(0xFF1C8BA0), const Color(0xFF12486A)),
    cloudyWindy => (const Color(0xFF4A5C99), const Color(0xFF222B5A)),
    lightRain => (const Color(0xFF3A4B78), const Color(0xFF1A2346)),
    rainWind => (const Color(0xFF2D3A5E), const Color(0xFF141B37)),
    thunderstorm => (const Color(0xFF3B2E7C), const Color(0xFF1A1546)),
    storm => (const Color(0xFF2B1F5E), const Color(0xFF100C2E)),
  };

  double get rain => switch (this) {
    lightRain => 0.45,
    rainWind => 0.85,
    thunderstorm => 0.65,
    storm => 1.0,
    _ => 0.0,
  };

  double get wind => switch (this) {
    windy => 1.0,
    cloudyWindy => 0.8,
    rainWind => 0.6,
    storm => 0.4,
    _ => 0.0,
  };

  double get lightning => switch (this) {
    thunderstorm => 0.8,
    storm => 1.0,
    _ => 0.0,
  };

  double get sunGlow => switch (this) {
    sunny => 1.0,
    partlyCloudy => 0.7,
    windy => 0.8,
    cloudyWindy => 0.45,
    lightRain => 0.35,
    _ => 0.0,
  };
}

class HourForecast {
  const HourForecast({
    required this.time,
    required this.temp,
    required this.feelsLike,
    required this.condition,
    required this.windMph,
    required this.windDeg,
    required this.humidity,
    required this.rainChance,
    this.isNight = false,
  });

  final String time;
  final int temp;
  final int feelsLike;
  final WeatherCondition condition;
  final int windMph;
  final double windDeg;
  final int humidity;
  final int rainChance;
  final bool isNight;
}

class DayForecast {
  const DayForecast({
    required this.day,
    required this.condition,
    required this.min,
    required this.max,
    required this.rainChance,
  });

  final String day;
  final WeatherCondition condition;
  final int min;
  final int max;
  final int rainChance;
}

/// Sample forecast for the showcase (US units: °F, mph). Each hour deliberately lands on a
/// different condition so tapping through the day re-skins the whole sky.
class WeatherSampleData {
  const WeatherSampleData._();

  static const String city = 'Houston';
  static const String region = 'Texas, United States';

  static const List<HourForecast> today = [
    HourForecast(
      time: '9 AM',
      temp: 57,
      feelsLike: 55,
      condition: WeatherCondition.partlyCloudy,
      windMph: 6,
      windDeg: 40,
      humidity: 62,
      rainChance: 5,
    ),
    HourForecast(
      time: '11 AM',
      temp: 64,
      feelsLike: 64,
      condition: WeatherCondition.sunny,
      windMph: 4,
      windDeg: 60,
      humidity: 48,
      rainChance: 0,
    ),
    HourForecast(
      time: '1 PM',
      temp: 72,
      feelsLike: 70,
      condition: WeatherCondition.windy,
      windMph: 15,
      windDeg: 95,
      humidity: 41,
      rainChance: 0,
    ),
    HourForecast(
      time: '3 PM',
      temp: 70,
      feelsLike: 67,
      condition: WeatherCondition.cloudyWindy,
      windMph: 13,
      windDeg: 120,
      humidity: 52,
      rainChance: 15,
    ),
    HourForecast(
      time: '5 PM',
      temp: 64,
      feelsLike: 62,
      condition: WeatherCondition.lightRain,
      windMph: 9,
      windDeg: 150,
      humidity: 74,
      rainChance: 55,
    ),
    HourForecast(
      time: '7 PM',
      temp: 61,
      feelsLike: 57,
      condition: WeatherCondition.rainWind,
      windMph: 17,
      windDeg: 190,
      humidity: 86,
      rainChance: 80,
      isNight: true,
    ),
    HourForecast(
      time: '9 PM',
      temp: 57,
      feelsLike: 54,
      condition: WeatherCondition.thunderstorm,
      windMph: 19,
      windDeg: 220,
      humidity: 90,
      rainChance: 90,
      isNight: true,
    ),
    HourForecast(
      time: '11 PM',
      temp: 54,
      feelsLike: 50,
      condition: WeatherCondition.storm,
      windMph: 24,
      windDeg: 250,
      humidity: 94,
      rainChance: 95,
      isNight: true,
    ),
  ];

  static const List<HourForecast> tomorrow = [
    HourForecast(
      time: '9 AM',
      temp: 52,
      feelsLike: 48,
      condition: WeatherCondition.rainWind,
      windMph: 14,
      windDeg: 300,
      humidity: 88,
      rainChance: 70,
    ),
    HourForecast(
      time: '11 AM',
      temp: 55,
      feelsLike: 54,
      condition: WeatherCondition.lightRain,
      windMph: 9,
      windDeg: 290,
      humidity: 80,
      rainChance: 45,
    ),
    HourForecast(
      time: '1 PM',
      temp: 61,
      feelsLike: 59,
      condition: WeatherCondition.cloudyWindy,
      windMph: 11,
      windDeg: 270,
      humidity: 66,
      rainChance: 20,
    ),
    HourForecast(
      time: '3 PM',
      temp: 66,
      feelsLike: 66,
      condition: WeatherCondition.partlyCloudy,
      windMph: 6,
      windDeg: 250,
      humidity: 55,
      rainChance: 10,
    ),
    HourForecast(
      time: '5 PM',
      temp: 68,
      feelsLike: 68,
      condition: WeatherCondition.sunny,
      windMph: 4,
      windDeg: 230,
      humidity: 47,
      rainChance: 0,
    ),
    HourForecast(
      time: '7 PM',
      temp: 63,
      feelsLike: 61,
      condition: WeatherCondition.windy,
      windMph: 12,
      windDeg: 210,
      humidity: 50,
      rainChance: 0,
      isNight: true,
    ),
    HourForecast(
      time: '9 PM',
      temp: 57,
      feelsLike: 55,
      condition: WeatherCondition.partlyCloudy,
      windMph: 6,
      windDeg: 200,
      humidity: 58,
      rainChance: 5,
      isNight: true,
    ),
    HourForecast(
      time: '11 PM',
      temp: 54,
      feelsLike: 52,
      condition: WeatherCondition.partlyCloudy,
      windMph: 4,
      windDeg: 190,
      humidity: 63,
      rainChance: 5,
      isNight: true,
    ),
  ];

  static const List<DayForecast> week = [
    DayForecast(
      day: 'Today',
      condition: WeatherCondition.thunderstorm,
      min: 54,
      max: 72,
      rainChance: 90,
    ),
    DayForecast(
      day: 'Wed',
      condition: WeatherCondition.rainWind,
      min: 52,
      max: 68,
      rainChance: 70,
    ),
    DayForecast(
      day: 'Thu',
      condition: WeatherCondition.cloudyWindy,
      min: 48,
      max: 63,
      rainChance: 25,
    ),
    DayForecast(
      day: 'Fri',
      condition: WeatherCondition.partlyCloudy,
      min: 46,
      max: 64,
      rainChance: 10,
    ),
    DayForecast(
      day: 'Sat',
      condition: WeatherCondition.sunny,
      min: 45,
      max: 70,
      rainChance: 0,
    ),
    DayForecast(
      day: 'Sun',
      condition: WeatherCondition.windy,
      min: 48,
      max: 66,
      rainChance: 0,
    ),
    DayForecast(
      day: 'Mon',
      condition: WeatherCondition.lightRain,
      min: 50,
      max: 61,
      rainChance: 55,
    ),
  ];
}
