// lib/sri_lanka_locations.dart
//
// WHAT THIS FILE DOES:
// 1. Keeps a list of well-known Sri Lanka travel places with their
//    map coordinates (latitude and longitude).
// 2. Reads the itinerary text that Claude AI generated and figures
//    out which real place each "DAY" is about, so we can put a pin
//    on the map for it.
//
// If a day's place isn't recognised, it's still included in the
// result (with no coordinates) so the Map Screen can tell you
// which day couldn't be shown, instead of silently skipping it.

class SriLankaLocation {
  final String name;
  final double lat;
  final double lng;

  const SriLankaLocation(this.name, this.lat, this.lng);
}

// A list of popular Sri Lanka tourist destinations.
// If Claude mentions a place that isn't in this list, add it here.
const List<SriLankaLocation> sriLankaLocations = [
  // Colombo & west coast
  SriLankaLocation('Colombo Fort', 6.9344, 79.8428),
  SriLankaLocation('Gangaramaya Temple', 6.9167, 79.8567),
  SriLankaLocation('Viharamahadevi Park', 6.9169, 79.8612),
  SriLankaLocation('Independence Square', 6.9053, 79.8686),
  SriLankaLocation('Pettah', 6.9367, 79.8500),
  SriLankaLocation('Mount Lavinia', 6.8380, 79.8636),
  SriLankaLocation('Colombo', 6.9271, 79.8612),
  SriLankaLocation('Negombo', 7.2083, 79.8358),
  SriLankaLocation('Chilaw', 7.5758, 79.7953),
  SriLankaLocation('Kalpitiya', 8.2333, 79.7667),
  SriLankaLocation('Wilpattu', 8.4592, 80.0432),

  // Hill country / central
  SriLankaLocation('Kandy Lake', 7.2915, 80.6415),
  SriLankaLocation('Temple of the Tooth', 7.2939, 80.6413),
  SriLankaLocation('Royal Botanical Gardens', 7.2716, 80.5977),
  SriLankaLocation('Kandy', 7.2906, 80.6337),
  SriLankaLocation('Pinnawala', 7.2975, 80.3891),
  SriLankaLocation('Kitulgala', 6.9897, 80.4197),
  SriLankaLocation('Nuwara Eliya', 6.9497, 80.7891),
  SriLankaLocation('Gregory Lake', 6.9497, 80.7674),
  SriLankaLocation('Hakgala Botanical Garden', 6.9147, 80.7947),
  SriLankaLocation('Horton Plains', 6.8058, 80.7972),
  SriLankaLocation("Adam's Peak", 6.8096, 80.4994),
  SriLankaLocation('Ramboda Falls', 7.0447, 80.6975),
  SriLankaLocation("St. Clair's Falls", 6.9308, 80.6294),
  SriLankaLocation('Devon Falls', 6.9464, 80.6486),
  SriLankaLocation('Haputale', 6.7674, 80.9564),
  SriLankaLocation("Lipton's Seat", 6.7825, 80.9989),
  SriLankaLocation('Diyatalawa', 6.8114, 80.9722),
  SriLankaLocation('Ella Rock', 6.8580, 81.0430),
  SriLankaLocation('Nine Arch Bridge', 6.8781, 81.0603),
  SriLankaLocation("Little Adam's Peak", 6.8697, 81.0553),
  SriLankaLocation('Ravana Falls', 6.8330, 81.0530),
  SriLankaLocation('Ella', 6.8667, 81.0466),
  SriLankaLocation('Diyaluma Falls', 6.7306, 81.0364),
  SriLankaLocation('Wellawaya', 6.7333, 81.1000),
  SriLankaLocation('Knuckles', 7.4667, 80.7833),
  SriLankaLocation('Riverston', 7.4283, 80.7869),

  // Cultural triangle
  SriLankaLocation('Sigiriya', 7.9570, 80.7603),
  SriLankaLocation('Dambulla', 7.8675, 80.6517),
  SriLankaLocation('Habarana', 8.0369, 80.7508),
  SriLankaLocation('Minneriya', 8.0342, 80.8925),
  SriLankaLocation('Kaudulla', 8.1330, 80.9500),
  SriLankaLocation('Polonnaruwa', 7.9403, 81.0188),
  SriLankaLocation('Anuradhapura', 8.3114, 80.4037),
  SriLankaLocation('Ritigala', 8.1167, 80.6500),
  SriLankaLocation('Nalanda Gedige', 7.6667, 80.6167),
  SriLankaLocation('Kandalama', 7.8747, 80.6944),

  // East coast
  SriLankaLocation('Trincomalee', 8.5874, 81.2152),
  SriLankaLocation('Koneswaram Temple', 8.5880, 81.2325),
  SriLankaLocation('Pigeon Island', 8.7000, 81.2000),
  SriLankaLocation('Nilaveli', 8.6833, 81.1833),
  SriLankaLocation('Passikudah', 7.9333, 81.5667),
  SriLankaLocation('Kalkudah', 7.9167, 81.5500),
  SriLankaLocation('Batticaloa', 7.7170, 81.7000),
  SriLankaLocation('Arugam Bay', 6.8400, 81.8360),

  // South
  SriLankaLocation('Kataragama', 6.4144, 81.3319),
  SriLankaLocation('Tissamaharama', 6.2761, 81.2854),
  SriLankaLocation('Bundala', 6.1978, 81.2189),
  SriLankaLocation('Yala', 6.3725, 81.5185),
  SriLankaLocation('Udawalawe', 6.4397, 80.8935),
  SriLankaLocation('Ratnapura', 6.6828, 80.4012),
  SriLankaLocation('Sinharaja', 6.4067, 80.4900),
  SriLankaLocation('Belihuloya', 6.6417, 80.7667),
  SriLankaLocation('Galle Fort', 6.0300, 80.2167),
  SriLankaLocation('Galle', 6.0535, 80.2210),
  SriLankaLocation('Jungle Beach', 6.0217, 80.2419),
  SriLankaLocation('Unawatuna', 6.0108, 80.2492),
  SriLankaLocation('Kosgoda', 6.2333, 80.0000),
  SriLankaLocation('Madu River', 6.2667, 80.0500),
  SriLankaLocation('Ahangama', 5.9740, 80.3620),
  SriLankaLocation('Weligama', 5.9748, 80.4297),
  SriLankaLocation('Coconut Tree Hill', 5.9328, 80.4586),
  SriLankaLocation('Mirissa', 5.9483, 80.4589),
  SriLankaLocation('Matara', 5.9549, 80.5550),
  SriLankaLocation('Hikkaduwa', 6.1408, 80.1017),
  SriLankaLocation('Bentota', 6.4260, 79.9955),
  SriLankaLocation('Beruwala', 6.4788, 79.9828),

  // North
  SriLankaLocation('Jaffna', 9.6615, 80.0255),
];

