// lib/trip_storage.dart
//
// Handles saving and loading trips on the device itself, using
// Hive (a fast local database). Once a trip is saved, it can be
// opened again even with no internet connection.
//
// HOW IT WORKS (simple version, no code generation needed):
// Each saved trip is converted to a JSON string and stored in a
// Hive "box" (think of a box like a small local table) under a
// unique key. To read trips back, we just decode the JSON again.

import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'api_service.dart';

class SavedTrip {
  final String id;
  final String itinerary;
  final int days;
  final String budget;
  final List<String> interests;
  final String travelWith;
  final String startingLocation;
  final List<WeatherDay> weatherData;
  final DateTime savedAt;

  SavedTrip({
    required this.id,
    required this.itinerary,
    required this.days,
    required this.budget,
    required this.interests,
    required this.travelWith,
    required this.startingLocation,
    required this.weatherData,
    required this.savedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'itinerary': itinerary,
    'days': days,
    'budget': budget,
    'interests': interests,
    'travel_with': travelWith,
    'starting_location': startingLocation,
    'weather_data': weatherData
        .map(
          (w) => {
            'day': w.day,
            'day_name': w.dayName,
            'condition': w.condition,
            'icon': w.icon,
            'temp': w.temp,
            'rain_mm': w.rainMm,
            'crowd': w.crowd,
            'crowd_level': w.crowdLevel,
          },
        )
        .toList(),
    'saved_at': savedAt.toIso8601String(),
  };

  factory SavedTrip.fromJson(Map<String, dynamic> json) {
    return SavedTrip(
      id: json['id'],
      itinerary: json['itinerary'],
      days: json['days'],
      budget: json['budget'],
      interests: List<String>.from(json['interests']),
      travelWith: json['travel_with'],
      startingLocation: json['starting_location'],
      weatherData: (json['weather_data'] as List)
          .map((w) => WeatherDay.fromJson(w))
          .toList(),
      savedAt: DateTime.parse(json['saved_at']),
    );
  }
}

class TripStorage {
  // The name of the local "box" (table) where trips are kept.
  static const String boxName = 'saved_trips';

  static Box<String> get _box => Hive.box<String>(boxName);

  // Saves a trip. If a trip with the same id already exists
  // (i.e. the exact same itinerary text), it gets overwritten
  // instead of creating a duplicate.
  static Future<void> saveTrip(SavedTrip trip) async {
    await _box.put(trip.id, jsonEncode(trip.toJson()));
  }

  // Returns every saved trip, newest first.
  static List<SavedTrip> getAllTrips() {
    final trips = _box.values
        .map((jsonStr) => SavedTrip.fromJson(jsonDecode(jsonStr)))
        .toList();
    trips.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return trips;
  }

  static Future<void> deleteTrip(String id) async {
    await _box.delete(id);
  }

  static bool isTripSaved(String id) {
    return _box.containsKey(id);
  }

  static int get savedCount => _box.length;
}
