class PassengerTripSummary {
  const PassengerTripSummary({
    required this.id,
    required this.pickup,
    required this.destination,
    required this.status,
    this.date,
  });

  final String id;
  final String pickup;
  final String destination;
  final String status;
  final DateTime? date;
}
