import 'package:flutter/material.dart';

import '../../../core/widgets/gofast_ui.dart';
import '../../../core/location/gofast_map_view.dart';
import '../domain/driver_operations_models.dart';

/// Renders a request received from the driver operations API.
/// The driver screen does not construct this widget without real request data.
class DriverTripRequestCard extends StatelessWidget {
  const DriverTripRequestCard({
    super.key,
    required this.request,
    required this.onAccept,
    required this.onReject,
    this.busy = false,
  });

  final DriverTripRequest request;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final bool busy;

  @override
  Widget build(BuildContext context) => GoFastCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nouvelle demande',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        _TripPoint(
          icon: Icons.trip_origin,
          label: 'Départ',
          value: request.pickup,
        ),
        const SizedBox(height: 8),
        _TripPoint(
          icon: Icons.location_on_outlined,
          label: 'Destination',
          value: request.destination,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            Text('${(request.distanceMeters / 1000).toStringAsFixed(1)} km'),
            Text('${request.estimatedFareCdf} CDF'),
            if (request.responseExpiresAt != null)
              Text(
                'Répondre avant ${TimeOfDay.fromDateTime(request.responseExpiresAt!).format(context)}',
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: busy ? null : onReject,
                child: const Text('Refuser'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: busy ? null : onAccept,
                child: busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Accepter'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// Renders the current trip and invokes caller supplied operations only.
class ActiveDriverTripCard extends StatelessWidget {
  const ActiveDriverTripCard({
    super.key,
    required this.trip,
    required this.onComplete,
    this.busy = false,
  });
  final ActiveDriverTrip trip;
  final VoidCallback onComplete;
  final bool busy;

  @override
  Widget build(BuildContext context) => GoFastCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Course en cours', style: Theme.of(context).textTheme.titleMedium),
        if (trip.passengerName != null) ...[
          const SizedBox(height: 8),
          Text('Passager : ${trip.passengerName}'),
        ],
        const SizedBox(height: 12),
        _TripPoint(
          icon: Icons.trip_origin,
          label: 'Départ',
          value: trip.pickup,
        ),
        const SizedBox(height: 8),
        _TripPoint(
          icon: Icons.location_on_outlined,
          label: 'Destination',
          value: trip.destination,
        ),
        const SizedBox(height: 10),
        Text('État : ${_statusLabel(trip.status)}'),
        const SizedBox(height: 12),
        GoFastMapView(
          height: 150,
          unconfiguredMessage: 'Configurez une carte. La navigation dépendra des données de course.',
        ),
        const SizedBox(height: 12),
        GoFastPrimaryButton(
          label: 'Terminer la course',
          loading: busy,
          onPressed: onComplete,
        ),
      ],
    ),
  );
}

class _TripPoint extends StatelessWidget {
  const _TripPoint({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 20),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            Text(value),
          ],
        ),
      ),
    ],
  );
}

String _statusLabel(DriverTripStatus status) => switch (status) {
  DriverTripStatus.accepted => 'Acceptée',
  DriverTripStatus.driverArrived => 'Chauffeur arrivé',
  DriverTripStatus.inProgress => 'En cours',
  DriverTripStatus.completed => 'Terminée',
};