// One entry per day in the itinerary — whether or not we managed to
// find a matching place for it.
class DayLocation {
  final int dayNumber;
  final String dayTitle;
  final String? locationName;
  final double? lat;
  final double? lng;

  bool get hasLocation => lat != null && lng != null;

  DayLocation({
    required this.dayNumber,
    required this.dayTitle,
    this.locationName,
    this.lat,
    this.lng,
  });
}

/// Reads the raw itinerary text and returns one entry per day.
///
/// Days where a place was recognised have lat/lng filled in.
/// Days where nothing matched still appear in the list, just with
/// lat/lng left as null — this way the Map Screen can tell you
/// exactly which day is missing a pin, instead of silently
/// dropping it.
List<DayLocation> extractDayLocations(String itineraryText) {
  final List<DayLocation> results = [];

  final dayLineRegex = RegExp(
    r'^\s*\*{0,2}DAY\s*(\d+)\s*[:\-]\s*\*{0,2}(.+)$',
    caseSensitive: false,
    multiLine: true,
  );

  final matches = dayLineRegex.allMatches(itineraryText);

  for (final match in matches) {
    final dayNumber = int.tryParse(match.group(1) ?? '') ?? 0;
    final fullTitle = (match.group(2) ?? '').trim();

    // The place name is usually the part before " - "
    // e.g. "Galle Fort - Colonial Charm" -> "Galle Fort"
    String candidate = fullTitle;
    if (fullTitle.contains(' - ')) {
      candidate = fullTitle.split(' - ').first.trim();
    }

    final found = _findLocation(candidate) ?? _findLocation(fullTitle);

    results.add(
      DayLocation(
        dayNumber: dayNumber,
        dayTitle: fullTitle,
        locationName: found?.name,
        lat: found?.lat,
        lng: found?.lng,
      ),
    );
  }

  return results;
}

// Picks the best-matching place for a piece of text.
// If more than one place matches, prefers the one with the longer
// (more specific) name — e.g. "Kandy Lake" over plain "Kandy".
SriLankaLocation? _findLocation(String text) {
  final lowerText = text.toLowerCase();
  SriLankaLocation? best;

  for (final loc in sriLankaLocations) {
    final lowerName = loc.name.toLowerCase();
    if (lowerText.contains(lowerName) || lowerName.contains(lowerText)) {
      if (best == null || lowerName.length > best.name.length) {
        best = loc;
      }
    }
  }
  return best;
}
