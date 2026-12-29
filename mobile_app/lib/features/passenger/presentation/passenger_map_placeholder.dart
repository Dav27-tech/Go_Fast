import 'package:flutter/material.dart';

import '../../../core/location/gofast_map_view.dart';

/// Kept as the passenger dashboard map card while its data comes from the
/// provider-neutral shared map surface.
class PassengerMapPlaceholder extends StatelessWidget {
  const PassengerMapPlaceholder({super.key, this.height = 190});
  final double height;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      GoFastMapView(
        height: height,
        unconfiguredMessage:
            'Configurez un fournisseur de carte pour afficher la zone.',
      ),
      const SizedBox(height: 6),
      Text(
        'Aucun véhicule proche n’est affiché sans données réelles.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );
}
