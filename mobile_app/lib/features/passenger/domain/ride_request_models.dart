enum PassengerVehicleType { motorcycleTaxi, taxi }

extension PassengerVehicleTypeDetails on PassengerVehicleType {
  String get label => switch (this) {
    PassengerVehicleType.motorcycleTaxi => 'Moto-taxi',
    PassengerVehicleType.taxi => 'Taxi',
  };

  String get description => switch (this) {
    PassengerVehicleType.motorcycleTaxi => 'Un trajet pratique à moto.',
    PassengerVehicleType.taxi => 'Un trajet en voiture.',
  };

  String get apiValue => switch (this) {
    PassengerVehicleType.motorcycleTaxi => 'moto',
    PassengerVehicleType.taxi => 'taxi',
  };
}

class RideRequestDraft {
  const RideRequestDraft({
    required this.pickupDescription,
    required this.destinationDescription,
    required this.vehicleType,
  });

  final String pickupDescription;
  final String destinationDescription;
  final PassengerVehicleType vehicleType;
}
