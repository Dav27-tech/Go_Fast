import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/location/gofast_map_view.dart';
import '../../../core/location/location_providers.dart';
import '../../../core/location/location_service.dart';
import '../../../core/location/location_widgets.dart';
import '../../../core/widgets/gofast_ui.dart';
import '../application/passenger_providers.dart';
import '../domain/ride_request_models.dart';
import '../domain/ride_request_repository.dart';

class RideRequestPreparationScreen extends ConsumerStatefulWidget {
  const RideRequestPreparationScreen({super.key, this.initialVehicle});
  final PassengerVehicleType? initialVehicle;

  @override
  ConsumerState<RideRequestPreparationScreen> createState() =>
      _RideRequestPreparationScreenState();
}

class _RideRequestPreparationScreenState
    extends ConsumerState<RideRequestPreparationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pickupController = TextEditingController();
  final _destinationController = TextEditingController();
  late PassengerVehicleType? _vehicle = widget.initialVehicle;
  int _step = 0;
  bool _submitting = false;
  String? _requestError;
  _LocationTarget _locationTarget = _LocationTarget.pickup;
  LocationCoordinate? _mapCenter;
  bool _gettingLocation = false;
  LocationFailure? _locationFailure;

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_step == 0 && !_formKey.currentState!.validate()) {
      return;
    }
    if (_step == 1 && _vehicle == null) {
      setState(() => _requestError = 'Choisissez un type de véhicule.');
      return;
    }
    setState(() {
      _step++;
      _requestError = null;
    });
  }

  Future<void> _confirm() async {
    final vehicle = _vehicle;
    if (vehicle == null) return;
    setState(() {
      _submitting = true;
      _requestError = null;
    });
    try {
      await ref
          .read(rideRequestRepositoryProvider)
          .requestRide(
            RideRequestDraft(
              pickupDescription: _pickupController.text.trim(),
              destinationDescription: _destinationController.text.trim(),
              vehicleType: vehicle,
            ),
          );
      if (!mounted) return;
      setState(
        () => _requestError =
            'La réservation n’a pas été confirmée par un service GOFAST.',
      );
    } on RideRequestUnavailableException catch (error) {
      if (mounted) {
        setState(() => _requestError = '$error Aucune course n’a été créée.');
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _requestError =
              'La demande a échoué. Aucune course n’a été créée.',
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _selectCoordinate(LocationCoordinate coordinate) {
    final controller = _locationTarget == _LocationTarget.pickup
        ? _pickupController
        : _destinationController;
    setState(() {
      controller.text = coordinate.coordinateLabel;
      _mapCenter = coordinate;
      _locationFailure = null;
    });
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _gettingLocation = true;
      _locationFailure = null;
    });
    try {
      final coordinate = await ref
          .read(locationServiceProvider)
          .currentPosition();
      if (!mounted) return;
      _pickupController.text = coordinate.coordinateLabel;
      setState(() {
        _mapCenter = coordinate;
        _locationTarget = _LocationTarget.pickup;
      });
    } on LocationFailure catch (failure) {
      if (mounted) setState(() => _locationFailure = failure);
    } finally {
      if (mounted) setState(() => _gettingLocation = false);
    }
  }

  Future<void> _openLocationSettings() async {
    final failure = _locationFailure;
    if (failure == null) return;
    final service = ref.read(locationServiceProvider);
    try {
      if (failure.reason == LocationFailureReason.servicesDisabled) {
        await service.openLocationSettings();
      } else {
        await service.openAppSettings();
      }
    } catch (_) {
      // The manual address fields remain available if settings cannot open.
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Préparer une course'),
      leading: IconButton(
        tooltip: 'Retour',
        onPressed: () => _step == 0
            ? context.go('/passenger')
            : setState(() {
                _step--;
                _requestError = null;
              }),
        icon: const Icon(Icons.arrow_back),
      ),
    ),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth < 360 ? 16.0 : 24.0;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(horizontal, 14, horizontal, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _RideRequestProgress(step: _step),
                    const SizedBox(height: 18),
                    Text(switch (_step) {
                      0 => 'Départ et destination',
                      1 => 'Choisir un véhicule',
                      _ => 'Vérifier les détails',
                    }, style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 16),
                    if (_step == 0) ..._locationStep(),
                    if (_step == 1) ..._vehicleStep(),
                    if (_step == 2) ..._reviewStep(),
                    if (_requestError != null) ...[
                      const SizedBox(height: 16),
                      GoFastErrorMessage(message: _requestError!),
                    ],
                    const SizedBox(height: 18),
                    if (_step < 2)
                      GoFastPrimaryButton(
                        label: 'Continuer',
                        onPressed: _continue,
                      )
                    else
                      GoFastPrimaryButton(
                        label: 'Confirmer la demande',
                        loading: _submitting,
                        onPressed: _confirm,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  List<Widget> _locationStep() => [
    GoFastMapView(
      height: 230,
      initialCenter: _mapCenter,
      selectionEnabled: true,
      onCoordinateSelected: _selectCoordinate,
    ),
    const SizedBox(height: 16),
    Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Départ'),
          avatar: const Icon(Icons.my_location, size: 18),
          selected: _locationTarget == _LocationTarget.pickup,
          onSelected: (_) =>
              setState(() => _locationTarget = _LocationTarget.pickup),
        ),
        ChoiceChip(
          label: const Text('Destination'),
          avatar: const Icon(Icons.place_outlined, size: 18),
          selected: _locationTarget == _LocationTarget.destination,
          onSelected: (_) =>
              setState(() => _locationTarget = _LocationTarget.destination),
        ),
      ],
    ),
    const SizedBox(height: 8),
    SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _gettingLocation ? null : _useCurrentLocation,
        icon: _gettingLocation
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.my_location),
        label: const Text('Utiliser ma position actuelle'),
      ),
    ),
    const SizedBox(height: 4),
    const LocationPurposeNotice(),
    if (_locationFailure != null) ...[
      const SizedBox(height: 6),
      LocationFailureMessage(
        failure: _locationFailure!,
        onOpenSettings: _openLocationSettings,
      ),
    ],
    const SizedBox(height: 12),
    Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _pickupController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Lieu de départ',
              hintText: 'Adresse ou repère',
              prefixIcon: Icon(Icons.my_location),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Indiquez votre lieu de départ.'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _destinationController,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Destination',
              hintText: 'Adresse ou repère',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Indiquez votre destination.'
                : null,
          ),
        ],
      ),
    ),
    const SizedBox(height: 10),
    Text(
      'La recherche d’adresses et le géocodage ne sont pas encore connectés. Vous pouvez saisir un repère ou sélectionner un point sur la carte configurée.',
      style: Theme.of(context).textTheme.bodySmall,
    ),
  ];

  List<Widget> _vehicleStep() => [
    for (final type in PassengerVehicleType.values) ...[
      _VehicleChoice(
        type: type,
        selected: _vehicle == type,
        onTap: () => setState(() {
          _vehicle = type;
          _requestError = null;
        }),
      ),
      const SizedBox(height: 10),
    ],
    Text(
      'Le service sélectionné est uniquement préparé sur cet écran; aucune recherche de chauffeur ne sera lancée.',
      style: Theme.of(context).textTheme.bodySmall,
    ),
  ];

  List<Widget> _reviewStep() => [
    GoFastCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ReviewLine(
            icon: Icons.my_location,
            title: 'Départ',
            value: _pickupController.text.trim(),
          ),
          const Divider(height: 24),
          _ReviewLine(
            icon: Icons.location_on_outlined,
            title: 'Destination',
            value: _destinationController.text.trim(),
          ),
          const Divider(height: 24),
          _ReviewLine(
            icon: _vehicle == PassengerVehicleType.taxi
                ? Icons.local_taxi_outlined
                : Icons.two_wheeler_outlined,
            title: 'Véhicule',
            value: _vehicle?.label ?? '',
          ),
        ],
      ),
    ),
    const SizedBox(height: 12),
    Text(
      'Aucun tarif, chauffeur ou délai n’est affiché sans réponse réelle du service.',
      style: Theme.of(context).textTheme.bodySmall,
    ),
  ];
}

