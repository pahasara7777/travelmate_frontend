import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class WeatherDay {
  final int day;
  final String dayName;
  final String condition;
  final String icon;
  final int temp;
  final double rainMm;
  final String crowd;
  final int crowdLevel;

  WeatherDay({
    required this.day,
    required this.dayName,
    required this.condition,
    required this.icon,
    required this.temp,
    required this.rainMm,
    required this.crowd,
    required this.crowdLevel,
  });

  factory WeatherDay.fromJson(Map<String, dynamic> json) {
    return WeatherDay(
      day: json['day'],
      dayName: json['day_name'],
      condition: json['condition'],
      icon: json['icon'],
      temp: json['temp'],
      rainMm: (json['rain_mm'] as num).toDouble(),
      crowd: json['crowd'],
      crowdLevel: json['crowd_level'],
    );
  }
}

class ItineraryResult {
  final String itinerary;
  final List<WeatherDay> weatherData;

  ItineraryResult({required this.itinerary, required this.weatherData});
}

class ApiService {
  static String get baseUrl {
    final url = dotenv.env['baseUrl'];
    if (url == null || url.isEmpty) {
      throw Exception('baseUrl is missing from .env file');
    }
    return url;
  }

  static Future<ItineraryResult> generateItinerary({
    required int days,
    required String budget,
    required List<String> interests,
    required String travelWith,
    required String startingLocation,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/generate-itinerary'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'days': days,
              'budget': budget,
              'interests': interests,
              'travel_with': travelWith,
              'starting_location': startingLocation,
            }),
          )
          .timeout(
            const Duration(seconds: 60),
            onTimeout: () {
              throw Exception('Request timed out. Please try again.');
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final weatherList = (data['weather_data'] as List)
            .map((w) => WeatherDay.fromJson(w))
            .toList();
        return ItineraryResult(
          itinerary: data['itinerary'],
          weatherData: weatherList,
        );
      } else {
        return ItineraryResult(
          itinerary:
              'Error: Server returned ${response.statusCode}. Please try again.',
          weatherData: [],
        );
      }
    } catch (e) {
      return ItineraryResult(itinerary: 'Error: $e', weatherData: []);
    }
  }
}
