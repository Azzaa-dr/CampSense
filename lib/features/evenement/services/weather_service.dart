import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Modèle pour la météo d'un événement.
class EventWeather {
  final double tempMax;
  final double tempMin;
  final double? currentTemp;
  final String description;
  final int weatherCode;
  final IconData iconData;
  final double? windSpeed;
  final double? precipitation;
  final String locationName;
  final double latitude;
  final double longitude;

  const EventWeather({
    required this.tempMax,
    required this.tempMin,
    this.currentTemp,
    required this.description,
    required this.weatherCode,
    required this.iconData,
    this.windSpeed,
    this.precipitation,
    required this.locationName,
    required this.latitude,
    required this.longitude,
  });
}

/// Service de récupération de la météo et géocodage sans clé API (Open-Meteo).
class WeatherService {
  /// Récupère la météo estimée pour un lieu et une date donnés.
  static Future<EventWeather?> getWeatherForEvent(
      String locationQuery, DateTime date) async {
    try {
      // 1. Géocodage
      final geo = await _geocode(locationQuery);
      if (geo == null) return null;

      final lat = geo['latitude'] as double;
      final lng = geo['longitude'] as double;
      final name = geo['name'] as String;

      // Format YYYY-MM-DD
      final dateStr =
          '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      // 2. Prévisions Open-Meteo
      final url = Uri.parse(
          'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lng&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,wind_speed_10m_max&current=temperature_2m,weather_code,wind_speed_10m&timezone=auto&start_date=$dateStr&end_date=$dateStr');

      final res = await http.get(url).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        return _parseWeatherResponse(data, name, lat, lng);
      } else {
        // En cas d'erreur de plage de dates, tente les prévisions générales
        final fallbackUrl = Uri.parse(
            'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lng&current=temperature_2m,weather_code,wind_speed_10m&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,wind_speed_10m_max&timezone=auto');
        final fallbackRes =
            await http.get(fallbackUrl).timeout(const Duration(seconds: 8));
        if (fallbackRes.statusCode == 200) {
          final data = jsonDecode(fallbackRes.body) as Map<String, dynamic>;
          return _parseWeatherResponse(data, name, lat, lng);
        }
      }
    } catch (_) {
      // En cas de problème réseau ou timeout
    }
    return null;
  }

  /// Géocode une adresse ou un nom de ville via Open-Meteo Geocoding API.
  static Future<Map<String, dynamic>?> _geocode(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return null;

    final parts = cleanQuery.split(',');
    final searchTerms = [
      cleanQuery,
      if (parts.length > 1) parts.last.trim(),
      if (parts.length > 1) parts.first.trim(),
      'Tunis',
    ];

    for (final term in searchTerms) {
      try {
        final url = Uri.parse(
            'https://geocoding-api.open-meteo.com/v1/search?name=${Uri.encodeComponent(term)}&count=1&language=fr&format=json');
        final res = await http.get(url).timeout(const Duration(seconds: 5));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final results = data['results'] as List<dynamic>?;
          if (results != null && results.isNotEmpty) {
            final first = results.first as Map<String, dynamic>;
            return {
              'latitude': (first['latitude'] as num).toDouble(),
              'longitude': (first['longitude'] as num).toDouble(),
              'name': (first['name'] as String?) ?? term,
            };
          }
        }
      } catch (_) {}
    }
    return null;
  }

  static EventWeather _parseWeatherResponse(
      Map<String, dynamic> data, String name, double lat, double lng) {
    double tempMax = 25.0;
    double tempMin = 18.0;
    double? currentTemp;
    int weatherCode = 0;
    double? wind;
    double? precip;

    if (data.containsKey('current')) {
      final cur = data['current'] as Map<String, dynamic>;
      currentTemp = (cur['temperature_2m'] as num?)?.toDouble();
      weatherCode = (cur['weather_code'] as num?)?.toInt() ?? 0;
      wind = (cur['wind_speed_10m'] as num?)?.toDouble();
    }

    if (data.containsKey('daily')) {
      final daily = data['daily'] as Map<String, dynamic>;
      final maxs = daily['temperature_2m_max'] as List<dynamic>?;
      final mins = daily['temperature_2m_min'] as List<dynamic>?;
      final codes = daily['weather_code'] as List<dynamic>?;
      final precips = daily['precipitation_sum'] as List<dynamic>?;
      final winds = daily['wind_speed_10m_max'] as List<dynamic>?;

      if (maxs != null && maxs.isNotEmpty && maxs.first != null) {
        tempMax = (maxs.first as num).toDouble();
      }
      if (mins != null && mins.isNotEmpty && mins.first != null) {
        tempMin = (mins.first as num).toDouble();
      }
      if (codes != null && codes.isNotEmpty && codes.first != null) {
        weatherCode = (codes.first as num).toInt();
      }
      if (precips != null && precips.isNotEmpty && precips.first != null) {
        precip = (precips.first as num).toDouble();
      }
      if (winds != null && winds.isNotEmpty && winds.first != null) {
        wind = (winds.first as num).toDouble();
      }
    }

    final info = _getWeatherInfo(weatherCode);

    return EventWeather(
      tempMax: tempMax,
      tempMin: tempMin,
      currentTemp: currentTemp,
      description: info.description,
      weatherCode: weatherCode,
      iconData: info.icon,
      windSpeed: wind,
      precipitation: precip,
      locationName: name,
      latitude: lat,
      longitude: lng,
    );
  }

  static ({String description, IconData icon}) _getWeatherInfo(int code) {
    switch (code) {
      case 0:
        return (description: 'Ensoleillé', icon: Icons.wb_sunny_rounded);
      case 1:
      case 2:
        return (
          description: 'Partiellement nuageux',
          icon: Icons.wb_cloudy_rounded
        );
      case 3:
        return (description: 'Couvert', icon: Icons.cloud_rounded);
      case 45:
      case 48:
        return (description: 'Brouillard', icon: Icons.foggy);
      case 51:
      case 53:
      case 55:
        return (description: 'Bruine légère', icon: Icons.grain_rounded);
      case 61:
      case 63:
      case 65:
        return (description: 'Pluie', icon: Icons.water_drop_rounded);
      case 71:
      case 73:
      case 75:
        return (description: 'Neige', icon: Icons.ac_unit_rounded);
      case 80:
      case 81:
      case 82:
        return (description: 'Averses', icon: Icons.umbrella_rounded);
      case 95:
      case 96:
      case 99:
        return (description: 'Orage', icon: Icons.thunderstorm_rounded);
      default:
        return (
          description: 'Beau temps',
          icon: Icons.wb_sunny_outlined
        );
    }
  }
}
