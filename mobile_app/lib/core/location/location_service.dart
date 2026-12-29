import 'dart:async';

import 'package:geolocator/geolocator.dart';

class LocationCoordinate {
  const LocationCoordinate({required this.latitude, required this.longitude});
  final double latitude;
  final double longitude;

  String get coordinateLabel =>
      '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
}

enum LocationFailureReason {
  servicesDisabled,
  permissionDenied,
  permissionPermanentlyDenied,
  timeout,
  unavailable,
}

class LocationFailure implements Exception {
  const LocationFailure(this.reason);
  final LocationFailureReason reason;
}

abstract interface class LocationService {
  Future<LocationCoordinate> currentPosition();
  Future<void> openLocationSettings();
  Future<void> openAppSettings();

  /// Foreground stream for an active screen. This does not enable background
  /// tracking and must be disposed when the screen is no longer active.
  Stream<LocationCoordinate> foregroundPositionUpdates();
}

class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  Future<void> _ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(LocationFailureReason.servicesDisabled);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(
        LocationFailureReason.permissionPermanentlyDenied,
      );
    }
    if (permission == LocationPermission.denied) {
      throw const LocationFailure(LocationFailureReason.permissionDenied);
    }
  }

  @override
  Future<LocationCoordinate> currentPosition() async {
    await _ensurePermission();
    try {
      final result = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return LocationCoordinate(
        latitude: result.latitude,
        longitude: result.longitude,
      );
    } on LocationServiceDisabledException {
      throw const LocationFailure(LocationFailureReason.servicesDisabled);
    } on TimeoutException {
      throw const LocationFailure(LocationFailureReason.timeout);
    } catch (error) {
      if (error is LocationFailure) rethrow;
      throw const LocationFailure(LocationFailureReason.unavailable);
    }
  }

  @override
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  @override
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  @override
  Stream<LocationCoordinate> foregroundPositionUpdates() async* {
    await _ensurePermission();
    yield* Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 20,
      ),
    ).map(
      (position) => LocationCoordinate(
        latitude: position.latitude,
        longitude: position.longitude,
      ),
    );
  }
}
