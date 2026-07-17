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

class BudgetData {
  final int totalLkr;
  final int totalUsd;
  final int accommodation;
  final int food;
  final int transport;
  final int tickets;
  final String accommodationLabel;
  final String foodLabel;
  final String transportLabel;
  final int people;

  BudgetData({
    required this.totalLkr,
    required this.totalUsd,
    required this.accommodation,
    required this.food,
    required this.transport,
    required this.tickets,
    required this.accommodationLabel,
    required this.foodLabel,
    required this.transportLabel,
    required this.people,
  });

  factory BudgetData.fromJson(Map<String, dynamic> json) {
    return BudgetData(
      totalLkr: json['total_lkr'],
      totalUsd: json['total_usd'],
      accommodation: json['accommodation'],
      food: json['food'],
      transport: json['transport'],
      tickets: json['tickets'],
      accommodationLabel: json['accommodation_label'],
      foodLabel: json['food_label'],
      transportLabel: json['transport_label'],
      people: json['people'],
    );
  }
}

class ItineraryResult {
  final String itinerary;
  final List<WeatherDay> weatherData;
  final BudgetData? budgetData;

  ItineraryResult({
    required this.itinerary,
    required this.weatherData,
    this.budgetData,
  });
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
    List<String>? customPlaces,
    String planningMode = 'ai',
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
              'custom_places': customPlaces,
              'planning_mode': planningMode,
            }),
          )
          .timeout(
            const Duration(seconds: 60),
            onTimeout: () {
              throw Exception(
                  'Request timed out. Please try again.');
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final weatherList = (data['weather_data'] as List)
            .map((w) => WeatherDay.fromJson(w))
            .toList();
        BudgetData? budgetData;
        if (data['budget_data'] != null) {
          budgetData = BudgetData.fromJson(data['budget_data']);
        }
        return ItineraryResult(
          itinerary: data['itinerary'],
          weatherData: weatherList,
          budgetData: budgetData,
        );
      } else {
        return ItineraryResult(
          itinerary:
              'Error: Could not generate itinerary. Please try again.',
          weatherData: [],
        );
      }
    } catch (e) {
      return ItineraryResult(
        itinerary: 'Error: $e',
        weatherData: [],
      );
    }
  }
}