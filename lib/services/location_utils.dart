import 'dart:math';

/// Utility class for Proximity Matching, Haversine Distance calculations,
/// and City Coordinate Geocoding.
class LocationUtils {
  /// Earth radius in kilometers
  static const double earthRadiusKm = 6371.0;

  /// Default coordinates dictionary for major departure hubs in India
  static const Map<String, Map<String, double>> cityCoordinates = {
    'bengaluru': {'lat': 12.9716, 'lng': 77.5946},
    'bangalore': {'lat': 12.9716, 'lng': 77.5946},
    'mumbai': {'lat': 19.0760, 'lng': 72.8777},
    'hyderabad': {'lat': 17.3850, 'lng': 78.4867},
    'new delhi': {'lat': 28.6139, 'lng': 77.2090},
    'delhi': {'lat': 28.6139, 'lng': 77.2090},
    'chennai': {'lat': 13.0827, 'lng': 80.2707},
    'kolkata': {'lat': 22.5726, 'lng': 88.3639},
    'ahmedabad': {'lat': 23.0225, 'lng': 72.5714},
    'pune': {'lat': 18.5204, 'lng': 73.8567},
    'kozhikode': {'lat': 11.2588, 'lng': 75.7804},
    'calicut': {'lat': 11.2588, 'lng': 75.7804},
    'srinagar': {'lat': 34.0837, 'lng': 74.7973},
    'lucknow': {'lat': 26.8467, 'lng': 80.9462},
    'jaipur': {'lat': 26.9124, 'lng': 75.7873},
    'surat': {'lat': 21.1702, 'lng': 72.8311},
  };

  /// Calculates Haversine distance in kilometers between two GPS points
  static double calculateDistanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);

    final double radLat1 = _degreesToRadians(lat1);
    final double radLat2 = _degreesToRadians(lat2);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        sin(dLon / 2) * sin(dLon / 2) * cos(radLat1) * cos(radLat2);
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadiusKm * c;
  }

  /// Normalizes directional/regional city names into single unified city names
  /// (e.g., Bangalore, Bengaluru North/South/Central/Urban/Rural -> Bengaluru)
  static String normalizeCityName(String cityName) {
    if (cityName.trim().isEmpty) return 'Bengaluru';
    final clean = cityName.trim().toLowerCase();

    if (clean.contains('bangalore') || clean.contains('bengaluru')) {
      return 'Bengaluru';
    }
    if (clean.contains('delhi')) {
      return 'New Delhi';
    }
    if (clean.contains('mumbai')) {
      return 'Mumbai';
    }
    if (clean.contains('hyderabad')) {
      return 'Hyderabad';
    }
    if (clean.contains('chennai') || clean.contains('madras')) {
      return 'Chennai';
    }
    if (clean.contains('kolkata') || clean.contains('calcutta')) {
      return 'Kolkata';
    }
    if (clean.contains('kozhikode') || clean.contains('calicut')) {
      return 'Kozhikode';
    }
    if (clean.contains('ahmedabad')) {
      return 'Ahmedabad';
    }
    if (clean.contains('pune')) {
      return 'Pune';
    }
    if (clean.contains('lucknow')) {
      return 'Lucknow';
    }

    // Capitalize first letter of each word if custom city
    return cityName.trim().split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  /// Looks up default coordinates for a city name, or returns fallback
  static Map<String, double> getCityCoordinates(String cityName) {
    final cleanCity = normalizeCityName(cityName).toLowerCase();
    for (final entry in cityCoordinates.entries) {
      if (cleanCity.contains(entry.key) || entry.key.contains(cleanCity)) {
        return entry.value;
      }
    }
    // Fallback: Default to Bengaluru coordinates
    return {'lat': 12.9716, 'lng': 77.5946};
  }

  /// Calculates distance in km from a user location to a package item
  static double calculatePackageDistance(
    double userLat,
    double userLng,
    Map<String, dynamic> packageItem,
  ) {
    double itemLat = 0.0;
    double itemLng = 0.0;

    if (packageItem['latitude'] != null && packageItem['longitude'] != null) {
      itemLat = (packageItem['latitude'] as num).toDouble();
      itemLng = (packageItem['longitude'] as num).toDouble();
    } else {
      final city = (packageItem['departureCity'] ??
              packageItem['departure_city'] ??
              'Bengaluru')
          .toString();
      final coords = getCityCoordinates(city);
      itemLat = coords['lat']!;
      itemLng = coords['lng']!;
    }

    return calculateDistanceKm(userLat, userLng, itemLat, itemLng);
  }

  /// Formats distance into a human-readable proximity string
  static String formatDistance(double distanceKm) {
    if (distanceKm < 1.0) {
      final meters = (distanceKm * 1000).round();
      return '$meters m away';
    } else {
      return '${distanceKm.toStringAsFixed(1)} km away';
    }
  }

  static double _degreesToRadians(double degrees) {
    return degrees * pi / 180.0;
  }
}
