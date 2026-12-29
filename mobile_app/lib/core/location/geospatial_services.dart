import 'location_service.dart';

class PlaceSuggestion {
  const PlaceSuggestion({
    required this.id,
    required this.label,
    required this.coordinate,
  });

  final String id;
  final String label;
  final LocationCoordinate coordinate;
}

class RouteInformation {
  const RouteInformation({
    required this.distanceMeters,
    required this.durationSeconds,
    required this.geometry,
  });

  final int distanceMeters;
  final int durationSeconds;
  final List<LocationCoordinate> geometry;
}

/// Provider contract only. No geocoder is connected in the current app.
abstract interface class GeocodingService {
  Future<List<PlaceSuggestion>> searchPlaces(String query);
  Future<String?> reverseGeocode(LocationCoordinate coordinate);
}

/// Provider contract only. No routing service is connected in the current app.
abstract interface class RoutingService {
  Future<RouteInformation> getRoute({
    required LocationCoordinate origin,
    required LocationCoordinate destination,
  });
}
