// lib/map_screen.dart
//
// Shows the itinerary's locations as pins on a Sri Lanka map.
// Each pin shows its day number, colour, and a small weather icon
// badge. A line connects the pins in day order. Tap a pin (or a
// legend chip) to jump to it and see details + a "Get Directions"
// button that opens Google Maps.
//
// Uses flutter_map + OpenStreetMap tiles — completely free,
// no API key needed.

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api_service.dart';
import 'sri_lanka_locations.dart';

class MapScreen extends StatefulWidget {
  final String itineraryText;
  // Optional: pass in the same weatherData list you already show on
  // the itinerary screen, so each pin can show that day's weather.
  final List<WeatherDay>? weatherData;

  const MapScreen({super.key, required this.itineraryText, this.weatherData});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  late List<DayLocation> _allDays;
  late List<DayLocation> _matchedDays;
  bool _showWarning = true;

  static const _primary = Color(0xFF1A3C34);
  static const _bg = Color(0xFFF7F8FA);
  static const _card = Colors.white;
  static const _border = Color(0xFFEEEFF5);
  static const _textPrimary = Color(0xFF1A1A2E);
  static const _textSecondary = Color(0xFF888899);
  static const _warningBg = Color(0xFFFFF4E5);
  static const _warningText = Color(0xFF8A5A00);

  final List<Color> _pinColors = const [
    Color(0xFFE53935),
    Color(0xFF1E88E5),
    Color(0xFF43A047),
    Color(0xFFFB8C00),
    Color(0xFF8E24AA),
    Color(0xFF00897B),
    Color(0xFFD81B60),
    Color(0xFF6D4C41),
  ];

  // A box drawn around Sri Lanka (with a little extra padding so the
  // coastline isn't right at the edge). The map won't let you pan or
  // zoom out past this box.
  final LatLngBounds _sriLankaBounds = LatLngBounds(
    const LatLng(5.6, 79.3), // southwest corner
    const LatLng(10.0, 82.2), // northeast corner
  );

  @override
  void initState() {
    super.initState();
    _allDays = extractDayLocations(widget.itineraryText);
    _matchedDays = _allDays.where((d) => d.hasLocation).toList();
  }

  Color _colorForDay(int dayNumber) {
    final index = (dayNumber - 1) % _pinColors.length;
    return _pinColors[index < 0 ? 0 : index];
  }

  WeatherDay? _weatherFor(int dayNumber) {
    if (widget.weatherData == null) return null;
    for (final w in widget.weatherData!) {
      if (w.day == dayNumber) return w;
    }
    return null;
  }

  IconData _getWeatherIcon(String icon) {
    switch (icon) {
      case 'sunny':
        return Icons.wb_sunny_rounded;
      case 'rain':
        return Icons.grain_rounded;
      case 'storm':
        return Icons.thunderstorm_rounded;
      case 'cloudy':
        return Icons.cloud_rounded;
      default:
        return Icons.wb_sunny_rounded;
    }
  }

  Color _getWeatherColor(String icon) {
    switch (icon) {
      case 'sunny':
        return const Color(0xFFF59E0B);
      case 'rain':
        return const Color(0xFF3B82F6);
      case 'storm':
        return const Color(0xFF8B5CF6);
      case 'cloudy':
        return const Color(0xFF9CA3AF);
      default:
        return const Color(0xFFF59E0B);
    }
  }

  LatLngBounds? get _bounds {
    if (_matchedDays.isEmpty) return null;
    return LatLngBounds.fromPoints(_markerPoints.map((e) => e.value).toList());
  }

  // Groups days whose real-world coordinates round to the same spot
  // (roughly within ~1km of each other) and spreads them out in a
  // small circle around that spot, so nearby days don't hide behind
  // each other.
  List<MapEntry<DayLocation, LatLng>> get _markerPoints {
    final Map<String, List<DayLocation>> groups = {};
    for (final d in _matchedDays) {
      final key = '${d.lat!.toStringAsFixed(2)},${d.lng!.toStringAsFixed(2)}';
      groups.putIfAbsent(key, () => []).add(d);
    }

    final List<MapEntry<DayLocation, LatLng>> result = [];
    for (final group in groups.values) {
      if (group.length == 1) {
        final d = group.first;
        result.add(MapEntry(d, LatLng(d.lat!, d.lng!)));
        continue;
      }
      const double radius = 0.03;
      for (int i = 0; i < group.length; i++) {
        final d = group[i];
        final angle = (2 * pi * i) / group.length;
        result.add(
          MapEntry(
            d,
            LatLng(d.lat! + radius * cos(angle), d.lng! + radius * sin(angle)),
          ),
        );
      }
    }

    result.sort((a, b) => a.key.dayNumber.compareTo(b.key.dayNumber));
    return result;
  }

