enum DriverAvailability { offline, online }

enum DriverTripStatus { accepted, driverArrived, inProgress, completed }

enum DriverTripDecision { accepted, rejected }

class DriverTripRequest {
  const DriverTripRequest({
    required this.id,
    required this.pickup,
    required this.destination,
    required this.distanceMeters,
    required this.estimatedFareCdf,
    this.responseExpiresAt,
  });

  final String id;
  final String pickup;
  final String destination;
  final int distanceMeters;
  final int estimatedFareCdf;
  final DateTime? responseExpiresAt;
}

class ActiveDriverTrip {
  const ActiveDriverTrip({
    required this.id,
    required this.pickup,
    required this.destination,
    required this.status,
    this.passengerName,
  });

  final String id;
  final String pickup;
  final String destination;
  final DriverTripStatus status;
  final String? passengerName;
}

class DriverEarningsSummary {
  const DriverEarningsSummary({
    required this.dailyCdf,
    required this.weeklyCdf,
  });
  final int dailyCdf;
  final int weeklyCdf;
}

class DriverEarningsTransaction {
  const DriverEarningsTransaction({
    required this.id,
    required this.label,
    required this.amountCdf,
    required this.createdAt,
  });

  final String id;
  final String label;
  final int amountCdf;
  final DateTime createdAt;
}

class DriverVehicleInfo {
  const DriverVehicleInfo({
    required this.type,
    required this.plateNumber,
    required this.make,
    required this.model,
    required this.colour,
  });

  final String type;
  final String plateNumber;
  final String make;
  final String model;
  final String colour;
}