enum _LocationTarget { pickup, destination }

class _RideRequestProgress extends StatelessWidget {
  const _RideRequestProgress({required this.step});
  final int step;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var index = 0; index < 3; index++) ...[
        if (index > 0)
          Expanded(
            child: Container(
              height: 2,
              color: index <= step
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey.shade300,
            ),
          ),
        CircleAvatar(
          radius: 14,
          backgroundColor: index <= step
              ? Theme.of(context).colorScheme.primary
              : Colors.grey.shade300,
          child: Text(
            '${index + 1}',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
      ],
    ],
  );
}

class _VehicleChoice extends StatelessWidget {
  const _VehicleChoice({
    required this.type,
    required this.selected,
    required this.onTap,
  });
  final PassengerVehicleType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GoFastCard(
    onTap: onTap,
    child: Row(
      children: [
        Icon(
          type == PassengerVehicleType.taxi
              ? Icons.local_taxi_outlined
              : Icons.two_wheeler_outlined,
          color: Theme.of(context).colorScheme.primary,
          size: 28,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(type.label, style: Theme.of(context).textTheme.titleMedium),
              Text(
                type.description,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: selected ? Theme.of(context).colorScheme.primary : Colors.grey,
        ),
      ],
    ),
  );
}

class _ReviewLine extends StatelessWidget {
  const _ReviewLine({
    required this.icon,
    required this.title,
    required this.value,
  });
  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.bodySmall),
            Text(value, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    ],
  );
}