  LatLng get _fallbackCenter => const LatLng(7.8731, 80.7718);

  // Jumps the map camera to a given day's pin. Used by the legend.
  void _focusOnDay(int dayNumber) {
    for (final entry in _markerPoints) {
      if (entry.key.dayNumber == dayNumber) {
        _mapController.move(entry.value, 12.5);
        return;
      }
    }
  }

  // Opens Google Maps with directions to this location.
  Future<void> _openDirections(DayLocation loc) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${loc.lat},${loc.lng}',
    );
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps.')),
      );
    }
  }

  void _showLocationSheet(DayLocation loc) {
    final weather = _weatherFor(loc.dayNumber);

    showModalBottomSheet(
      context: context,
      backgroundColor: _card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: _colorForDay(loc.dayNumber),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${loc.dayNumber}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'DAY ${loc.dayNumber}',
                    style: const TextStyle(
                      color: _textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  if (weather != null) ...[
                    const Spacer(),
                    Icon(
                      _getWeatherIcon(weather.icon),
                      color: _getWeatherColor(weather.icon),
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${weather.temp}°C',
                      style: const TextStyle(
                        color: _textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(
                loc.locationName ?? '',
                style: const TextStyle(
                  color: _textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                loc.dayTitle,
                style: const TextStyle(color: _textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _openDirections(loc),
                  icon: const Icon(
                    Icons.directions_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Get Directions',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final missingDays = _allDays.where((d) => !d.hasLocation).toList();
    final bounds = _bounds;
    final markerPoints = _markerPoints;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _primary,
        title: const Text('Trip Map', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _matchedDays.isEmpty
          ? _buildEmptyState()
          : Column(
              children: [
                if (missingDays.isNotEmpty && _showWarning)
                  _buildWarningBanner(missingDays),
                Expanded(
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: bounds != null
                              ? bounds.center
                              : _fallbackCenter,
                          initialZoom: 7.2,
                          initialCameraFit: bounds != null
                              ? CameraFit.bounds(
                                  bounds: bounds,
                                  padding: const EdgeInsets.all(50),
                                )
                              : null,
                          // Locks the map to Sri Lanka — can't pan or
                          // zoom out to see other countries.
                          minZoom: 7,
                          maxZoom: 17,
                          cameraConstraint: CameraConstraint.contain(
                            bounds: _sriLankaBounds,
                          ),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.travelmatelk.app',
                          ),
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                points: markerPoints
                                    .map((e) => e.value)
                                    .toList(),
                                strokeWidth: 3,
                                color: _primary.withOpacity(0.45),
                              ),
                            ],
                          ),
                          MarkerLayer(
                            markers: markerPoints.map((entry) {
                              final loc = entry.key;
                              final point = entry.value;
                              final weather = _weatherFor(loc.dayNumber);
                              return Marker(
                                point: point,
                                width: 38,
                                height: 38,
                                child: GestureDetector(
                                  onTap: () => _showLocationSheet(loc),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Center(
                                        child: Container(
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: _colorForDay(loc.dayNumber),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 2,
                                            ),
                                            boxShadow: const [
                                              BoxShadow(
                                                color: Colors.black38,
                                                blurRadius: 4,
                                                offset: Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Center(
                                            child: Text(
                                              '${loc.dayNumber}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (weather != null)
                                        Positioned(
                                          top: 0,
                                          right: 0,
                                          child: Container(
                                            width: 15,
                                            height: 15,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: _colorForDay(
                                                  loc.dayNumber,
                                                ),
                                                width: 1,
                                              ),
                                            ),
                                            child: Icon(
                                              _getWeatherIcon(weather.icon),
                                              size: 9,
                                              color: _getWeatherColor(
                                                weather.icon,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: _buildLegend(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildWarningBanner(List<DayLocation> missingDays) {
    final names = missingDays.map((d) => 'Day ${d.dayNumber}').join(', ');
    return Container(
      width: double.infinity,
      color: _warningBg,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: _warningText, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$names — location not recognised, no pin shown for '
              '${missingDays.length > 1 ? 'these days' : 'this day'}.',
              style: const TextStyle(color: _warningText, fontSize: 12),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _showWarning = false),
            child: const Icon(
              Icons.close_rounded,
              color: _warningText,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map_outlined, size: 56, color: Colors.grey[400]),
            const SizedBox(height: 12),
            const Text(
              'No known locations were found in this itinerary yet.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _textSecondary, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _matchedDays.map((loc) {
            return GestureDetector(
              onTap: () => _focusOnDay(loc.dayNumber),
              child: Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _colorForDay(loc.dayNumber),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Day ${loc.dayNumber}',
                      style: const TextStyle(color: _textPrimary, fontSize: 12),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
